-- Apply once to an existing installation after migration 004.
USE boardgame_haven;

SET @old_users_role_check = (
 SELECT GROUP_CONCAT(CONCAT('DROP CHECK `', c.CONSTRAINT_NAME, '`') SEPARATOR ', ')
 FROM information_schema.CHECK_CONSTRAINTS c
 JOIN information_schema.TABLE_CONSTRAINTS t
   ON t.CONSTRAINT_SCHEMA=c.CONSTRAINT_SCHEMA AND t.CONSTRAINT_NAME=c.CONSTRAINT_NAME
 WHERE c.CONSTRAINT_SCHEMA=DATABASE() AND t.TABLE_NAME='users'
   AND c.CHECK_CLAUSE LIKE '%role%'
);
SET @alter_users = CONCAT('ALTER TABLE users ', @old_users_role_check);
PREPARE alter_users_stmt FROM @alter_users;
EXECUTE alter_users_stmt;
DEALLOCATE PREPARE alter_users_stmt;

ALTER TABLE users
 ADD supplier_id INT,
 ADD CONSTRAINT fk_users_supplier FOREIGN KEY (supplier_id) REFERENCES suppliers(supplier_id),
 ADD CONSTRAINT uq_users_supplier UNIQUE (supplier_id),
 ADD CONSTRAINT chk_users_portal_role CHECK (
   (BINARY role IN ('ADMIN','CUSTOMER') AND supplier_id IS NULL)
   OR (BINARY role = 'SUPPLIER' AND supplier_id IS NOT NULL));

ALTER TABLE product_suppliers
 ADD unit_cost DECIMAL(10,2),
 ADD is_available BOOLEAN NOT NULL DEFAULT TRUE,
 ADD CONSTRAINT chk_listing_unit_cost CHECK (unit_cost >= 0),
 ADD CONSTRAINT chk_listing_available CHECK (is_available IN (0,1));

ALTER TABLE supplier_orders
 ADD approved_at DATETIME,
 ADD approved_by_supplier_id INT,
 ADD CONSTRAINT fk_supplier_order_approver FOREIGN KEY (approved_by_supplier_id) REFERENCES users(user_id),
 ADD CONSTRAINT chk_supplier_order_approval CHECK (
   (approved_at IS NULL AND approved_by_supplier_id IS NULL)
   OR (approved_at IS NOT NULL AND approved_by_supplier_id IS NOT NULL AND approved_at >= order_date));

SET @old_cost_check = (
 SELECT CONSTRAINT_NAME FROM information_schema.CHECK_CONSTRAINTS
 WHERE CONSTRAINT_SCHEMA=DATABASE() AND CONSTRAINT_NAME LIKE 'supplier_order_items%'
   AND CHECK_CLAUSE LIKE '%cost_source%'
);
SET @alter_cost = CONCAT('ALTER TABLE supplier_order_items DROP CHECK ', @old_cost_check);
PREPARE alter_cost_stmt FROM @alter_cost;
EXECUTE alter_cost_stmt;
DEALLOCATE PREPARE alter_cost_stmt;
ALTER TABLE supplier_order_items ADD CONSTRAINT chk_portal_cost_source
 CHECK (BINARY cost_source IN ('RECORDED','SIMULATED_QUOTE','SIMULATED_BACKFILL','SUPPLIER_LISTED'));

CREATE OR REPLACE VIEW supplier_price_estimates AS
SELECT p.product_id,s.supplier_id,
       COALESCE(ps.unit_cost, ROUND(p.price * (0.54 + 0.02 * MOD(s.supplier_id,5)),2)) AS min_unit_cost,
       COALESCE(ps.unit_cost, ROUND(p.price * (0.72 + 0.02 * MOD(s.supplier_id,5)),2)) AS max_unit_cost,
       COALESCE(ps.unit_cost, ROUND(p.price * (0.63 + 0.02 * MOD(s.supplier_id,5)),2)) AS quoted_unit_cost,
       IF(ps.unit_cost IS NULL,'SIMULATED_QUOTE','SUPPLIER_LISTED') AS cost_source
FROM products p CROSS JOIN suppliers s
LEFT JOIN product_suppliers ps ON ps.product_id=p.product_id AND ps.supplier_id=s.supplier_id;

