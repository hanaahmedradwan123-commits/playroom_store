-- Upgrade the original single-supplier schema in place.
-- Back up the database and stop application writers before applying; MySQL DDL commits implicitly.
-- Legacy supplier orders have unknown audit actors. New order creation and receipt require admins.
USE boardgame_haven;

ALTER TABLE users ADD CONSTRAINT chk_users_canonical_role CHECK (BINARY role IN ('ADMIN','CUSTOMER'));
CREATE TABLE product_suppliers (
 product_id INT NOT NULL,
 supplier_id INT NOT NULL,
 PRIMARY KEY (product_id, supplier_id),
 FOREIGN KEY (product_id) REFERENCES products(product_id),
 FOREIGN KEY (supplier_id) REFERENCES suppliers(supplier_id)
) ENGINE=InnoDB;

INSERT INTO product_suppliers(product_id,supplier_id)
 SELECT product_id,supplier_id FROM products;

ALTER TABLE orders
 DROP CHECK orders_chk_2,
 RENAME COLUMN applied_discount TO applied_discount_percent,
 ADD COLUMN order_status VARCHAR(10) NOT NULL DEFAULT 'COMPLETED'
   CHECK (BINARY order_status IN ('PENDING','COMPLETED','CANCELLED'));
ALTER TABLE orders ADD CONSTRAINT chk_order_discount_percent
 CHECK ((promo_id IS NULL AND applied_code IS NULL AND applied_discount_percent = 0)
     OR (promo_id IS NOT NULL AND applied_code IS NOT NULL AND applied_discount_percent > 0 AND applied_discount_percent <= 100));
ALTER TABLE payments ADD COLUMN payment_status VARCHAR(7) NOT NULL DEFAULT 'PAID'
 CHECK (BINARY payment_status IN ('PENDING','PAID','FAILED'));
ALTER TABLE supplier_orders
 ADD COLUMN created_by_admin_id INT,
 ADD COLUMN received_by_admin_id INT,
 ADD CONSTRAINT fk_supplier_created_by FOREIGN KEY (created_by_admin_id) REFERENCES users(user_id),
 ADD CONSTRAINT fk_supplier_received_by FOREIGN KEY (received_by_admin_id) REFERENCES users(user_id),
 ADD CONSTRAINT chk_supplier_receipt_audit CHECK ((received_date IS NULL AND received_by_admin_id IS NULL)
     OR (received_date IS NOT NULL AND received_date >= order_date));

DROP TRIGGER cart_customer;
DROP TRIGGER order_customer;
DROP TRIGGER supplier_line_match;
DROP TRIGGER supplier_pending;
DROP TRIGGER supplier_receipt;
ALTER TABLE products DROP FOREIGN KEY products_ibfk_2, DROP COLUMN supplier_id;

DELIMITER //
CREATE PROCEDURE require_account_role(IN account_id INT, IN expected_role VARCHAR(8))
BEGIN
 DECLARE actual_role VARCHAR(8) DEFAULT NULL;
 SELECT role INTO actual_role FROM users WHERE user_id = account_id FOR SHARE;
 IF actual_role IS NULL OR actual_role <> expected_role THEN
  SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Account does not have the required role';
 END IF;
END//

CREATE TRIGGER users_keep_referenced_role BEFORE UPDATE ON users FOR EACH ROW
BEGIN
 DECLARE references_count INT DEFAULT 0;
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

CREATE TRIGGER cart_customer BEFORE INSERT ON carts FOR EACH ROW
BEGIN
 CALL require_account_role(NEW.customer_id, 'CUSTOMER');
END//
CREATE TRIGGER cart_customer_update BEFORE UPDATE ON carts FOR EACH ROW
BEGIN
 IF NEW.customer_id <> OLD.customer_id THEN
  CALL require_account_role(NEW.customer_id, 'CUSTOMER');
 END IF;
