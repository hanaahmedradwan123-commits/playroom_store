CREATE DATABASE boardgame_haven CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci;
USE boardgame_haven;

CREATE TABLE suppliers (
 supplier_id INT PRIMARY KEY AUTO_INCREMENT,
 supplier_name VARCHAR(100) NOT NULL CHECK (TRIM(supplier_name) <> ''),
 email VARCHAR(100), phone VARCHAR(20), address VARCHAR(255)
) ENGINE=InnoDB;
CREATE TABLE users (
 user_id INT PRIMARY KEY AUTO_INCREMENT,
 first_name VARCHAR(50) NOT NULL CHECK (TRIM(first_name) <> ''),
 last_name VARCHAR(50) NOT NULL CHECK (TRIM(last_name) <> ''),
 email VARCHAR(100) NOT NULL UNIQUE CHECK (email LIKE '%_@_%._%'),
 password_hash VARCHAR(255) NOT NULL,
 phone VARCHAR(20),
 role VARCHAR(8) NOT NULL DEFAULT 'CUSTOMER',
 supplier_id INT,
 CONSTRAINT fk_users_supplier FOREIGN KEY (supplier_id) REFERENCES suppliers(supplier_id),
 CONSTRAINT uq_users_supplier UNIQUE (supplier_id),
 CONSTRAINT chk_users_portal_role CHECK (
   (BINARY role IN ('ADMIN','CUSTOMER') AND supplier_id IS NULL)
   OR (BINARY role = 'SUPPLIER' AND supplier_id IS NOT NULL))
) ENGINE=InnoDB;
CREATE TABLE supplier_account_access (
 user_id INT NOT NULL,
 supplier_id INT NOT NULL,
 PRIMARY KEY (user_id, supplier_id),
 FOREIGN KEY (user_id) REFERENCES users(user_id) ON DELETE CASCADE,
 FOREIGN KEY (supplier_id) REFERENCES suppliers(supplier_id) ON DELETE CASCADE
) ENGINE=InnoDB;
CREATE TABLE categories (
 category_id INT PRIMARY KEY AUTO_INCREMENT,
 category_name VARCHAR(50) NOT NULL UNIQUE CHECK (TRIM(category_name) <> '')
) ENGINE=InnoDB;
CREATE TABLE products (
 product_id INT PRIMARY KEY AUTO_INCREMENT,
 category_id INT NOT NULL,
 product_name VARCHAR(100) NOT NULL CHECK (TRIM(product_name) <> ''),
 description TEXT NOT NULL,
 price DECIMAL(10,2) NOT NULL CHECK (price >= 0),
 stock_quantity INT NOT NULL DEFAULT 0 CHECK (stock_quantity >= 0),
 reorder_level INT NOT NULL DEFAULT 3 CHECK (reorder_level >= 0),
 min_players INT, max_players INT,
 min_age INT CHECK (min_age BETWEEN 1 AND 99),
 play_time INT CHECK (play_time > 0),
 image_path VARCHAR(255),
 is_active BOOLEAN NOT NULL DEFAULT TRUE CHECK (is_active IN (0,1)),
 FOREIGN KEY (category_id) REFERENCES categories(category_id),
 CHECK ((min_players IS NULL AND max_players IS NULL) OR
        (min_players IS NOT NULL AND max_players IS NOT NULL AND min_players > 0 AND max_players >= min_players))
) ENGINE=InnoDB;
CREATE TABLE product_suppliers (
 product_id INT NOT NULL,
 supplier_id INT NOT NULL,
 unit_cost DECIMAL(10,2),
 is_available BOOLEAN NOT NULL DEFAULT TRUE,
 CONSTRAINT chk_listing_unit_cost CHECK (unit_cost >= 0),
 CONSTRAINT chk_listing_available CHECK (is_available IN (0,1)),
 PRIMARY KEY (product_id, supplier_id),
 FOREIGN KEY (product_id) REFERENCES products(product_id),
 FOREIGN KEY (supplier_id) REFERENCES suppliers(supplier_id)
) ENGINE=InnoDB;
CREATE TABLE carts (
 cart_id INT PRIMARY KEY AUTO_INCREMENT,
 customer_id INT NOT NULL UNIQUE,
 FOREIGN KEY (customer_id) REFERENCES users(user_id)
) ENGINE=InnoDB;
CREATE TABLE cart_items (
 cart_id INT NOT NULL, product_id INT NOT NULL,
 quantity INT NOT NULL CHECK (quantity > 0),
 PRIMARY KEY (cart_id, product_id),
 FOREIGN KEY (cart_id) REFERENCES carts(cart_id) ON DELETE CASCADE,
 FOREIGN KEY (product_id) REFERENCES products(product_id)
) ENGINE=InnoDB;
CREATE TABLE promo_codes (
 promo_id INT PRIMARY KEY AUTO_INCREMENT,
 code VARCHAR(30) NOT NULL UNIQUE CHECK (TRIM(code) <> ''),
 discount_percent DECIMAL(5,2) NOT NULL CHECK (discount_percent > 0 AND discount_percent <= 100),
 start_date DATETIME NOT NULL, end_date DATETIME NOT NULL,
 is_active BOOLEAN NOT NULL DEFAULT TRUE CHECK (is_active IN (0,1)),
 CHECK (end_date >= start_date)
) ENGINE=InnoDB;
CREATE TABLE orders (
 order_id INT PRIMARY KEY AUTO_INCREMENT,
 customer_id INT NOT NULL, promo_id INT,
 order_date DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
 shipping_address VARCHAR(255) NOT NULL CHECK (TRIM(shipping_address) <> ''),
 order_status VARCHAR(10) NOT NULL DEFAULT 'COMPLETED'
   CHECK (BINARY order_status IN ('PENDING','COMPLETED','CANCELLED')),
 applied_discount_percent DECIMAL(5,2) NOT NULL DEFAULT 0,
 applied_code VARCHAR(30),
 FOREIGN KEY (customer_id) REFERENCES users(user_id),
 FOREIGN KEY (promo_id) REFERENCES promo_codes(promo_id),
 CHECK ((promo_id IS NULL AND applied_code IS NULL AND applied_discount_percent = 0)
     OR (promo_id IS NOT NULL AND applied_code IS NOT NULL AND applied_discount_percent > 0 AND applied_discount_percent <= 100))
) ENGINE=InnoDB;
CREATE TABLE order_items (
 order_id INT NOT NULL, product_id INT NOT NULL,
 quantity INT NOT NULL CHECK (quantity > 0),
 unit_price DECIMAL(10,2) NOT NULL CHECK (unit_price >= 0),
 purchased_name VARCHAR(100) NOT NULL CHECK (TRIM(purchased_name) <> ''),
 PRIMARY KEY (order_id, product_id),
 FOREIGN KEY (order_id) REFERENCES orders(order_id),
 FOREIGN KEY (product_id) REFERENCES products(product_id)
) ENGINE=InnoDB;
CREATE TABLE payments (
 payment_id INT PRIMARY KEY AUTO_INCREMENT,
 order_id INT NOT NULL UNIQUE,
 payment_method VARCHAR(20) GENERATED ALWAYS AS ('SIMULATED') VIRTUAL,
 payment_date DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
 amount DECIMAL(16,2) NOT NULL CHECK (amount >= 0),
 payment_status VARCHAR(7) NOT NULL DEFAULT 'PAID'
   CHECK (BINARY payment_status IN ('PENDING','PAID','FAILED')),
 FOREIGN KEY (order_id) REFERENCES orders(order_id)
) ENGINE=InnoDB;
CREATE TABLE supplier_orders (
 supplier_order_id INT PRIMARY KEY AUTO_INCREMENT,
 supplier_id INT NOT NULL,
 created_by_admin_id INT,
 received_by_admin_id INT,
 order_date DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
 approved_at DATETIME,
 approved_by_supplier_id INT,
 CONSTRAINT fk_supplier_order_approver FOREIGN KEY (approved_by_supplier_id) REFERENCES users(user_id),
 CONSTRAINT chk_supplier_order_approval CHECK (
   (approved_at IS NULL AND approved_by_supplier_id IS NULL)
   OR (approved_at IS NOT NULL AND approved_by_supplier_id IS NOT NULL AND approved_at >= order_date)),
 received_date DATETIME,
 denied_at DATETIME,
 denied_by_supplier_id INT,
 CONSTRAINT fk_supplier_order_denier FOREIGN KEY (denied_by_supplier_id) REFERENCES users(user_id),
 CONSTRAINT chk_supplier_order_denial CHECK (
   (denied_at IS NULL AND denied_by_supplier_id IS NULL)
   OR (denied_at IS NOT NULL AND denied_by_supplier_id IS NOT NULL
       AND denied_at >= COALESCE(approved_at, order_date) AND received_date IS NULL)),
 status VARCHAR(8) GENERATED ALWAYS AS (
   CASE WHEN received_date IS NOT NULL THEN 'RECEIVED'
        WHEN denied_at IS NOT NULL THEN 'DENIED' ELSE 'PENDING' END) VIRTUAL,
 FOREIGN KEY (supplier_id) REFERENCES suppliers(supplier_id),
 FOREIGN KEY (created_by_admin_id) REFERENCES users(user_id),
 FOREIGN KEY (received_by_admin_id) REFERENCES users(user_id),
 -- Legacy orders may have no recorded actor. Triggers require actors for new orders and receipts.
 CONSTRAINT chk_supplier_receipt_audit CHECK ((received_date IS NULL AND received_by_admin_id IS NULL)
     OR (received_date IS NOT NULL AND received_date >= order_date))
) ENGINE=InnoDB;
CREATE TABLE supplier_order_items (
 supplier_order_id INT NOT NULL, product_id INT NOT NULL,
 quantity INT NOT NULL CHECK (quantity > 0),
 unit_cost DECIMAL(10,2) NOT NULL DEFAULT 0.00 CHECK (unit_cost >= 0),
 cost_source VARCHAR(20) NOT NULL DEFAULT 'SIMULATED_QUOTE'
   CHECK (BINARY cost_source IN ('RECORDED','SIMULATED_QUOTE','SIMULATED_BACKFILL','SUPPLIER_LISTED')),
 PRIMARY KEY (supplier_order_id, product_id),
 FOREIGN KEY (supplier_order_id) REFERENCES supplier_orders(supplier_order_id),
 FOREIGN KEY (product_id) REFERENCES products(product_id)
) ENGINE=InnoDB;

