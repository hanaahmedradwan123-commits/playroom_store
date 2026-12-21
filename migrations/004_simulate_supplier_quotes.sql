-- Apply after migration 003. Pause application writes and take a backup first.
-- Existing non-NULL costs are preserved. Historical blanks receive labelled demo estimates.
USE boardgame_haven;

ALTER TABLE supplier_order_items ADD COLUMN cost_source VARCHAR(20) NOT NULL DEFAULT 'RECORDED'
 CHECK (BINARY cost_source IN ('RECORDED','SIMULATED_QUOTE','SIMULATED_BACKFILL'));

-- Demo supplier bands vary by supplier. The midpoint is the proposed per-unit cost.
-- The catalogue price is only the basis for a simulated quote, not an actual supplier rate.
CREATE VIEW supplier_price_estimates AS
SELECT p.product_id,s.supplier_id,
       ROUND(p.price * (0.54 + 0.02 * MOD(s.supplier_id,5)),2) AS min_unit_cost,
       ROUND(p.price * (0.72 + 0.02 * MOD(s.supplier_id,5)),2) AS max_unit_cost,
       ROUND(p.price * (0.63 + 0.02 * MOD(s.supplier_id,5)),2) AS quoted_unit_cost
FROM products p CROSS JOIN suppliers s;

DROP TRIGGER supplier_line_update;
DROP TRIGGER supplier_line_match;
DROP TRIGGER supplier_receipt;

UPDATE supplier_order_items i
JOIN supplier_orders o USING (supplier_order_id)
JOIN supplier_price_estimates q ON q.product_id=i.product_id AND q.supplier_id=o.supplier_id
SET i.unit_cost=q.quoted_unit_cost, i.cost_source='SIMULATED_BACKFILL'
WHERE i.unit_cost IS NULL;

ALTER TABLE supplier_order_items
 MODIFY COLUMN unit_cost DECIMAL(10,2) NOT NULL DEFAULT 0.00,
 ALTER COLUMN cost_source SET DEFAULT 'SIMULATED_QUOTE';

DELIMITER //
CREATE PROCEDURE get_supplier_line_quote(IN requested_order_id INT, IN requested_product_id INT,
                                         OUT quoted_cost DECIMAL(10,2))
BEGIN
 CALL require_supplier_product(requested_order_id, requested_product_id);
 SELECT q.quoted_unit_cost INTO quoted_cost
 FROM supplier_orders o JOIN supplier_price_estimates q ON q.supplier_id=o.supplier_id
 WHERE o.supplier_order_id=requested_order_id AND q.product_id=requested_product_id FOR SHARE;
END//
CREATE TRIGGER supplier_line_match BEFORE INSERT ON supplier_order_items FOR EACH ROW
BEGIN
 DECLARE quoted_cost DECIMAL(10,2);
 CALL get_supplier_line_quote(NEW.supplier_order_id, NEW.product_id, quoted_cost);
 SET NEW.unit_cost = quoted_cost, NEW.cost_source = 'SIMULATED_QUOTE';
END//
CREATE TRIGGER supplier_line_update BEFORE UPDATE ON supplier_order_items FOR EACH ROW
BEGIN
 DECLARE quoted_cost DECIMAL(10,2);
 IF NEW.supplier_order_id <> OLD.supplier_order_id THEN
  SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Supplier order lines cannot move between orders';
 END IF;
 IF NEW.product_id <> OLD.product_id THEN
  CALL get_supplier_line_quote(NEW.supplier_order_id, NEW.product_id, quoted_cost);
  SET NEW.unit_cost = quoted_cost, NEW.cost_source = 'SIMULATED_QUOTE';
 ELSE
  CALL require_supplier_product(NEW.supplier_order_id, NEW.product_id);
  IF NEW.unit_cost <> OLD.unit_cost OR BINARY NEW.cost_source <> BINARY OLD.cost_source THEN
   SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Supplier quotes cannot be edited on an existing line';
  END IF;
 END IF;
END//
CREATE TRIGGER supplier_receipt BEFORE UPDATE ON supplier_orders FOR EACH ROW
BEGIN
 DECLARE line_count INT;
 DECLARE matched_count INT;
 DECLARE priced_count INT;
 IF OLD.received_date IS NOT NULL OR NEW.supplier_order_id <> OLD.supplier_order_id
    OR NEW.supplier_id <> OLD.supplier_id OR NOT (NEW.created_by_admin_id <=> OLD.created_by_admin_id)
    OR NEW.received_date IS NULL OR NEW.received_by_admin_id IS NULL
    OR NEW.order_date <> OLD.order_date OR NEW.received_date < NEW.order_date THEN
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
END//
DELIMITER ;
