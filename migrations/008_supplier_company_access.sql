-- Apply after migration 007. Existing supplier accounts keep their primary company.
USE boardgame_haven;

CREATE TABLE supplier_account_access (
 user_id INT NOT NULL,
 supplier_id INT NOT NULL,
 PRIMARY KEY (user_id, supplier_id),
 FOREIGN KEY (user_id) REFERENCES users(user_id) ON DELETE CASCADE,
 FOREIGN KEY (supplier_id) REFERENCES suppliers(supplier_id) ON DELETE CASCADE
) ENGINE=InnoDB;

DROP TRIGGER supplier_receipt;

DELIMITER //
CREATE TRIGGER supplier_receipt BEFORE UPDATE ON supplier_orders FOR EACH ROW
BEGIN
 DECLARE line_count INT;
 DECLARE matched_count INT;
 DECLARE priced_count INT;
 DECLARE deciding_user_id INT DEFAULT NULL;
 IF OLD.received_date IS NOT NULL OR OLD.denied_at IS NOT NULL OR NEW.supplier_order_id <> OLD.supplier_order_id
    OR NEW.supplier_id <> OLD.supplier_id OR NOT (NEW.created_by_admin_id <=> OLD.created_by_admin_id)
    OR NEW.order_date <> OLD.order_date THEN
  SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Supplier order identity and receipts are immutable';
 END IF;
 IF NEW.received_date IS NULL AND NEW.received_by_admin_id IS NULL
    AND (
      (NEW.denied_at IS NOT NULL AND (NEW.approved_at <=> OLD.approved_at)
       AND (NEW.approved_by_supplier_id <=> OLD.approved_by_supplier_id))
      OR (NEW.denied_at IS NULL AND OLD.approved_at IS NULL AND NEW.approved_at IS NOT NULL)
    ) THEN
  SELECT u.user_id INTO deciding_user_id FROM users u
  LEFT JOIN supplier_account_access a ON a.user_id=u.user_id AND a.supplier_id=OLD.supplier_id
  WHERE u.user_id = IF(NEW.denied_at IS NOT NULL, NEW.denied_by_supplier_id, NEW.approved_by_supplier_id)
    AND u.role = 'SUPPLIER' AND (u.supplier_id=OLD.supplier_id OR a.user_id IS NOT NULL) FOR SHARE;
  IF deciding_user_id IS NULL THEN
   SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Only the assigned supplier can decide the order';
  END IF;
  SELECT COUNT(*) INTO line_count FROM supplier_order_items
  WHERE supplier_order_id = OLD.supplier_order_id FOR SHARE;
  IF NEW.denied_at IS NULL AND line_count = 0 THEN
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