-- Demo supplier bands vary by supplier. The midpoint is the proposed per-unit cost.
-- The catalogue price is only the basis for a simulated quote, not an actual supplier rate.
CREATE OR REPLACE VIEW supplier_price_estimates AS
SELECT p.product_id,s.supplier_id,
       COALESCE(ps.unit_cost, ROUND(p.price * (0.54 + 0.02 * MOD(s.supplier_id,5)),2)) AS min_unit_cost,
       COALESCE(ps.unit_cost, ROUND(p.price * (0.72 + 0.02 * MOD(s.supplier_id,5)),2)) AS max_unit_cost,
       COALESCE(ps.unit_cost, ROUND(p.price * (0.63 + 0.02 * MOD(s.supplier_id,5)),2)) AS quoted_unit_cost,
       IF(ps.unit_cost IS NULL,'SIMULATED_QUOTE','SUPPLIER_LISTED') AS cost_source
FROM products p CROSS JOIN suppliers s
LEFT JOIN product_suppliers ps ON ps.product_id=p.product_id AND ps.supplier_id=s.supplier_id;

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
-- Apply once to an existing 008 database. Back up first. Existing rows are preserved.
CREATE TABLE brands (
 brand_id INT PRIMARY KEY AUTO_INCREMENT,
 brand_name VARCHAR(120) NOT NULL UNIQUE
) ENGINE=InnoDB;
ALTER TABLE products
 MODIFY price DECIMAL(10,2) NULL,
 ADD COLUMN sku VARCHAR(80) NULL UNIQUE,
 ADD COLUMN arabic_name VARCHAR(150) NULL,
 ADD COLUMN brand_id INT NULL,
 ADD COLUMN subcategory VARCHAR(100) NULL,
 ADD COLUMN short_description VARCHAR(500) NULL,
 ADD COLUMN gameplay_instructions TEXT NULL,
 ADD COLUMN difficulty VARCHAR(20) NULL,
 ADD COLUMN game_language VARCHAR(80) NULL,
 ADD COLUMN market_price DECIMAL(10,2) NULL,
 ADD COLUMN market_discount DECIMAL(5,2) NULL,
 ADD COLUMN source_url VARCHAR(1000) NULL,
 ADD COLUMN source_note TEXT NULL,
 ADD COLUMN researched_at DATE NULL,
 ADD COLUMN data_origin VARCHAR(20) NOT NULL DEFAULT 'LEGACY_DEMO',
 ADD COLUMN approval_status VARCHAR(12) NOT NULL DEFAULT 'APPROVED',
 ADD COLUMN is_archived BOOLEAN NOT NULL DEFAULT FALSE,
 ADD COLUMN submitted_by_supplier_id INT NULL,
 ADD CONSTRAINT fk_products_brand FOREIGN KEY(brand_id) REFERENCES brands(brand_id),
 ADD CONSTRAINT fk_products_submitting_supplier FOREIGN KEY(submitted_by_supplier_id) REFERENCES suppliers(supplier_id),
 ADD CONSTRAINT uq_product_name UNIQUE(product_name),
 ADD CONSTRAINT chk_catalog_approval CHECK (approval_status IN ('APPROVED','PENDING','REJECTED')),
 ADD CONSTRAINT chk_catalog_archive CHECK (is_archived IN (0,1)),
 ADD CONSTRAINT chk_catalog_difficulty CHECK (difficulty IS NULL OR difficulty IN ('Easy','Medium','Hard')),
 ADD CONSTRAINT chk_market_price CHECK (market_price IS NULL OR market_price>0),
 ADD CONSTRAINT chk_market_discount CHECK (market_discount IS NULL OR market_discount BETWEEN 0 AND 100);
