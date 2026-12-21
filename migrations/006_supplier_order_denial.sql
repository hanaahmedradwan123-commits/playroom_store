-- Apply after migration 005. Existing order decisions and stock are preserved.
USE boardgame_haven;

ALTER TABLE supplier_orders
 ADD denied_at DATETIME,
 ADD denied_by_supplier_id INT,
 ADD CONSTRAINT fk_supplier_order_denier FOREIGN KEY (denied_by_supplier_id) REFERENCES users(user_id),
 ADD CONSTRAINT chk_supplier_order_denial CHECK (
   (denied_at IS NULL AND denied_by_supplier_id IS NULL)
   OR (denied_at IS NOT NULL AND denied_by_supplier_id IS NOT NULL
       AND denied_at >= order_date AND approved_at IS NULL AND received_date IS NULL)),
 MODIFY COLUMN status VARCHAR(8) GENERATED ALWAYS AS (
   CASE WHEN received_date IS NOT NULL THEN 'RECEIVED'
        WHEN denied_at IS NOT NULL THEN 'DENIED' ELSE 'PENDING' END) VIRTUAL;

DROP TRIGGER supplier_pending;
DROP TRIGGER supplier_receipt;
DROP PROCEDURE require_pending_supplier_order;

DELIMITER //
CREATE PROCEDURE require_pending_supplier_order(IN requested_order_id INT, OUT order_supplier_id INT)
BEGIN
 DECLARE receipt_at DATETIME;
 DECLARE approval_at DATETIME;
 DECLARE denial_at DATETIME;
 SET order_supplier_id = NULL;
 SELECT supplier_id, received_date, approved_at, denied_at
 INTO order_supplier_id, receipt_at, approval_at, denial_at
 FROM supplier_orders WHERE supplier_order_id = requested_order_id FOR UPDATE;
 IF order_supplier_id IS NULL OR receipt_at IS NOT NULL OR approval_at IS NOT NULL OR denial_at IS NOT NULL THEN
  SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Supplier order lines can only be changed while pending';
 END IF;
END//

CREATE TRIGGER supplier_pending BEFORE INSERT ON supplier_orders FOR EACH ROW
BEGIN
 CALL require_account_role(NEW.created_by_admin_id, 'ADMIN');
 IF NEW.received_date IS NOT NULL OR NEW.received_by_admin_id IS NOT NULL
    OR NEW.approved_at IS NOT NULL OR NEW.approved_by_supplier_id IS NOT NULL
    OR NEW.denied_at IS NOT NULL OR NEW.denied_by_supplier_id IS NOT NULL THEN
  SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'A new supplier order must be pending';
 END IF;
END//

CREATE TRIGGER supplier_receipt BEFORE UPDATE ON supplier_orders FOR EACH ROW
BEGIN
 DECLARE line_count INT;
 DECLARE matched_count INT;
 DECLARE priced_count INT;
 DECLARE approver_supplier_id INT DEFAULT NULL;
 IF OLD.received_date IS NOT NULL OR OLD.denied_at IS NOT NULL OR NEW.supplier_order_id <> OLD.supplier_order_id
    OR NEW.supplier_id <> OLD.supplier_id OR NOT (NEW.created_by_admin_id <=> OLD.created_by_admin_id)
    OR NEW.order_date <> OLD.order_date THEN
  SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Supplier order identity and receipts are immutable';
 END IF;
 IF OLD.approved_at IS NULL AND NEW.received_date IS NULL AND NEW.received_by_admin_id IS NULL
    AND ((NEW.approved_at IS NOT NULL) <> (NEW.denied_at IS NOT NULL)) THEN
  SELECT supplier_id INTO approver_supplier_id FROM users
  WHERE user_id = COALESCE(NEW.approved_by_supplier_id, NEW.denied_by_supplier_id)
    AND role = 'SUPPLIER' FOR SHARE;
  IF NOT (approver_supplier_id <=> OLD.supplier_id) THEN
   SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Only the assigned supplier can decide the order';
  END IF;
  SELECT COUNT(*) INTO line_count FROM supplier_order_items
  WHERE supplier_order_id = OLD.supplier_order_id FOR SHARE;
  IF NEW.approved_at IS NOT NULL AND line_count = 0 THEN
   SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'An empty supplier order cannot be approved';
  END IF;
 ELSE
 IF OLD.approved_at IS NULL OR NOT (NEW.approved_at <=> OLD.approved_at)
    OR NOT (NEW.approved_by_supplier_id <=> OLD.approved_by_supplier_id)
    OR NEW.received_date IS NULL OR NEW.received_by_admin_id IS NULL
    OR NEW.received_date < OLD.approved_at
    OR NEW.denied_at IS NOT NULL OR NEW.denied_by_supplier_id IS NOT NULL THEN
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
