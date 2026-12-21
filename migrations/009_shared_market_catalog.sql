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