DROP TRIGGER IF EXISTS users_keep_referenced_role;
DROP TRIGGER IF EXISTS supplier_pending;
DROP TRIGGER IF EXISTS supplier_receipt;
DROP TRIGGER IF EXISTS supplier_line_match;
DROP TRIGGER IF EXISTS supplier_line_update;
DROP TRIGGER IF EXISTS supplier_line_delete;
DROP PROCEDURE IF EXISTS get_supplier_line_quote;
DROP PROCEDURE IF EXISTS require_supplier_product;
DROP PROCEDURE IF EXISTS require_pending_supplier_order;

DELIMITER //
CREATE TRIGGER users_keep_referenced_role BEFORE UPDATE ON users FOR EACH ROW
BEGIN
 DECLARE references_count INT DEFAULT 0;
 IF OLD.role = 'SUPPLIER' AND (NEW.role <> 'SUPPLIER' OR NEW.supplier_id <> OLD.supplier_id) THEN
  SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Supplier accounts must retain their supplier identity';
 END IF;
 IF BINARY NEW.role <> BINARY OLD.role THEN
  IF OLD.role = 'CUSTOMER' THEN
   SELECT COUNT(*) INTO references_count FROM carts WHERE customer_id = OLD.user_id FOR SHARE;
   IF references_count = 0 THEN
    SELECT COUNT(*) INTO references_count FROM orders WHERE customer_id = OLD.user_id FOR SHARE;
   END IF;
  ELSE
   SELECT COUNT(*) INTO references_count FROM supplier_orders WHERE created_by_admin_id = OLD.user_id FOR SHARE;
   IF references_count = 0 THEN
    SELECT COUNT(*) INTO references_count FROM supplier_orders WHERE received_by_admin_id = OLD.user_id FOR SHARE;
   END IF;
  END IF;
  IF references_count > 0 THEN
   SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Role cannot change while account has role-specific records';
  END IF;
 END IF;
END//

CREATE PROCEDURE require_pending_supplier_order(IN requested_order_id INT, OUT order_supplier_id INT)
BEGIN
 DECLARE receipt_at DATETIME;
 DECLARE approval_at DATETIME;
 SET order_supplier_id = NULL;
 SELECT supplier_id, received_date, approved_at INTO order_supplier_id, receipt_at, approval_at
 FROM supplier_orders WHERE supplier_order_id = requested_order_id FOR UPDATE;
 IF order_supplier_id IS NULL OR receipt_at IS NOT NULL OR approval_at IS NOT NULL THEN
  SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Supplier order lines can only be changed while pending';
 END IF;
END//

CREATE PROCEDURE require_supplier_product(IN requested_order_id INT, IN requested_product_id INT)
BEGIN
 DECLARE order_supplier_id INT;
 DECLARE matched_product_id INT DEFAULT NULL;
 CALL require_pending_supplier_order(requested_order_id, order_supplier_id);
 SELECT product_id INTO matched_product_id
 FROM product_suppliers
 WHERE product_id = requested_product_id AND supplier_id = order_supplier_id AND is_available = TRUE FOR SHARE;
 IF matched_product_id IS NULL THEN
  SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Product is not linked to the supplier on this order';
 END IF;
END//

CREATE PROCEDURE get_supplier_line_quote(IN requested_order_id INT, IN requested_product_id INT,
                                         OUT quoted_cost DECIMAL(10,2), OUT quote_source VARCHAR(20))
BEGIN
 CALL require_supplier_product(requested_order_id, requested_product_id);
 SELECT q.quoted_unit_cost, q.cost_source INTO quoted_cost, quote_source
 FROM supplier_orders o JOIN supplier_price_estimates q ON q.supplier_id=o.supplier_id
 WHERE o.supplier_order_id=requested_order_id AND q.product_id=requested_product_id FOR SHARE;
END//

CREATE TRIGGER supplier_line_match BEFORE INSERT ON supplier_order_items FOR EACH ROW
BEGIN
 DECLARE quoted_cost DECIMAL(10,2);
 DECLARE quote_source VARCHAR(20);
 CALL get_supplier_line_quote(NEW.supplier_order_id, NEW.product_id, quoted_cost, quote_source);
 SET NEW.unit_cost = quoted_cost, NEW.cost_source = quote_source;
END//

