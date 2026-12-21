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