UPDATE products SET sku=CONCAT('PLAY-LEGACY-',LPAD(product_id,6,'0')) WHERE sku IS NULL;
CREATE TABLE product_categories (
 product_id INT NOT NULL,
 category_id INT NOT NULL,
 PRIMARY KEY(product_id,category_id),
 FOREIGN KEY(product_id) REFERENCES products(product_id) ON DELETE CASCADE,
 FOREIGN KEY(category_id) REFERENCES categories(category_id)
) ENGINE=InnoDB;
INSERT INTO product_categories SELECT product_id,category_id FROM products;
CREATE TABLE customer_wishlist (
 customer_id INT NOT NULL,
 product_id INT NOT NULL,
 created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
 PRIMARY KEY(customer_id,product_id),
 FOREIGN KEY(customer_id) REFERENCES users(user_id) ON DELETE CASCADE,
 FOREIGN KEY(product_id) REFERENCES products(product_id) ON DELETE CASCADE
) ENGINE=InnoDB;
ALTER TABLE product_suppliers ADD COLUMN supplier_stock INT NULL CHECK(supplier_stock IS NULL OR supplier_stock>=0);
-- Additive migration. Existing promotions and stock history are preserved.
ALTER TABLE promo_codes
 ADD COLUMN total_limit INT NULL CHECK(total_limit IS NULL OR total_limit>0),
 ADD COLUMN customer_limit INT NULL CHECK(customer_limit IS NULL OR customer_limit>0);
CREATE TABLE stock_adjustments (
 adjustment_id INT PRIMARY KEY AUTO_INCREMENT,
 product_id INT NOT NULL,
 admin_id INT NOT NULL,
 old_quantity INT NOT NULL,
 new_quantity INT NOT NULL,
 reason VARCHAR(255) NOT NULL,
 created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
 FOREIGN KEY(product_id) REFERENCES products(product_id),
 FOREIGN KEY(admin_id) REFERENCES users(user_id),
 CHECK(new_quantity>=0 AND old_quantity>new_quantity),
 CHECK(TRIM(reason)<>'')
) ENGINE=InnoDB;
-- Preserve promo IDs and historical order references. Reuse is by validity period.
ALTER TABLE promo_codes
 DROP INDEX code,
 ADD UNIQUE KEY uq_promo_code_start (code,start_date),
 ADD KEY idx_promo_code_period (code,start_date,end_date);
-- A single transactional write mutex prevents concurrent admin submissions
-- from creating overlapping campaigns, including when no matching code exists.
CREATE TABLE promo_campaign_write_lock (
 lock_id TINYINT PRIMARY KEY CHECK(lock_id=1)
) ENGINE=InnoDB;
INSERT INTO promo_campaign_write_lock(lock_id) VALUES (1);