CREATE TRIGGER supplier_line_update BEFORE UPDATE ON supplier_order_items FOR EACH ROW
BEGIN
 DECLARE quoted_cost DECIMAL(10,2);
 DECLARE quote_source VARCHAR(20);
 IF NEW.supplier_order_id <> OLD.supplier_order_id THEN
  SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Supplier order lines cannot move between orders';
 END IF;
 IF NEW.product_id <> OLD.product_id THEN
  CALL get_supplier_line_quote(NEW.supplier_order_id, NEW.product_id, quoted_cost, quote_source);
  SET NEW.unit_cost = quoted_cost, NEW.cost_source = quote_source;
 ELSE
  CALL require_supplier_product(NEW.supplier_order_id, NEW.product_id);
  IF NEW.unit_cost <> OLD.unit_cost OR BINARY NEW.cost_source <> BINARY OLD.cost_source THEN
   SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Supplier quotes cannot be edited on an existing line';
  END IF;
 END IF;
END//

CREATE TRIGGER supplier_line_delete BEFORE DELETE ON supplier_order_items FOR EACH ROW
BEGIN
 DECLARE order_supplier_id INT;
 CALL require_pending_supplier_order(OLD.supplier_order_id, order_supplier_id);
END//

CREATE TRIGGER supplier_pending BEFORE INSERT ON supplier_orders FOR EACH ROW
BEGIN
 CALL require_account_role(NEW.created_by_admin_id, 'ADMIN');
 IF NEW.received_date IS NOT NULL OR NEW.received_by_admin_id IS NOT NULL
    OR NEW.approved_at IS NOT NULL OR NEW.approved_by_supplier_id IS NOT NULL THEN
  SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'A new supplier order must be pending';
 END IF;
END//

CREATE TRIGGER supplier_receipt BEFORE UPDATE ON supplier_orders FOR EACH ROW
BEGIN
 DECLARE line_count INT;
 DECLARE matched_count INT;
 DECLARE priced_count INT;
 DECLARE approver_supplier_id INT DEFAULT NULL;
 IF OLD.received_date IS NOT NULL OR NEW.supplier_order_id <> OLD.supplier_order_id
    OR NEW.supplier_id <> OLD.supplier_id OR NOT (NEW.created_by_admin_id <=> OLD.created_by_admin_id)
    OR NEW.order_date <> OLD.order_date THEN
  SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Supplier order identity and receipts are immutable';
 END IF;
 IF OLD.approved_at IS NULL AND NEW.received_date IS NULL AND NEW.received_by_admin_id IS NULL
    AND NEW.approved_at IS NOT NULL THEN
  SELECT supplier_id INTO approver_supplier_id FROM users
  WHERE user_id = NEW.approved_by_supplier_id AND role = 'SUPPLIER' FOR SHARE;
  IF NOT (approver_supplier_id <=> OLD.supplier_id) THEN
   SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Only the assigned supplier can approve the order';
  END IF;
  SELECT COUNT(*) INTO line_count FROM supplier_order_items
  WHERE supplier_order_id = OLD.supplier_order_id FOR SHARE;
  IF line_count = 0 THEN
   SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'An empty supplier order cannot be approved';
  END IF;
 ELSE
 IF OLD.approved_at IS NULL OR NOT (NEW.approved_at <=> OLD.approved_at)
    OR NOT (NEW.approved_by_supplier_id <=> OLD.approved_by_supplier_id)
    OR NEW.received_date IS NULL OR NEW.received_by_admin_id IS NULL
    OR NEW.received_date < OLD.approved_at THEN
  SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Only a valid pending order may be received once';
 END IF;
 CALL require_account_role(NEW.received_by_admin_id, 'ADMIN');
 SELECT COUNT(*), COUNT(ps.product_id), COUNT(i.unit_cost) INTO line_count, matched_count, priced_count
 FROM supplier_order_items i
 LEFT JOIN product_suppliers ps ON ps.product_id = i.product_id AND ps.supplier_id = OLD.supplier_id
 WHERE i.supplier_order_id = OLD.supplier_order_id FOR SHARE;
 IF line_count = 0 OR matched_count <> line_count THEN
  SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Receipt requires items linked to the supplier on this order';
 END IF;
 IF priced_count <> line_count THEN
  SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Supplier quote missing for an item on this order';
 END IF;
 UPDATE products p JOIN supplier_order_items i USING (product_id)
 SET p.stock_quantity = p.stock_quantity + i.quantity
 WHERE i.supplier_order_id = OLD.supplier_order_id;
 END IF;
END//

DELIMITER ;