END//
CREATE TRIGGER order_customer BEFORE INSERT ON orders FOR EACH ROW
BEGIN
 CALL require_account_role(NEW.customer_id, 'CUSTOMER');
END//
CREATE TRIGGER order_customer_update BEFORE UPDATE ON orders FOR EACH ROW
BEGIN
 IF NEW.customer_id <> OLD.customer_id THEN
  CALL require_account_role(NEW.customer_id, 'CUSTOMER');
 END IF;
END//

CREATE PROCEDURE require_pending_supplier_order(IN requested_order_id INT, OUT order_supplier_id INT)
BEGIN
 DECLARE receipt_at DATETIME;
 SET order_supplier_id = NULL;
 SELECT supplier_id, received_date INTO order_supplier_id, receipt_at
 FROM supplier_orders WHERE supplier_order_id = requested_order_id FOR UPDATE;
 IF order_supplier_id IS NULL OR receipt_at IS NOT NULL THEN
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
 WHERE product_id = requested_product_id AND supplier_id = order_supplier_id FOR SHARE;
 IF matched_product_id IS NULL THEN
  SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Product is not linked to the supplier on this order';
 END IF;
END//
CREATE TRIGGER supplier_line_match BEFORE INSERT ON supplier_order_items FOR EACH ROW
BEGIN
 CALL require_supplier_product(NEW.supplier_order_id, NEW.product_id);
END//
CREATE TRIGGER supplier_line_update BEFORE UPDATE ON supplier_order_items FOR EACH ROW
BEGIN
 IF NEW.supplier_order_id <> OLD.supplier_order_id THEN
  SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Supplier order lines cannot move between orders';
 END IF;
 CALL require_supplier_product(NEW.supplier_order_id, NEW.product_id);
END//
CREATE TRIGGER supplier_line_delete BEFORE DELETE ON supplier_order_items FOR EACH ROW
BEGIN
 DECLARE order_supplier_id INT;
 CALL require_pending_supplier_order(OLD.supplier_order_id, order_supplier_id);
END//

CREATE TRIGGER supplier_pending BEFORE INSERT ON supplier_orders FOR EACH ROW
BEGIN
 CALL require_account_role(NEW.created_by_admin_id, 'ADMIN');
 IF NEW.received_date IS NOT NULL OR NEW.received_by_admin_id IS NOT NULL THEN
  SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'A new supplier order must be pending';
 END IF;
END//
CREATE TRIGGER supplier_receipt BEFORE UPDATE ON supplier_orders FOR EACH ROW
BEGIN
 DECLARE line_count INT;
 DECLARE matched_count INT;
 IF OLD.received_date IS NOT NULL OR NEW.supplier_order_id <> OLD.supplier_order_id
    OR NEW.supplier_id <> OLD.supplier_id OR NOT (NEW.created_by_admin_id <=> OLD.created_by_admin_id)
    OR NEW.received_date IS NULL OR NEW.received_by_admin_id IS NULL
    OR NEW.order_date <> OLD.order_date OR NEW.received_date < NEW.order_date THEN
  SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Only a valid pending order may be received once';
 END IF;
 CALL require_account_role(NEW.received_by_admin_id, 'ADMIN');
 SELECT COUNT(*), COUNT(ps.product_id) INTO line_count, matched_count
 FROM supplier_order_items i
 LEFT JOIN product_suppliers ps ON ps.product_id = i.product_id AND ps.supplier_id = OLD.supplier_id
 WHERE i.supplier_order_id = OLD.supplier_order_id FOR SHARE;
 IF line_count = 0 OR matched_count <> line_count THEN
  SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Receipt requires items linked to the supplier on this order';
 END IF;
 UPDATE products p JOIN supplier_order_items i USING (product_id)
 SET p.stock_quantity = p.stock_quantity + i.quantity
 WHERE i.supplier_order_id = OLD.supplier_order_id;
END//
DELIMITER ;
