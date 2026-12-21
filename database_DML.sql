-- Complete initial data for Playroom. Load once on a fresh schema.
-- Original fictional demo records plus the researched market catalog and simulated stock.
-- Prices/source observations do not establish actual inventory or supplier relationships.

USE boardgame_haven;

SET time_zone = '+02:00';

START TRANSACTION;

INSERT INTO users (user_id,first_name,last_name,email,password_hash,role) VALUES
(1, 'Demo', 'Admin', 'admin@haven.test', 'scrypt:32768:8:1$soMpf0lQAqZRhrHD$7f5601dc66ab9ecad946a839397c0fcd291257097694358b22a5c1aceaefdbc106e16379a5bf0529c1f55ceca2063c476c2629cc54c05fe7b3df39cfed2ee177', 'ADMIN'),
(2, 'Second', 'Admin', 'admin2@haven.test', 'scrypt:32768:8:1$soMpf0lQAqZRhrHD$7f5601dc66ab9ecad946a839397c0fcd291257097694358b22a5c1aceaefdbc106e16379a5bf0529c1f55ceca2063c476c2629cc54c05fe7b3df39cfed2ee177', 'ADMIN'),
(3, 'Mariam', 'Demo', 'customer@haven.test', 'scrypt:32768:8:1$soMpf0lQAqZRhrHD$7f5601dc66ab9ecad946a839397c0fcd291257097694358b22a5c1aceaefdbc106e16379a5bf0529c1f55ceca2063c476c2629cc54c05fe7b3df39cfed2ee177', 'CUSTOMER'),
(4, 'Omar', 'Demo', 'customer2@haven.test', 'scrypt:32768:8:1$soMpf0lQAqZRhrHD$7f5601dc66ab9ecad946a839397c0fcd291257097694358b22a5c1aceaefdbc106e16379a5bf0529c1f55ceca2063c476c2629cc54c05fe7b3df39cfed2ee177', 'CUSTOMER'),
(5, 'Youssef', 'Demo', 'customer3@haven.test', 'scrypt:32768:8:1$soMpf0lQAqZRhrHD$7f5601dc66ab9ecad946a839397c0fcd291257097694358b22a5c1aceaefdbc106e16379a5bf0529c1f55ceca2063c476c2629cc54c05fe7b3df39cfed2ee177', 'CUSTOMER'),
(6, 'Salma', 'Demo', 'customer4@haven.test', 'scrypt:32768:8:1$soMpf0lQAqZRhrHD$7f5601dc66ab9ecad946a839397c0fcd291257097694358b22a5c1aceaefdbc106e16379a5bf0529c1f55ceca2063c476c2629cc54c05fe7b3df39cfed2ee177', 'CUSTOMER'),
(7, 'Aya', 'Demo', 'customer5@haven.test', 'scrypt:32768:8:1$soMpf0lQAqZRhrHD$7f5601dc66ab9ecad946a839397c0fcd291257097694358b22a5c1aceaefdbc106e16379a5bf0529c1f55ceca2063c476c2629cc54c05fe7b3df39cfed2ee177', 'CUSTOMER'),
(8, 'Hassan', 'Demo', 'customer6@haven.test', 'scrypt:32768:8:1$soMpf0lQAqZRhrHD$7f5601dc66ab9ecad946a839397c0fcd291257097694358b22a5c1aceaefdbc106e16379a5bf0529c1f55ceca2063c476c2629cc54c05fe7b3df39cfed2ee177', 'CUSTOMER'),
(9, 'Nada', 'Demo', 'customer7@haven.test', 'scrypt:32768:8:1$soMpf0lQAqZRhrHD$7f5601dc66ab9ecad946a839397c0fcd291257097694358b22a5c1aceaefdbc106e16379a5bf0529c1f55ceca2063c476c2629cc54c05fe7b3df39cfed2ee177', 'CUSTOMER'),
(10, 'Karim', 'Demo', 'customer8@haven.test', 'scrypt:32768:8:1$soMpf0lQAqZRhrHD$7f5601dc66ab9ecad946a839397c0fcd291257097694358b22a5c1aceaefdbc106e16379a5bf0529c1f55ceca2063c476c2629cc54c05fe7b3df39cfed2ee177', 'CUSTOMER'),
(11, 'Nour', 'Demo', 'customer9@haven.test', 'scrypt:32768:8:1$soMpf0lQAqZRhrHD$7f5601dc66ab9ecad946a839397c0fcd291257097694358b22a5c1aceaefdbc106e16379a5bf0529c1f55ceca2063c476c2629cc54c05fe7b3df39cfed2ee177', 'CUSTOMER'),
(12, 'Farah', 'Demo', 'customer10@haven.test', 'scrypt:32768:8:1$soMpf0lQAqZRhrHD$7f5601dc66ab9ecad946a839397c0fcd291257097694358b22a5c1aceaefdbc106e16379a5bf0529c1f55ceca2063c476c2629cc54c05fe7b3df39cfed2ee177', 'CUSTOMER'),
(13, 'Ali', 'Demo', 'customer11@haven.test', 'scrypt:32768:8:1$soMpf0lQAqZRhrHD$7f5601dc66ab9ecad946a839397c0fcd291257097694358b22a5c1aceaefdbc106e16379a5bf0529c1f55ceca2063c476c2629cc54c05fe7b3df39cfed2ee177', 'CUSTOMER'),
(14, 'Rana', 'Demo', 'customer12@haven.test', 'scrypt:32768:8:1$soMpf0lQAqZRhrHD$7f5601dc66ab9ecad946a839397c0fcd291257097694358b22a5c1aceaefdbc106e16379a5bf0529c1f55ceca2063c476c2629cc54c05fe7b3df39cfed2ee177', 'CUSTOMER');


INSERT INTO categories (category_id,category_name) VALUES
(1, 'Strategy Games'),
(2, 'Family Games'),
(3, 'Party Games'),
(4, 'Card Games'),
(5, 'Classic Games'),
(6, 'Puzzles'),
(7, 'Educational Games');


INSERT INTO suppliers (supplier_id,supplier_name,email,phone,address) VALUES
(1, 'Delta Tabletop', 'sales1@supplier.test', 'Demo ext. 101', 'Demo distribution office, Alexandria'),
(2, 'Alex Games Supply', 'sales2@supplier.test', 'Demo ext. 102', 'Demo trade office, Alexandria'),
(3, 'Orbit Distribution', 'sales3@supplier.test', 'Demo ext. 103', 'Demo distribution office, Cairo'),
(4, 'Gather & Play', 'sales4@supplier.test', 'Demo ext. 104', 'Demo trade office, Giza'),
(5, 'Nile Puzzle Studio', 'sales5@supplier.test', 'Demo ext. 105', 'Demo studio office, Alexandria');


-- Demo supplier accounts use the published demo password.
INSERT INTO users(first_name,last_name,email,password_hash,role,supplier_id)
SELECT 'Demo',LEFT(s.supplier_name,50),CONCAT('supplier',s.supplier_id,'@haven.test'),
       demo.password_hash,'SUPPLIER',s.supplier_id
FROM suppliers s CROSS JOIN (SELECT password_hash FROM users WHERE email='admin@haven.test') demo
ORDER BY s.supplier_id;

-- The lead demo supplier account can manage the other demo companies.
INSERT INTO supplier_account_access(user_id,supplier_id)
SELECT u.user_id,s.supplier_id FROM users u CROSS JOIN suppliers s
WHERE u.email='supplier1@haven.test' AND s.supplier_id<>u.supplier_id;

INSERT INTO products (product_id,product_name,category_id,price,stock_quantity,min_players,max_players,min_age,play_time,image_path,description,is_active) VALUES
(1, 'Terra Nova', 1, 1250, 25, 2, 4, 14, 90, 'terra.jpg', 'Build settlements across a valley of rivers and mountains.', 1),
(2, 'Mistwood Tales', 2, 980, 18, 1, 4, 12, 60, 'mistwood.jpg', 'Journey through an enchanted forest together.', 1),
(3, 'Empire Builders', 1, 1400, 10, 2, 5, 14, 120, 'empire.jpg', 'Trade, expand, and develop a prosperous kingdom.', 1),
(4, 'Star Voyagers', 1, 1150, 2, 2, 4, 12, 90, 'star.jpg', 'Chart a course to the edge of a distant galaxy.', 1),
(5, 'Willowdale Market', 2, 760, 13, 2, 4, 8, 45, 'willow.jpg', 'Trade produce and crafts in a lively village.', 1),
(6, 'Aeon Realms', 1, 1360, 0, 2, 5, 14, 120, 'aeon.jpg', 'Lead a floating realm through rival alliances.', 1),
(7, 'Lantern Festival', 3, 490, 15, 3, 8, 10, 35, 'demo-lantern-festival.jpg', 'Plan a colorful festival with your friends.', 1),
(8, 'Sandstone Road', 1, 870, 8, 2, 4, 12, 60, 'demo-sandstone-road.jpg', 'Connect desert towns with a trading network.', 1),
(9, 'Cairo Skyline', 6, 430, 7, NULL, NULL, 10, NULL, 'demo-cairo-skyline.jpg', 'Assemble an illustrated 500-piece skyline puzzle.', 1),
(10, 'Garden Builders', 2, 560, 12, 2, 4, 8, 35, 'demo-garden-builders.jpg', 'Arrange paths, ponds, and flowers in a shared garden.', 1),
(11, 'Word Relay', 3, 390, 16, 4, 10, 10, 25, 'demo-word-relay.jpg', 'Race the clock to connect ideas with one-word clues.', 1),
(12, 'Coral Cartographers', 1, 970, 9, 2, 4, 12, 65, 'demo-coral-cartographers.jpg', 'Map uncharted underwater habitats.', 1),
(13, 'Chess Set', 5, 480, 15, 2, 2, 6, NULL, 'demo-chess-set.jpg', 'A classic two-player chess set with folding board.', 1),
(14, 'City Signals', 4, 330, 20, 2, 6, 8, 20, 'demo-city-signals.jpg', 'Pair symbols before the other players run out of cards.', 1),
(15, 'Pocket Botanist', 7, 290, 11, 1, 4, 7, 25, 'demo-pocket-botanist.jpg', 'Learn to recognize plants with illustrated cards.', 1),
(16, 'Map of the Nile', 6, 550, 14, NULL, NULL, 12, NULL, 'demo-map-of-the-nile.jpg', 'Put together a 750-piece illustrated river map.', 1),
(17, 'Harbor Master', 2, 620, 16, 2, 4, 8, 45, 'demo-harbor-master.jpg', 'Organize boats and cargo at a bustling harbor.', 1),
(18, 'Comet Crash', 4, 340, 6, 2, 5, 8, 20, 'demo-comet-crash.jpg', 'Keep your spacecraft safe through a shower of comets.', 1),
(19, 'Hidden Hamlet', 3, 550, 0, 5, 10, 12, 35, 'demo-hidden-hamlet.jpg', 'Compare clues to work out which neighbor holds the key.', 1),
(20, 'Field Journal', 7, 380, 14, 1, 4, 8, 30, 'demo-field-journal.jpg', 'Identify tracks, habitats, and animal calls.', 1),
(21, 'Forest Crossing', 2, 510, 1, 2, 4, 7, 30, 'demo-forest-crossing.jpg', 'Work together to guide wildlife across the woodland.', 1),
(22, 'Archive Edition', 5, 420, 4, 2, 2, 8, 40, 'demo-archive-edition.jpg', 'An archived edition kept for demonstration.', 0);

-- Terra Nova can be sourced from both Delta Tabletop and Alex Games Supply.
INSERT INTO product_suppliers (product_id,supplier_id) VALUES
(1, 1),
(1, 2),
(2, 2),
(3, 1),
(4, 3),
(5, 2),
(6, 3),
(7, 4),
(8, 1),
(9, 5),
(10, 2),
(11, 4),
(12, 3),
(13, 5),
(14, 4),
(15, 5),
(16, 5),
(17, 2),
(18, 3),
(19, 4),
(20, 5),
(21, 2),
(22, 5);


INSERT INTO carts (cart_id,customer_id) VALUES
(1, 3),
(2, 4),
(3, 5),
(4, 6),
(5, 7),
(6, 8),
(7, 9),
(8, 10),
(9, 11),
(10, 12),
(11, 13),
(12, 14);


INSERT INTO cart_items (cart_id,product_id,quantity) VALUES
(2, 1, 1),
(3, 2, 2),
(4, 5, 1);


INSERT INTO promo_codes (promo_id,code,discount_percent,start_date,end_date,is_active) VALUES
 (1,'HAVEN10',10,NOW()-INTERVAL 90 DAY,NOW()+INTERVAL 365 DAY,1),
 (2,'PAST15',15,NOW()-INTERVAL 120 DAY,NOW()-INTERVAL 1 DAY,1),
 (3,'NEXT20',20,NOW()+INTERVAL 30 DAY,NOW()+INTERVAL 60 DAY,1),
 (4,'PAUSED5',5,NOW()-INTERVAL 1 DAY,NOW()+INTERVAL 30 DAY,0);

INSERT INTO orders (order_id,customer_id,promo_id,order_date,shipping_address,applied_discount_percent,applied_code,order_status)
        VALUES (1,4,NULL,NOW()-INTERVAL 24 DAY,'Demo address, Alexandria',0,NULL,'COMPLETED');

INSERT INTO order_items (order_id,product_id,quantity,unit_price,purchased_name) VALUES
(1, 2, 2, 980, 'Mistwood Tales'),
(1, 8, 1, 870, 'Sandstone Road');


INSERT INTO payments (order_id,payment_date,amount,payment_status)
        SELECT 1,NOW()-INTERVAL 24 DAY,ROUND(SUM(quantity*unit_price)*(100-0)/100,2),'PAID'
        FROM order_items WHERE order_id=1;

INSERT INTO orders (order_id,customer_id,promo_id,order_date,shipping_address,applied_discount_percent,applied_code,order_status)
        VALUES (2,5,NULL,NOW()-INTERVAL 23 DAY,'Demo address, Alexandria',0,NULL,'COMPLETED');

INSERT INTO order_items (order_id,product_id,quantity,unit_price,purchased_name) VALUES
(2, 3, 1, 1400, 'Empire Builders'),
(2, 9, 1, 430, 'Cairo Skyline');


INSERT INTO payments (order_id,payment_date,amount,payment_status)
        SELECT 2,NOW()-INTERVAL 23 DAY,ROUND(SUM(quantity*unit_price)*(100-0)/100,2),'PAID'
        FROM order_items WHERE order_id=2;

INSERT INTO orders (order_id,customer_id,promo_id,order_date,shipping_address,applied_discount_percent,applied_code,order_status)
        VALUES (3,6,1,NOW()-INTERVAL 22 DAY,'Demo address, Alexandria',10,'HAVEN10','COMPLETED');

INSERT INTO order_items (order_id,product_id,quantity,unit_price,purchased_name) VALUES
(3, 4, 2, 1150, 'Star Voyagers'),
(3, 10, 1, 560, 'Garden Builders');


INSERT INTO payments (order_id,payment_date,amount,payment_status)
        SELECT 3,NOW()-INTERVAL 22 DAY,ROUND(SUM(quantity*unit_price)*(100-10)/100,2),'PAID'
        FROM order_items WHERE order_id=3;

INSERT INTO orders (order_id,customer_id,promo_id,order_date,shipping_address,applied_discount_percent,applied_code,order_status)
        VALUES (4,7,NULL,NOW()-INTERVAL 21 DAY,'Demo address, Alexandria',0,NULL,'COMPLETED');

INSERT INTO order_items (order_id,product_id,quantity,unit_price,purchased_name) VALUES
(4, 5, 1, 760, 'Willowdale Market'),
(4, 11, 1, 390, 'Word Relay');


INSERT INTO payments (order_id,payment_date,amount,payment_status)
        SELECT 4,NOW()-INTERVAL 21 DAY,ROUND(SUM(quantity*unit_price)*(100-0)/100,2),'PAID'
        FROM order_items WHERE order_id=4;

INSERT INTO orders (order_id,customer_id,promo_id,order_date,shipping_address,applied_discount_percent,applied_code,order_status)
        VALUES (5,8,NULL,NOW()-INTERVAL 20 DAY,'Demo address, Alexandria',0,NULL,'COMPLETED');

INSERT INTO order_items (order_id,product_id,quantity,unit_price,purchased_name) VALUES
(5, 1, 2, 1250, 'Terra Nova'),
(5, 12, 1, 970, 'Coral Cartographers');


INSERT INTO payments (order_id,payment_date,amount,payment_status)
        SELECT 5,NOW()-INTERVAL 20 DAY,ROUND(SUM(quantity*unit_price)*(100-0)/100,2),'PAID'
        FROM order_items WHERE order_id=5;

INSERT INTO orders (order_id,customer_id,promo_id,order_date,shipping_address,applied_discount_percent,applied_code,order_status)
        VALUES (6,9,1,NOW()-INTERVAL 19 DAY,'Demo address, Alexandria',10,'HAVEN10','COMPLETED');

INSERT INTO order_items (order_id,product_id,quantity,unit_price,purchased_name) VALUES
(6, 2, 1, 980, 'Mistwood Tales'),
(6, 13, 1, 480, 'Chess Set');


INSERT INTO payments (order_id,payment_date,amount,payment_status)
        SELECT 6,NOW()-INTERVAL 19 DAY,ROUND(SUM(quantity*unit_price)*(100-10)/100,2),'PAID'
        FROM order_items WHERE order_id=6;

INSERT INTO orders (order_id,customer_id,promo_id,order_date,shipping_address,applied_discount_percent,applied_code,order_status)
        VALUES (7,10,NULL,NOW()-INTERVAL 18 DAY,'Demo address, Alexandria',0,NULL,'COMPLETED');

INSERT INTO order_items (order_id,product_id,quantity,unit_price,purchased_name) VALUES
(7, 3, 2, 1400, 'Empire Builders'),
(7, 14, 1, 330, 'City Signals');


INSERT INTO payments (order_id,payment_date,amount,payment_status)
        SELECT 7,NOW()-INTERVAL 18 DAY,ROUND(SUM(quantity*unit_price)*(100-0)/100,2),'PAID'
        FROM order_items WHERE order_id=7;

INSERT INTO orders (order_id,customer_id,promo_id,order_date,shipping_address,applied_discount_percent,applied_code,order_status)
        VALUES (8,3,NULL,NOW()-INTERVAL 17 DAY,'Demo address, Alexandria',0,NULL,'COMPLETED');

INSERT INTO order_items (order_id,product_id,quantity,unit_price,purchased_name) VALUES
(8, 4, 1, 1150, 'Star Voyagers'),
(8, 15, 1, 290, 'Pocket Botanist');


INSERT INTO payments (order_id,payment_date,amount,payment_status)
        SELECT 8,NOW()-INTERVAL 17 DAY,ROUND(SUM(quantity*unit_price)*(100-0)/100,2),'PAID'
        FROM order_items WHERE order_id=8;

INSERT INTO orders (order_id,customer_id,promo_id,order_date,shipping_address,applied_discount_percent,applied_code,order_status)
        VALUES (9,4,1,NOW()-INTERVAL 16 DAY,'Demo address, Alexandria',10,'HAVEN10','COMPLETED');

INSERT INTO order_items (order_id,product_id,quantity,unit_price,purchased_name) VALUES
(9, 5, 2, 760, 'Willowdale Market'),
(9, 16, 1, 550, 'Map of the Nile');


INSERT INTO payments (order_id,payment_date,amount,payment_status)
        SELECT 9,NOW()-INTERVAL 16 DAY,ROUND(SUM(quantity*unit_price)*(100-10)/100,2),'PAID'
        FROM order_items WHERE order_id=9;

INSERT INTO orders (order_id,customer_id,promo_id,order_date,shipping_address,applied_discount_percent,applied_code,order_status)
        VALUES (10,5,NULL,NOW()-INTERVAL 15 DAY,'Demo address, Alexandria',0,NULL,'COMPLETED');

INSERT INTO order_items (order_id,product_id,quantity,unit_price,purchased_name) VALUES
(10, 1, 1, 1250, 'Terra Nova'),
(10, 7, 1, 490, 'Lantern Festival');


INSERT INTO payments (order_id,payment_date,amount,payment_status)
        SELECT 10,NOW()-INTERVAL 15 DAY,ROUND(SUM(quantity*unit_price)*(100-0)/100,2),'PAID'
        FROM order_items WHERE order_id=10;

INSERT INTO orders (order_id,customer_id,promo_id,order_date,shipping_address,applied_discount_percent,applied_code,order_status)
        VALUES (11,6,NULL,NOW()-INTERVAL 14 DAY,'Demo address, Alexandria',0,NULL,'COMPLETED');

INSERT INTO order_items (order_id,product_id,quantity,unit_price,purchased_name) VALUES
(11, 2, 2, 980, 'Mistwood Tales'),
(11, 8, 1, 870, 'Sandstone Road');


INSERT INTO payments (order_id,payment_date,amount,payment_status)
        SELECT 11,NOW()-INTERVAL 14 DAY,ROUND(SUM(quantity*unit_price)*(100-0)/100,2),'PAID'
        FROM order_items WHERE order_id=11;

INSERT INTO orders (order_id,customer_id,promo_id,order_date,shipping_address,applied_discount_percent,applied_code,order_status)
        VALUES (12,7,1,NOW()-INTERVAL 13 DAY,'Demo address, Alexandria',10,'HAVEN10','COMPLETED');

INSERT INTO order_items (order_id,product_id,quantity,unit_price,purchased_name) VALUES
(12, 3, 1, 1400, 'Empire Builders'),
(12, 9, 1, 430, 'Cairo Skyline');


INSERT INTO payments (order_id,payment_date,amount,payment_status)
        SELECT 12,NOW()-INTERVAL 13 DAY,ROUND(SUM(quantity*unit_price)*(100-10)/100,2),'PAID'
        FROM order_items WHERE order_id=12;

INSERT INTO orders (order_id,customer_id,promo_id,order_date,shipping_address,applied_discount_percent,applied_code,order_status)
        VALUES (13,8,NULL,NOW()-INTERVAL 12 DAY,'Demo address, Alexandria',0,NULL,'COMPLETED');

INSERT INTO order_items (order_id,product_id,quantity,unit_price,purchased_name) VALUES
(13, 4, 2, 1150, 'Star Voyagers'),
(13, 10, 1, 560, 'Garden Builders');


INSERT INTO payments (order_id,payment_date,amount,payment_status)
        SELECT 13,NOW()-INTERVAL 12 DAY,ROUND(SUM(quantity*unit_price)*(100-0)/100,2),'PAID'
        FROM order_items WHERE order_id=13;

INSERT INTO orders (order_id,customer_id,promo_id,order_date,shipping_address,applied_discount_percent,applied_code,order_status)
        VALUES (14,9,NULL,NOW()-INTERVAL 11 DAY,'Demo address, Alexandria',0,NULL,'COMPLETED');

INSERT INTO order_items (order_id,product_id,quantity,unit_price,purchased_name) VALUES
(14, 5, 1, 760, 'Willowdale Market'),
(14, 11, 1, 390, 'Word Relay');


INSERT INTO payments (order_id,payment_date,amount,payment_status)
        SELECT 14,NOW()-INTERVAL 11 DAY,ROUND(SUM(quantity*unit_price)*(100-0)/100,2),'PAID'
        FROM order_items WHERE order_id=14;

INSERT INTO orders (order_id,customer_id,promo_id,order_date,shipping_address,applied_discount_percent,applied_code,order_status)
        VALUES (15,10,1,NOW()-INTERVAL 10 DAY,'Demo address, Alexandria',10,'HAVEN10','COMPLETED');

INSERT INTO order_items (order_id,product_id,quantity,unit_price,purchased_name) VALUES
(15, 1, 2, 1250, 'Terra Nova'),
(15, 12, 1, 970, 'Coral Cartographers');


INSERT INTO payments (order_id,payment_date,amount,payment_status)
        SELECT 15,NOW()-INTERVAL 10 DAY,ROUND(SUM(quantity*unit_price)*(100-10)/100,2),'PAID'
        FROM order_items WHERE order_id=15;

INSERT INTO orders (order_id,customer_id,promo_id,order_date,shipping_address,applied_discount_percent,applied_code,order_status)
        VALUES (16,3,NULL,NOW()-INTERVAL 9 DAY,'Demo address, Alexandria',0,NULL,'COMPLETED');

INSERT INTO order_items (order_id,product_id,quantity,unit_price,purchased_name) VALUES
(16, 2, 1, 980, 'Mistwood Tales'),
(16, 13, 1, 480, 'Chess Set');


INSERT INTO payments (order_id,payment_date,amount,payment_status)
        SELECT 16,NOW()-INTERVAL 9 DAY,ROUND(SUM(quantity*unit_price)*(100-0)/100,2),'PAID'
        FROM order_items WHERE order_id=16;

INSERT INTO orders (order_id,customer_id,promo_id,order_date,shipping_address,applied_discount_percent,applied_code,order_status)
        VALUES (17,4,NULL,NOW()-INTERVAL 8 DAY,'Demo address, Alexandria',0,NULL,'COMPLETED');

INSERT INTO order_items (order_id,product_id,quantity,unit_price,purchased_name) VALUES
(17, 3, 2, 1400, 'Empire Builders'),
(17, 14, 1, 330, 'City Signals');


INSERT INTO payments (order_id,payment_date,amount,payment_status)
        SELECT 17,NOW()-INTERVAL 8 DAY,ROUND(SUM(quantity*unit_price)*(100-0)/100,2),'PAID'
        FROM order_items WHERE order_id=17;

INSERT INTO orders (order_id,customer_id,promo_id,order_date,shipping_address,applied_discount_percent,applied_code,order_status)
        VALUES (18,5,1,NOW()-INTERVAL 7 DAY,'Demo address, Alexandria',10,'HAVEN10','COMPLETED');

INSERT INTO order_items (order_id,product_id,quantity,unit_price,purchased_name) VALUES
(18, 4, 1, 1150, 'Star Voyagers'),
(18, 15, 1, 290, 'Pocket Botanist');


INSERT INTO payments (order_id,payment_date,amount,payment_status)
        SELECT 18,NOW()-INTERVAL 7 DAY,ROUND(SUM(quantity*unit_price)*(100-10)/100,2),'PAID'
        FROM order_items WHERE order_id=18;

INSERT INTO orders (order_id,customer_id,promo_id,order_date,shipping_address,applied_discount_percent,applied_code,order_status)
        VALUES (19,6,NULL,NOW()-INTERVAL 6 DAY,'Demo address, Alexandria',0,NULL,'COMPLETED');

INSERT INTO order_items (order_id,product_id,quantity,unit_price,purchased_name) VALUES
(19, 5, 2, 760, 'Willowdale Market'),
(19, 16, 1, 550, 'Map of the Nile');


INSERT INTO payments (order_id,payment_date,amount,payment_status)
        SELECT 19,NOW()-INTERVAL 6 DAY,ROUND(SUM(quantity*unit_price)*(100-0)/100,2),'PAID'
        FROM order_items WHERE order_id=19;

INSERT INTO orders (order_id,customer_id,promo_id,order_date,shipping_address,applied_discount_percent,applied_code,order_status)
        VALUES (20,7,NULL,NOW()-INTERVAL 5 DAY,'Demo address, Alexandria',0,NULL,'COMPLETED');

INSERT INTO order_items (order_id,product_id,quantity,unit_price,purchased_name) VALUES
(20, 1, 1, 1250, 'Terra Nova'),
(20, 7, 1, 490, 'Lantern Festival');


INSERT INTO payments (order_id,payment_date,amount,payment_status)
        SELECT 20,NOW()-INTERVAL 5 DAY,ROUND(SUM(quantity*unit_price)*(100-0)/100,2),'PAID'
        FROM order_items WHERE order_id=20;

INSERT INTO orders (order_id,customer_id,promo_id,order_date,shipping_address,applied_discount_percent,applied_code,order_status)
        VALUES (21,8,1,NOW()-INTERVAL 4 DAY,'Demo address, Alexandria',10,'HAVEN10','COMPLETED');

INSERT INTO order_items (order_id,product_id,quantity,unit_price,purchased_name) VALUES
(21, 2, 2, 980, 'Mistwood Tales'),
(21, 8, 1, 870, 'Sandstone Road');


INSERT INTO payments (order_id,payment_date,amount,payment_status)
        SELECT 21,NOW()-INTERVAL 4 DAY,ROUND(SUM(quantity*unit_price)*(100-10)/100,2),'PAID'
        FROM order_items WHERE order_id=21;

INSERT INTO orders (order_id,customer_id,promo_id,order_date,shipping_address,applied_discount_percent,applied_code,order_status)
        VALUES (22,9,NULL,NOW()-INTERVAL 3 DAY,'Demo address, Alexandria',0,NULL,'COMPLETED');

INSERT INTO order_items (order_id,product_id,quantity,unit_price,purchased_name) VALUES
(22, 3, 1, 1400, 'Empire Builders'),
(22, 9, 1, 430, 'Cairo Skyline');


INSERT INTO payments (order_id,payment_date,amount,payment_status)
        SELECT 22,NOW()-INTERVAL 3 DAY,ROUND(SUM(quantity*unit_price)*(100-0)/100,2),'PAID'
        FROM order_items WHERE order_id=22;

INSERT INTO orders (order_id,customer_id,promo_id,order_date,shipping_address,applied_discount_percent,applied_code,order_status)
        VALUES (23,10,NULL,NOW()-INTERVAL 2 DAY,'Demo address, Alexandria',0,NULL,'COMPLETED');

INSERT INTO order_items (order_id,product_id,quantity,unit_price,purchased_name) VALUES
(23, 4, 2, 1150, 'Star Voyagers'),
(23, 10, 1, 560, 'Garden Builders');


INSERT INTO payments (order_id,payment_date,amount,payment_status)
        SELECT 23,NOW()-INTERVAL 2 DAY,ROUND(SUM(quantity*unit_price)*(100-0)/100,2),'PAID'
        FROM order_items WHERE order_id=23;

INSERT INTO orders (order_id,customer_id,promo_id,order_date,shipping_address,applied_discount_percent,applied_code,order_status)
        VALUES (24,3,1,NOW()-INTERVAL 1 DAY,'Demo address, Alexandria',10,'HAVEN10','COMPLETED');

INSERT INTO order_items (order_id,product_id,quantity,unit_price,purchased_name) VALUES
(24, 5, 1, 760, 'Willowdale Market'),
(24, 11, 1, 390, 'Word Relay');


INSERT INTO payments (order_id,payment_date,amount,payment_status)
        SELECT 24,NOW()-INTERVAL 1 DAY,ROUND(SUM(quantity*unit_price)*(100-10)/100,2),'PAID'
        FROM order_items WHERE order_id=24;

INSERT INTO supplier_orders (supplier_order_id,supplier_id,created_by_admin_id) VALUES
(1, 1, 1),
(2, 3, 2),
(3, 2, 1);


-- Unit costs are assigned by the supplier quote trigger.
INSERT INTO supplier_order_items (supplier_order_id,product_id,quantity) VALUES
(1, 1, 8),
(1, 3, 5),
(2, 6, 12),
(2, 4, 7),
(3, 5, 5);


UPDATE supplier_orders SET approved_at=NOW(), approved_by_supplier_id=(
 SELECT user_id FROM users WHERE supplier_id=2
) WHERE supplier_order_id=3;

UPDATE supplier_orders SET received_date=NOW(), received_by_admin_id=2 WHERE supplier_order_id=3;


-- Catalog metadata for the original demo seed (migration 009 schema).
UPDATE products SET sku=CONCAT('PLAY-LEGACY-',LPAD(product_id,6,'0')) WHERE sku IS NULL;
INSERT IGNORE INTO product_categories(product_id,category_id) SELECT product_id,category_id FROM products;

-- BEGIN MARKET CATALOG AND INVENTORY

-- Market catalog: categories, supplier, users, brands, products and junction tables
INSERT INTO categories (category_id, category_name) VALUES (9, 'Board Games');
INSERT INTO categories (category_id, category_name) VALUES (10, 'Egyptian Games');
INSERT INTO categories (category_id, category_name) VALUES (14, 'Kids Games');
INSERT INTO categories (category_id, category_name) VALUES (15, 'Two-Player Games');
INSERT INTO categories (category_id, category_name) VALUES (16, 'Trading Card Games');
INSERT INTO suppliers (supplier_id, supplier_name, address) VALUES (6, 'Playroom Market Catalog — DEMO (unverified sourcing)', 'Demonstration only; not an actual distributor');
INSERT INTO users (user_id, first_name, last_name, email, password_hash, role, supplier_id) VALUES (20, 'Market', 'Demo', 'market-demo@haven.test', 'scrypt:32768:8:1$soMpf0lQAqZRhrHD$7f5601dc66ab9ecad946a839397c0fcd291257097694358b22a5c1aceaefdbc106e16379a5bf0529c1f55ceca2063c476c2629cc54c05fe7b3df39cfed2ee177', 'SUPPLIER', 6);
INSERT INTO brands (brand_id, brand_name) VALUES (1, '2oolameme');
INSERT INTO products (product_id, category_id, product_name, description, price, stock_quantity, reorder_level, min_players, max_players, min_age, play_time, is_active, sku, arabic_name, brand_id, subcategory, short_description, gameplay_instructions, difficulty, game_language, market_price, market_discount, source_url, source_note, researched_at, data_origin, approval_status) VALUES (23, 10, '2ool Aw E3mel', 'Interactive truth-or-dare board game based on reader submissions.', 420.00, 0, 5, 2, 6, 13, 40, 1, 'PLAY-2OOL-AW-E3MEL-1C23E984', 'قول أو اعمل', 1, 'Egyptian Games', 'Interactive truth-or-dare board game based on reader submissions.', 'Play with the board and choose a truth question or dare from the decks.', NULL, NULL, 420.00, NULL, 'https://2oolameme.com/products/2ool-aw-e3mel', 'Egyptian/official listing observed; not Playroom inventory. Market listing observed through web retrieval on 2026-12-20; source crawl may be older. Retailer stock is not Playroom stock; supplier relationship not established. Arabic title is a search transliteration unless marked sourced. Source image not imported (reuse permission not verified). 40+ minutes per publisher. source_availability: Listed with Add to Cart source_availability: Listed with Add to Cart Arabic name is an unverified transliteration for search.', CURDATE(), 'MARKET_VERIFIED', 'APPROVED');
INSERT INTO product_categories (product_id, category_id) VALUES (23, 9);
INSERT INTO product_categories (product_id, category_id) VALUES (23, 10);
INSERT INTO product_categories (product_id, category_id) VALUES (23, 3);
INSERT INTO product_categories (product_id, category_id) VALUES (23, 15);
INSERT INTO product_suppliers (product_id, supplier_id, is_available) VALUES (23, 6, 0);
INSERT INTO products (product_id, category_id, product_name, description, price, stock_quantity, reorder_level, min_players, max_players, min_age, play_time, is_active, sku, arabic_name, brand_id, subcategory, short_description, gameplay_instructions, difficulty, game_language, market_price, market_discount, source_url, source_note, researched_at, data_origin, approval_status) VALUES (24, 10, '2ool Aw E3mel Extreme', 'A tougher edition of the truth-or-dare board game.', 420.00, 0, 5, 2, 6, 13, 40, 1, 'PLAY-2OOL-AW-E3MEL-EXTREME-41242860', 'قول أو اعمل إكستريم', 1, 'Egyptian Games', 'A tougher edition of the truth-or-dare board game.', 'Take turns handling questions or dares from the more challenging decks.', NULL, NULL, 420.00, NULL, 'https://2oolameme.com/products/2ool-aw-e3mel-extreme', 'Egyptian/official listing observed; not Playroom inventory. Market listing observed through web retrieval on 2026-12-20; source crawl may be older. Retailer stock is not Playroom stock; supplier relationship not established. Arabic title is a search transliteration unless marked sourced. Source image not imported (reuse permission not verified). 40+ minutes per publisher. Arabic name is an unverified transliteration for search.', CURDATE(), 'MARKET_VERIFIED', 'APPROVED');
INSERT INTO product_categories (product_id, category_id) VALUES (24, 9);
INSERT INTO product_categories (product_id, category_id) VALUES (24, 10);
INSERT INTO product_categories (product_id, category_id) VALUES (24, 3);
INSERT INTO product_categories (product_id, category_id) VALUES (24, 15);
INSERT INTO product_suppliers (product_id, supplier_id, is_available) VALUES (24, 6, 0);
INSERT INTO products (product_id, category_id, product_name, description, price, stock_quantity, reorder_level, min_players, max_players, min_age, play_time, is_active, sku, arabic_name, brand_id, subcategory, short_description, gameplay_instructions, difficulty, game_language, market_price, market_discount, source_url, source_note, researched_at, data_origin, approval_status) VALUES (25, 10, '2ool Aw E3mel Geib', 'Portable truth-or-dare card game with a coin.', 80.00, 0, 5, NULL, NULL, 13, 20, 1, 'PLAY-2OOL-AW-E3MEL-GEIB-9A951751', 'قول أو اعمل جيب', 1, 'Egyptian Games', 'Portable truth-or-dare card game with a coin.', 'Flip the coin to select a question or dare.', NULL, NULL, 80.00, NULL, 'https://2oolameme.com/products/2ool-aw-e3mel-geib', 'Egyptian/official listing observed; not Playroom inventory. Market listing observed through web retrieval on 2026-12-20; source crawl may be older. Retailer stock is not Playroom stock; supplier relationship not established. Arabic title is a search transliteration unless marked sourced. Source image not imported (reuse permission not verified). 20+ minutes; no maximum player count stated. Arabic title from Arabic publisher page.', CURDATE(), 'MARKET_VERIFIED', 'APPROVED');
INSERT INTO product_categories (product_id, category_id) VALUES (25, 4);
INSERT INTO product_categories (product_id, category_id) VALUES (25, 10);
INSERT INTO product_categories (product_id, category_id) VALUES (25, 3);
INSERT INTO product_suppliers (product_id, supplier_id, is_available) VALUES (25, 6, 0);
INSERT INTO products (product_id, category_id, product_name, description, price, stock_quantity, reorder_level, min_players, max_players, min_age, play_time, is_active, sku, arabic_name, brand_id, subcategory, short_description, gameplay_instructions, difficulty, game_language, market_price, market_discount, source_url, source_note, researched_at, data_origin, approval_status) VALUES (26, 10, '2ool Aw E3mel Extreme Geib', 'A pocket-sized edition of the tougher truth-or-dare game.', 80.00, 0, 5, NULL, NULL, 13, 20, 1, 'PLAY-2OOL-AW-E3MEL-EXTREME-GEIB-521B1085', 'قول أو اعمل إكستريم جيب', 1, 'Egyptian Games', 'A pocket-sized edition of the tougher truth-or-dare game.', 'Flip the coin and select a truth or dare from the corresponding deck.', NULL, NULL, 80.00, NULL, 'https://2oolameme.com/products/2ool-aw-e3mel-extreme-geib', 'Egyptian/official listing observed; not Playroom inventory. Market listing observed through web retrieval on 2026-12-20; source crawl may be older. Retailer stock is not Playroom stock; supplier relationship not established. Arabic title is a search transliteration unless marked sourced. Source image not imported (reuse permission not verified). 20+ minutes; no maximum player count stated. Arabic name is an unverified transliteration for search.', CURDATE(), 'MARKET_VERIFIED', 'APPROVED');
INSERT INTO product_categories (product_id, category_id) VALUES (26, 4);
INSERT INTO product_categories (product_id, category_id) VALUES (26, 10);
INSERT INTO product_categories (product_id, category_id) VALUES (26, 3);
INSERT INTO product_suppliers (product_id, supplier_id, is_available) VALUES (26, 6, 0);
INSERT INTO brands (brand_id, brand_name) VALUES (5, 'Casino Al3ab');
INSERT INTO products (product_id, category_id, product_name, description, price, stock_quantity, reorder_level, min_players, max_players, min_age, play_time, is_active, sku, arabic_name, brand_id, subcategory, short_description, gameplay_instructions, difficulty, game_language, market_price, market_discount, source_url, source_note, researched_at, data_origin, approval_status) VALUES (27, 10, 'Casino Al3ab', 'Three different games centred around Egyptian films, songs and social challenges.', 350.00, 0, 5, NULL, NULL, NULL, NULL, 1, 'PLAY-CASINO-AL3AB-28F01C15', 'كازينو العاب', 5, 'Egyptian Games', 'Three different games centred around Egyptian films, songs and social challenges.', 'Choose one of the three games and tackle its prompts.', NULL, NULL, 350.00, NULL, 'https://casinoal3ab.com/products/casino-al3ab', 'Egyptian/official listing observed; not Playroom inventory. Market listing observed through web retrieval on 2026-12-20; source crawl may be older. Retailer stock is not Playroom stock; supplier relationship not established. Arabic title is a search transliteration unless marked sourced. Source image not imported (reuse permission not verified). Publisher page is older and availability conflicting; do not infer stock.', CURDATE(), 'MARKET_VERIFIED', 'APPROVED');
INSERT INTO product_categories (product_id, category_id) VALUES (27, 4);
INSERT INTO product_categories (product_id, category_id) VALUES (27, 10);
INSERT INTO product_categories (product_id, category_id) VALUES (27, 3);
INSERT INTO product_suppliers (product_id, supplier_id, is_available) VALUES (27, 6, 0);
INSERT INTO products (product_id, category_id, product_name, description, price, stock_quantity, reorder_level, min_players, max_players, min_age, play_time, is_active, sku, arabic_name, brand_id, subcategory, short_description, gameplay_instructions, difficulty, game_language, market_price, market_discount, source_url, source_note, researched_at, data_origin, approval_status) VALUES (28, 10, 'Gam3ya w Dayra', 'A cinema and performance card game with three types of cards.', 300.00, 0, 5, NULL, NULL, NULL, NULL, 1, 'PLAY-GAM3YA-W-DAYRA-BCFC72DF', 'جمعية ودايرة', 5, 'Egyptian Games', 'A cinema and performance card game with three types of cards.', 'Roll the die to select a collection objective, then complete it using the actor, film or special cards.', NULL, NULL, 300.00, NULL, 'https://casinoal3ab.com/products/gam3ya-w-dayra', 'Egyptian/official listing observed; not Playroom inventory. Market listing observed through web retrieval on 2026-12-20; source crawl may be older. Retailer stock is not Playroom stock; supplier relationship not established. Arabic title is a search transliteration unless marked sourced. Source image not imported (reuse permission not verified). Publisher says any group size; numerical range unstated.', CURDATE(), 'MARKET_VERIFIED', 'APPROVED');
INSERT INTO product_categories (product_id, category_id) VALUES (28, 4);
INSERT INTO product_categories (product_id, category_id) VALUES (28, 10);
INSERT INTO product_categories (product_id, category_id) VALUES (28, 3);
INSERT INTO product_suppliers (product_id, supplier_id, is_available) VALUES (28, 6, 0);
INSERT INTO products (product_id, category_id, product_name, description, price, stock_quantity, reorder_level, min_players, max_players, min_age, play_time, is_active, sku, arabic_name, brand_id, subcategory, short_description, gameplay_instructions, difficulty, game_language, market_price, market_discount, source_url, source_note, researched_at, data_origin, approval_status) VALUES (29, 10, 'Mahdsh Byl3bha Bl Sahel', 'Three different film and social party activities in one set.', 350.00, 0, 5, NULL, NULL, NULL, NULL, 1, 'PLAY-MAHDSH-BYL3BHA-BL-SAHEL-7D170674', 'محدش بيلعبها بالساهل', 5, 'Egyptian Games', 'Three different film and social party activities in one set.', 'Choose one of the three distinct games and play its prompts.', NULL, NULL, 350.00, NULL, 'https://casinoal3ab.com/products/mahadsh-byl3bha-belsahel', 'Egyptian/official listing observed; not Playroom inventory. Market listing observed through web retrieval on 2026-12-20; source crawl may be older. Retailer stock is not Playroom stock; supplier relationship not established. Arabic title is a search transliteration unless marked sourced. Source image not imported (reuse permission not verified). Older source displayed sold out.', CURDATE(), 'MARKET_VERIFIED', 'APPROVED');
INSERT INTO product_categories (product_id, category_id) VALUES (29, 4);
INSERT INTO product_categories (product_id, category_id) VALUES (29, 10);
INSERT INTO product_categories (product_id, category_id) VALUES (29, 3);
INSERT INTO product_suppliers (product_id, supplier_id, is_available) VALUES (29, 6, 0);
INSERT INTO products (product_id, category_id, product_name, description, price, stock_quantity, reorder_level, min_players, max_players, min_age, play_time, is_active, sku, arabic_name, brand_id, subcategory, short_description, gameplay_instructions, difficulty, game_language, market_price, market_discount, source_url, source_note, researched_at, data_origin, approval_status) VALUES (30, 10, 'Ana Msh 3arefni', 'Character-guessing party game with wearable card holders.', 330.00, 0, 5, 2, 8, 13, 30, 1, 'PLAY-ANA-MSH-3AREFNI-567C4CA6', 'أنا مش عارفني', 1, 'Egyptian Games', 'Character-guessing party game with wearable card holders.', 'Put a character card in the supplied glasses without looking; ask questions and guess the identity.', NULL, NULL, 330.00, NULL, 'https://2oolameme.com/products/ana-msh-3arefni', 'Egyptian/official listing observed; not Playroom inventory. Market listing observed through web retrieval on 2026-12-20; source crawl may be older. Retailer stock is not Playroom stock; supplier relationship not established. Arabic title is a search transliteration unless marked sourced. Source image not imported (reuse permission not verified). 30+ minutes. Arabic name is an unverified transliteration for search.', CURDATE(), 'MARKET_VERIFIED', 'APPROVED');
INSERT INTO product_categories (product_id, category_id) VALUES (30, 4);
INSERT INTO product_categories (product_id, category_id) VALUES (30, 10);
INSERT INTO product_categories (product_id, category_id) VALUES (30, 2);
INSERT INTO product_categories (product_id, category_id) VALUES (30, 3);
INSERT INTO product_categories (product_id, category_id) VALUES (30, 15);
INSERT INTO product_suppliers (product_id, supplier_id, is_available) VALUES (30, 6, 0);
INSERT INTO products (product_id, category_id, product_name, description, price, stock_quantity, reorder_level, min_players, max_players, min_age, play_time, is_active, sku, arabic_name, brand_id, subcategory, short_description, gameplay_instructions, difficulty, game_language, market_price, market_discount, source_url, source_note, researched_at, data_origin, approval_status) VALUES (31, 10, 'Te3rafni Wala', 'Guess how well others know your choices in hypothetical situations.', 220.00, 0, 5, 2, 8, 13, 30, 1, 'PLAY-TE3RAFNI-WALA-72512B23', 'تعرفني ولّا', 1, 'Egyptian Games', 'Guess how well others know your choices in hypothetical situations.', 'Predict another player’s answers and earn points for correct guesses.', NULL, NULL, 220.00, NULL, 'https://2oolameme.com/products/te3rafni-wala', 'Egyptian/official listing observed; not Playroom inventory. Market listing observed through web retrieval on 2026-12-20; source crawl may be older. Retailer stock is not Playroom stock; supplier relationship not established. Arabic title is a search transliteration unless marked sourced. Source image not imported (reuse permission not verified). 30+ minutes. Arabic publisher title independently checked.', CURDATE(), 'MARKET_VERIFIED', 'APPROVED');
INSERT INTO product_categories (product_id, category_id) VALUES (31, 4);
INSERT INTO product_categories (product_id, category_id) VALUES (31, 10);
INSERT INTO product_categories (product_id, category_id) VALUES (31, 3);
INSERT INTO product_categories (product_id, category_id) VALUES (31, 15);
INSERT INTO product_suppliers (product_id, supplier_id, is_available) VALUES (31, 6, 0);
INSERT INTO products (product_id, category_id, product_name, description, price, stock_quantity, reorder_level, min_players, max_players, min_age, play_time, is_active, sku, arabic_name, brand_id, subcategory, short_description, gameplay_instructions, difficulty, game_language, market_price, market_discount, source_url, source_note, researched_at, data_origin, approval_status) VALUES (32, 10, 'Ma3ahom Wala 3alehom', 'A conversation game based on choosing between competing opinions.', 200.00, 0, 5, 3, 15, 13, 30, 1, 'PLAY-MA3AHOM-WALA-3ALEHOM-4D4BBB80', 'معاهم ولا عليهم', 1, 'Egyptian Games', 'A conversation game based on choosing between competing opinions.', 'Guess the group majority between the two options on a card.', NULL, NULL, 200.00, NULL, 'https://2oolameme.com/products/ma3ahom-wala-3alehom', 'Egyptian/official listing observed; not Playroom inventory. Market listing observed through web retrieval on 2026-12-20; source crawl may be older. Retailer stock is not Playroom stock; supplier relationship not established. Arabic title is a search transliteration unless marked sourced. Source image not imported (reuse permission not verified). 30+ minutes. Arabic name is an unverified transliteration for search.', CURDATE(), 'MARKET_VERIFIED', 'APPROVED');
INSERT INTO product_categories (product_id, category_id) VALUES (32, 4);
INSERT INTO product_categories (product_id, category_id) VALUES (32, 10);
INSERT INTO product_categories (product_id, category_id) VALUES (32, 3);
INSERT INTO product_suppliers (product_id, supplier_id, is_available) VALUES (32, 6, 0);
INSERT INTO products (product_id, category_id, product_name, description, price, stock_quantity, reorder_level, min_players, max_players, min_age, play_time, is_active, sku, arabic_name, brand_id, subcategory, short_description, gameplay_instructions, difficulty, game_language, market_price, market_discount, source_url, source_note, researched_at, data_origin, approval_status) VALUES (33, 10, 'Wala3a', 'A party game of voting on who fits a question most closely.', 200.00, 0, 5, NULL, NULL, 16, 30, 1, 'PLAY-WALA3A-AE68C925', 'ولعة', 1, 'Egyptian Games', 'A party game of voting on who fits a question most closely.', 'Read a card and vote on the player it best describes; that player receives a dare.', NULL, NULL, 200.00, NULL, 'https://2oolameme.com/products/wala3a', 'Egyptian/official listing observed; not Playroom inventory. Market listing observed through web retrieval on 2026-12-20; source crawl may be older. Retailer stock is not Playroom stock; supplier relationship not established. Arabic title is a search transliteration unless marked sourced. Source image not imported (reuse permission not verified). 30+ minutes; no maximum players stated. Arabic name is an unverified transliteration for search.', CURDATE(), 'MARKET_VERIFIED', 'APPROVED');
INSERT INTO product_categories (product_id, category_id) VALUES (33, 4);
INSERT INTO product_categories (product_id, category_id) VALUES (33, 10);
INSERT INTO product_categories (product_id, category_id) VALUES (33, 3);
INSERT INTO product_suppliers (product_id, supplier_id, is_available) VALUES (33, 6, 0);
INSERT INTO products (product_id, category_id, product_name, description, price, stock_quantity, reorder_level, min_players, max_players, min_age, play_time, is_active, sku, arabic_name, brand_id, subcategory, short_description, gameplay_instructions, difficulty, game_language, market_price, market_discount, source_url, source_note, researched_at, data_origin, approval_status) VALUES (34, 10, 'Yeegi Menno', 'Two-player character-guessing game using personal rather than physical clues.', 140.00, 0, 5, 2, 2, 15, 10, 1, 'PLAY-YEEGI-MENNO-2B86E060', 'ييجي منه', 1, 'Egyptian Games', 'Two-player character-guessing game using personal rather than physical clues.', 'Ask yes/no questions about behaviour to identify the hidden character or couple.', NULL, NULL, 140.00, NULL, 'https://2oolameme.com/products/yeegi-menno', 'Egyptian/official listing observed; not Playroom inventory. Market listing observed through web retrieval on 2026-12-20; source crawl may be older. Retailer stock is not Playroom stock; supplier relationship not established. Arabic title is a search transliteration unless marked sourced. Source image not imported (reuse permission not verified). 10+ minutes. Arabic publisher title verified.', CURDATE(), 'MARKET_VERIFIED', 'APPROVED');
INSERT INTO product_categories (product_id, category_id) VALUES (34, 4);
INSERT INTO product_categories (product_id, category_id) VALUES (34, 10);
INSERT INTO product_categories (product_id, category_id) VALUES (34, 15);
INSERT INTO product_suppliers (product_id, supplier_id, is_available) VALUES (34, 6, 0);
INSERT INTO products (product_id, category_id, product_name, description, price, stock_quantity, reorder_level, min_players, max_players, min_age, play_time, is_active, sku, arabic_name, brand_id, subcategory, short_description, gameplay_instructions, difficulty, game_language, market_price, market_discount, source_url, source_note, researched_at, data_origin, approval_status) VALUES (35, 10, 'Kalam A-deep', 'Discussion cards explore different aspects of personal relationships and experiences.', 220.00, 0, 5, 2, 8, 14, NULL, 1, 'PLAY-KALAM-A-DEEP-D6F1F135', 'كلام a-deep', 1, 'Egyptian Games', 'Discussion cards explore different aspects of personal relationships and experiences.', 'Use the cards to discuss questions, or use the guessing variant.', NULL, 'Arabic and English', 220.00, NULL, 'https://2oolameme.com/products/kalam-a-deep', 'Egyptian/official listing observed; not Playroom inventory. Market listing observed through web retrieval on 2026-12-20; source crawl may be older. Retailer stock is not Playroom stock; supplier relationship not established. Arabic title is a search transliteration unless marked sourced. Source image not imported (reuse permission not verified). Publisher does not set a duration; Arabic title verified.', CURDATE(), 'MARKET_VERIFIED', 'APPROVED');
INSERT INTO product_categories (product_id, category_id) VALUES (35, 4);
INSERT INTO product_categories (product_id, category_id) VALUES (35, 10);
INSERT INTO product_categories (product_id, category_id) VALUES (35, 3);
INSERT INTO product_categories (product_id, category_id) VALUES (35, 15);
INSERT INTO product_suppliers (product_id, supplier_id, is_available) VALUES (35, 6, 0);
INSERT INTO products (product_id, category_id, product_name, description, price, stock_quantity, reorder_level, min_players, max_players, min_age, play_time, is_active, sku, arabic_name, brand_id, subcategory, short_description, gameplay_instructions, difficulty, game_language, market_price, market_discount, source_url, source_note, researched_at, data_origin, approval_status) VALUES (36, 10, 'Mesh Mertahlak', 'A bluffing and deduction game where the judge seeks the truthful player.', 350.00, 0, 5, 4, 8, 14, 30, 1, 'PLAY-MESH-MERTAHLAK-0470BA3C', 'مش مرتاحلك', 1, 'Egyptian Games', 'A bluffing and deduction game where the judge seeks the truthful player.', 'The players answer questions; the judge identifies the bluffers and the truthful participant.', NULL, NULL, 350.00, NULL, 'https://2oolameme.com/products/mesh-mertahlak', 'Egyptian/official listing observed; not Playroom inventory. Market listing observed through web retrieval on 2026-12-20; source crawl may be older. Retailer stock is not Playroom stock; supplier relationship not established. Arabic title is a search transliteration unless marked sourced. Source image not imported (reuse permission not verified). 30+ minutes. Arabic name is an unverified transliteration for search.', CURDATE(), 'MARKET_VERIFIED', 'APPROVED');
INSERT INTO product_categories (product_id, category_id) VALUES (36, 4);
INSERT INTO product_categories (product_id, category_id) VALUES (36, 10);
INSERT INTO product_categories (product_id, category_id) VALUES (36, 3);
INSERT INTO product_suppliers (product_id, supplier_id, is_available) VALUES (36, 6, 0);
INSERT INTO products (product_id, category_id, product_name, description, price, stock_quantity, reorder_level, min_players, max_players, min_age, play_time, is_active, sku, arabic_name, brand_id, subcategory, short_description, gameplay_instructions, difficulty, game_language, market_price, market_discount, source_url, source_note, researched_at, data_origin, approval_status) VALUES (37, 10, 'Kelmet El Ser Mostathmer', 'Stock-market-themed strategy game with objectives and cards.', 180.00, 0, 5, 2, 5, 15, 40, 1, 'PLAY-KELMET-EL-SER-MOSTATHMER-1D828219', 'كلمة السر مستثمر', 1, 'Egyptian Games', 'Stock-market-themed strategy game with objectives and cards.', 'Trade stocks and use action cards to finish three goals before the others.', NULL, NULL, 180.00, NULL, 'https://2oolameme.com/products/kelmet-el-ser-mostathmer', 'Egyptian/official listing observed; not Playroom inventory. Market listing observed through web retrieval on 2026-12-20; source crawl may be older. Retailer stock is not Playroom stock; supplier relationship not established. Arabic title is a search transliteration unless marked sourced. Source image not imported (reuse permission not verified). 40+ minutes. Publisher credits EFG Hermes ONE collaboration. Arabic name is an unverified transliteration for search.', CURDATE(), 'MARKET_VERIFIED', 'APPROVED');
INSERT INTO product_categories (product_id, category_id) VALUES (37, 9);
INSERT INTO product_categories (product_id, category_id) VALUES (37, 7);
INSERT INTO product_categories (product_id, category_id) VALUES (37, 10);
INSERT INTO product_categories (product_id, category_id) VALUES (37, 1);
INSERT INTO product_categories (product_id, category_id) VALUES (37, 15);
INSERT INTO product_suppliers (product_id, supplier_id, is_available) VALUES (37, 6, 0);
INSERT INTO products (product_id, category_id, product_name, description, price, stock_quantity, reorder_level, min_players, max_players, min_age, play_time, is_active, sku, arabic_name, brand_id, subcategory, short_description, gameplay_instructions, difficulty, game_language, market_price, market_discount, source_url, source_note, researched_at, data_origin, approval_status) VALUES (38, 10, 'Playlist', 'Music trivia and sequencing game.', 130.00, 0, 5, NULL, NULL, 9, 20, 1, 'PLAY-PLAYLIST-76CD21DB', 'بلاي ليست', 1, 'Egyptian Games', 'Music trivia and sequencing game.', 'Identify a song’s performer and place it in the correct place in your song list.', NULL, NULL, 130.00, NULL, 'https://2oolameme.com/products/playlist', 'Egyptian/official listing observed; not Playroom inventory. Market listing observed through web retrieval on 2026-12-20; source crawl may be older. Retailer stock is not Playroom stock; supplier relationship not established. Arabic title is a search transliteration unless marked sourced. Source image not imported (reuse permission not verified). 20+ minutes; no maximum players stated. Arabic name is an unverified transliteration for search.', CURDATE(), 'MARKET_VERIFIED', 'APPROVED');
INSERT INTO product_categories (product_id, category_id) VALUES (38, 4);
INSERT INTO product_categories (product_id, category_id) VALUES (38, 10);
INSERT INTO product_categories (product_id, category_id) VALUES (38, 3);
INSERT INTO product_suppliers (product_id, supplier_id, is_available) VALUES (38, 6, 0);
INSERT INTO products (product_id, category_id, product_name, description, price, stock_quantity, reorder_level, min_players, max_players, min_age, play_time, is_active, sku, arabic_name, brand_id, subcategory, short_description, gameplay_instructions, difficulty, game_language, market_price, market_discount, source_url, source_note, researched_at, data_origin, approval_status) VALUES (39, 10, 'The Playbook', 'A notebook containing pencil-based activities for study breaks.', 180.00, 0, 5, NULL, NULL, NULL, NULL, 1, 'PLAY-THE-PLAYBOOK-AB6763D0', 'ذا بلاي بوك', 1, 'Egyptian Games', 'A notebook containing pencil-based activities for study breaks.', 'Use a pencil to play the activities individually or with friends.', NULL, NULL, 180.00, NULL, 'https://2oolameme.com/products/notebook', 'Egyptian/official listing observed; not Playroom inventory. Market listing observed through web retrieval on 2026-12-20; source crawl may be older. Retailer stock is not Playroom stock; supplier relationship not established. Arabic title is a search transliteration unless marked sourced. Source image not imported (reuse permission not verified). Publisher sells notebook color variants; not a conventional board or card game. Arabic name is an unverified transliteration for search.', CURDATE(), 'MARKET_VERIFIED', 'APPROVED');
INSERT INTO product_categories (product_id, category_id) VALUES (39, 4);
INSERT INTO product_categories (product_id, category_id) VALUES (39, 10);
INSERT INTO product_categories (product_id, category_id) VALUES (39, 2);
INSERT INTO product_suppliers (product_id, supplier_id, is_available) VALUES (39, 6, 0);
INSERT INTO products (product_id, category_id, product_name, description, price, stock_quantity, reorder_level, min_players, max_players, min_age, play_time, is_active, sku, arabic_name, brand_id, subcategory, short_description, gameplay_instructions, difficulty, game_language, market_price, market_discount, source_url, source_note, researched_at, data_origin, approval_status) VALUES (40, 10, 'Eb3t Location', 'Party and guessing card game.', 45.00, 0, 5, NULL, NULL, NULL, NULL, 1, 'PLAY-EB3T-LOCATION-D2E726B4', 'ابعت لوكيشن', NULL, 'Egyptian Games', 'Party and guessing card game.', NULL, NULL, NULL, 45.00, NULL, 'https://diwanegypt.com/product/eb3t-location-card-game/', 'Egyptian/official listing observed; not Playroom inventory. Market listing observed through web retrieval on 2026-12-20; source crawl may be older. Retailer stock is not Playroom stock; supplier relationship not established. Arabic title is a search transliteration unless marked sourced. Source image not imported (reuse permission not verified). Diwan title, price and category verified; body description mismatches some game listings, so other details omitted. source_sku: 6224002198600 source_availability: In stock on source source_availability: In stock on source Arabic name is an unverified transliteration for search.', CURDATE(), 'MARKET_VERIFIED', 'APPROVED');
INSERT INTO product_categories (product_id, category_id) VALUES (40, 4);
INSERT INTO product_categories (product_id, category_id) VALUES (40, 10);
INSERT INTO product_categories (product_id, category_id) VALUES (40, 3);
INSERT INTO product_suppliers (product_id, supplier_id, is_available) VALUES (40, 6, 0);
INSERT INTO products (product_id, category_id, product_name, description, price, stock_quantity, reorder_level, min_players, max_players, min_age, play_time, is_active, sku, arabic_name, brand_id, subcategory, short_description, gameplay_instructions, difficulty, game_language, market_price, market_discount, source_url, source_note, researched_at, data_origin, approval_status) VALUES (41, 10, 'El De7k El Mamnoo3', 'Party card game.', 45.00, 0, 5, NULL, NULL, NULL, NULL, 1, 'PLAY-EL-DE7K-EL-MAMNOO3-CA0996F5', 'الضحك الممنوع', NULL, 'Egyptian Games', 'Party card game.', NULL, NULL, NULL, 45.00, NULL, 'https://diwanegypt.com/product/elde7k-l-mamnoo3-card-game/', 'Egyptian/official listing observed; not Playroom inventory. Market listing observed through web retrieval on 2026-12-20; source crawl may be older. Retailer stock is not Playroom stock; supplier relationship not established. Arabic title is a search transliteration unless marked sourced. Source image not imported (reuse permission not verified). Diwan title, price and category verified; body description mismatches some game listings, so other details omitted. source_sku: 6224002198648 source_availability: In stock on source source_availability: In stock on source Arabic name is an unverified transliteration for search.', CURDATE(), 'MARKET_VERIFIED', 'APPROVED');
INSERT INTO product_categories (product_id, category_id) VALUES (41, 4);
INSERT INTO product_categories (product_id, category_id) VALUES (41, 10);
INSERT INTO product_categories (product_id, category_id) VALUES (41, 3);
INSERT INTO product_suppliers (product_id, supplier_id, is_available) VALUES (41, 6, 0);
INSERT INTO products (product_id, category_id, product_name, description, price, stock_quantity, reorder_level, min_players, max_players, min_age, play_time, is_active, sku, arabic_name, brand_id, subcategory, short_description, gameplay_instructions, difficulty, game_language, market_price, market_discount, source_url, source_note, researched_at, data_origin, approval_status) VALUES (42, 10, 'El Cinema2i', 'Cinema trivia card game.', 45.00, 0, 5, NULL, NULL, NULL, NULL, 1, 'PLAY-EL-CINEMA2I-801BDC33', 'السينمائي', NULL, 'Egyptian Games', 'Cinema trivia card game.', NULL, NULL, NULL, 45.00, NULL, 'https://diwanegypt.com/product/el-cinema2i-card-game/', 'Egyptian/official listing observed; not Playroom inventory. Market listing observed through web retrieval on 2026-12-20; source crawl may be older. Retailer stock is not Playroom stock; supplier relationship not established. Arabic title is a search transliteration unless marked sourced. Source image not imported (reuse permission not verified). Diwan title, price and category verified; body description mismatches some game listings, so other details omitted. source_sku: 6224002198631 source_availability: In stock on source source_availability: In stock on source Arabic name is an unverified transliteration for search.', CURDATE(), 'MARKET_VERIFIED', 'APPROVED');
INSERT INTO product_categories (product_id, category_id) VALUES (42, 4);
INSERT INTO product_categories (product_id, category_id) VALUES (42, 10);
INSERT INTO product_categories (product_id, category_id) VALUES (42, 3);
INSERT INTO product_suppliers (product_id, supplier_id, is_available) VALUES (42, 6, 0);
INSERT INTO products (product_id, category_id, product_name, description, price, stock_quantity, reorder_level, min_players, max_players, min_age, play_time, is_active, sku, arabic_name, brand_id, subcategory, short_description, gameplay_instructions, difficulty, game_language, market_price, market_discount, source_url, source_note, researched_at, data_origin, approval_status) VALUES (43, 10, 'Kelma Graphic', 'Drawing party card game.', 45.00, 0, 5, NULL, NULL, NULL, NULL, 1, 'PLAY-KELMA-GRAPHIC-F480F9B7', 'كلمة جرافيك', NULL, 'Egyptian Games', 'Drawing party card game.', NULL, NULL, NULL, 45.00, NULL, 'https://diwanegypt.com/product/kelma-graphic-card-game/', 'Egyptian/official listing observed; not Playroom inventory. Market listing observed through web retrieval on 2026-12-20; source crawl may be older. Retailer stock is not Playroom stock; supplier relationship not established. Arabic title is a search transliteration unless marked sourced. Source image not imported (reuse permission not verified). Diwan title, price and category verified; body description mismatches some game listings, so other details omitted. source_sku: 6224002198617 source_availability: In stock on source source_availability: In stock on source Arabic name is an unverified transliteration for search.', CURDATE(), 'MARKET_VERIFIED', 'APPROVED');
INSERT INTO product_categories (product_id, category_id) VALUES (43, 4);
INSERT INTO product_categories (product_id, category_id) VALUES (43, 10);
INSERT INTO product_categories (product_id, category_id) VALUES (43, 3);
INSERT INTO product_suppliers (product_id, supplier_id, is_available) VALUES (43, 6, 0);
INSERT INTO products (product_id, category_id, product_name, description, price, stock_quantity, reorder_level, min_players, max_players, min_age, play_time, is_active, sku, arabic_name, brand_id, subcategory, short_description, gameplay_instructions, difficulty, game_language, market_price, market_discount, source_url, source_note, researched_at, data_origin, approval_status) VALUES (44, 10, 'Fy El Markaz El Tany', 'Family party card game.', 45.00, 0, 5, NULL, NULL, NULL, NULL, 1, 'PLAY-FY-EL-MARKAZ-EL-TANY-7C3C8C59', 'في المركز التاني', NULL, 'Egyptian Games', 'Family party card game.', NULL, NULL, NULL, 45.00, NULL, 'https://diwanegypt.com/product/fy-el-markez-el-tani-card-game/', 'Egyptian/official listing observed; not Playroom inventory. Market listing observed through web retrieval on 2026-12-20; source crawl may be older. Retailer stock is not Playroom stock; supplier relationship not established. Arabic title is a search transliteration unless marked sourced. Source image not imported (reuse permission not verified). Diwan title, price and category verified; body description mismatches some game listings, so other details omitted. source_sku: 6224002198563 source_availability: In stock on source source_availability: In stock on source Arabic name is an unverified transliteration for search.', CURDATE(), 'MARKET_VERIFIED', 'APPROVED');
INSERT INTO product_categories (product_id, category_id) VALUES (44, 4);
INSERT INTO product_categories (product_id, category_id) VALUES (44, 10);
INSERT INTO product_categories (product_id, category_id) VALUES (44, 2);
INSERT INTO product_categories (product_id, category_id) VALUES (44, 3);
INSERT INTO product_suppliers (product_id, supplier_id, is_available) VALUES (44, 6, 0);
INSERT INTO products (product_id, category_id, product_name, description, price, stock_quantity, reorder_level, min_players, max_players, min_age, play_time, is_active, sku, arabic_name, brand_id, subcategory, short_description, gameplay_instructions, difficulty, game_language, market_price, market_discount, source_url, source_note, researched_at, data_origin, approval_status) VALUES (45, 10, 'Kelma 5atar', 'Word challenge card game.', 45.00, 0, 5, NULL, NULL, NULL, NULL, 1, 'PLAY-KELMA-5ATAR-7604A868', 'كلمة خطر', NULL, 'Egyptian Games', 'Word challenge card game.', NULL, NULL, NULL, 45.00, NULL, 'https://diwanegypt.com/product/kelma-5atar-card-game/', 'Egyptian/official listing observed; not Playroom inventory. Market listing observed through web retrieval on 2026-12-20; source crawl may be older. Retailer stock is not Playroom stock; supplier relationship not established. Arabic title is a search transliteration unless marked sourced. Source image not imported (reuse permission not verified). Diwan title, price and category verified; body description mismatches some game listings, so other details omitted. source_sku: 6224002198655 source_availability: In stock on source source_availability: In stock on source Arabic name is an unverified transliteration for search.', CURDATE(), 'MARKET_VERIFIED', 'APPROVED');
INSERT INTO product_categories (product_id, category_id) VALUES (45, 4);
INSERT INTO product_categories (product_id, category_id) VALUES (45, 10);
INSERT INTO product_categories (product_id, category_id) VALUES (45, 3);
INSERT INTO product_suppliers (product_id, supplier_id, is_available) VALUES (45, 6, 0);
INSERT INTO products (product_id, category_id, product_name, description, price, stock_quantity, reorder_level, min_players, max_players, min_age, play_time, is_active, sku, arabic_name, brand_id, subcategory, short_description, gameplay_instructions, difficulty, game_language, market_price, market_discount, source_url, source_note, researched_at, data_origin, approval_status) VALUES (46, 10, '3andleb El 23da', 'Party card game.', 45.00, 0, 5, NULL, NULL, NULL, NULL, 1, 'PLAY-3ANDLEB-EL-23DA-5A7D62CA', 'عندليب القعدة', NULL, 'Egyptian Games', 'Party card game.', NULL, NULL, NULL, 45.00, NULL, 'https://diwanegypt.com/product/3andleb-el-23da-card-game/', 'Egyptian/official listing observed; not Playroom inventory. Market listing observed through web retrieval on 2026-12-20; source crawl may be older. Retailer stock is not Playroom stock; supplier relationship not established. Arabic title is a search transliteration unless marked sourced. Source image not imported (reuse permission not verified). Diwan title, price and category verified; body description mismatches some game listings, so other details omitted. source_availability: In stock on source source_availability: In stock on source Arabic name is an unverified transliteration for search.', CURDATE(), 'MARKET_VERIFIED', 'APPROVED');
INSERT INTO product_categories (product_id, category_id) VALUES (46, 4);
INSERT INTO product_categories (product_id, category_id) VALUES (46, 10);
INSERT INTO product_categories (product_id, category_id) VALUES (46, 3);
INSERT INTO product_suppliers (product_id, supplier_id, is_available) VALUES (46, 6, 0);
INSERT INTO products (product_id, category_id, product_name, description, price, stock_quantity, reorder_level, min_players, max_players, min_age, play_time, is_active, sku, arabic_name, brand_id, subcategory, short_description, gameplay_instructions, difficulty, game_language, market_price, market_discount, source_url, source_note, researched_at, data_origin, approval_status) VALUES (47, 10, 'Mn El Alef Lel Ya2', 'Compact word party game.', 45.00, 0, 5, NULL, NULL, NULL, NULL, 1, 'PLAY-MN-EL-ALEF-LEL-YA2-1A082D77', 'من الألف للياء', NULL, 'Egyptian Games', 'Compact word party game.', NULL, NULL, NULL, 45.00, NULL, 'https://diwanegypt.com/product/mn-el-alef-lel-ya2-card-game/', 'Egyptian/official listing observed; not Playroom inventory. Market listing observed through web retrieval on 2026-12-20; source crawl may be older. Retailer stock is not Playroom stock; supplier relationship not established. Arabic title is a search transliteration unless marked sourced. Source image not imported (reuse permission not verified). Diwan title, price and category verified; body description mismatches some game listings, so other details omitted. source_sku: 6224002198594 source_availability: In stock on source source_availability: In stock on source Arabic name is an unverified transliteration for search.', CURDATE(), 'MARKET_VERIFIED', 'APPROVED');
INSERT INTO product_categories (product_id, category_id) VALUES (47, 4);
INSERT INTO product_categories (product_id, category_id) VALUES (47, 10);
INSERT INTO product_categories (product_id, category_id) VALUES (47, 3);
INSERT INTO product_suppliers (product_id, supplier_id, is_available) VALUES (47, 6, 0);
INSERT INTO products (product_id, category_id, product_name, description, price, stock_quantity, reorder_level, min_players, max_players, min_age, play_time, is_active, sku, arabic_name, brand_id, subcategory, short_description, gameplay_instructions, difficulty, game_language, market_price, market_discount, source_url, source_note, researched_at, data_origin, approval_status) VALUES (48, 10, 'Kamelha Enta', 'Word party card game.', 45.00, 0, 5, NULL, NULL, NULL, NULL, 1, 'PLAY-KAMELHA-ENTA-FDBAE0CB', 'كملها انت', NULL, 'Egyptian Games', 'Word party card game.', NULL, NULL, NULL, 45.00, NULL, 'https://diwanegypt.com/product/kamelha-enta-card-game/', 'Egyptian/official listing observed; not Playroom inventory. Market listing observed through web retrieval on 2026-12-20; source crawl may be older. Retailer stock is not Playroom stock; supplier relationship not established. Arabic title is a search transliteration unless marked sourced. Source image not imported (reuse permission not verified). Diwan title, price and category verified; body description mismatches some game listings, so other details omitted. source_availability: In stock on source source_availability: In stock on source Arabic name is an unverified transliteration for search.', CURDATE(), 'MARKET_VERIFIED', 'APPROVED');
INSERT INTO product_categories (product_id, category_id) VALUES (48, 4);
INSERT INTO product_categories (product_id, category_id) VALUES (48, 10);
INSERT INTO product_categories (product_id, category_id) VALUES (48, 3);
INSERT INTO product_suppliers (product_id, supplier_id, is_available) VALUES (48, 6, 0);
INSERT INTO products (product_id, category_id, product_name, description, price, stock_quantity, reorder_level, min_players, max_players, min_age, play_time, is_active, sku, arabic_name, brand_id, subcategory, short_description, gameplay_instructions, difficulty, game_language, market_price, market_discount, source_url, source_note, researched_at, data_origin, approval_status) VALUES (49, 10, 'Selselet Nogoom', 'Celebrity trivia card game.', 45.00, 0, 5, NULL, NULL, NULL, NULL, 1, 'PLAY-SELSELET-NOGOOM-125250D1', 'سلسلة نجوم', NULL, 'Egyptian Games', 'Celebrity trivia card game.', NULL, NULL, NULL, 45.00, NULL, 'https://diwanegypt.com/product/selselet-nogoom-card-game/', 'Egyptian/official listing observed; not Playroom inventory. Market listing observed through web retrieval on 2026-12-20; source crawl may be older. Retailer stock is not Playroom stock; supplier relationship not established. Arabic title is a search transliteration unless marked sourced. Source image not imported (reuse permission not verified). Diwan title, price and category verified; body description mismatches some game listings, so other details omitted. source_availability: In stock on source source_availability: In stock on source Arabic name is an unverified transliteration for search.', CURDATE(), 'MARKET_VERIFIED', 'APPROVED');
INSERT INTO product_categories (product_id, category_id) VALUES (49, 4);
INSERT INTO product_categories (product_id, category_id) VALUES (49, 10);
INSERT INTO product_categories (product_id, category_id) VALUES (49, 3);
INSERT INTO product_suppliers (product_id, supplier_id, is_available) VALUES (49, 6, 0);
INSERT INTO brands (brand_id, brand_name) VALUES (18, 'Trine Labs');
INSERT INTO products (product_id, category_id, product_name, description, price, stock_quantity, reorder_level, min_players, max_players, min_age, play_time, is_active, sku, arabic_name, brand_id, subcategory, short_description, gameplay_instructions, difficulty, game_language, market_price, market_discount, source_url, source_note, researched_at, data_origin, approval_status) VALUES (50, 10, 'System', 'Observation card game with three challenge levels.', 40.00, 0, 5, NULL, NULL, 9, 20, 1, 'PLAY-SYSTEM-BBC5E661', 'سيستم', 18, 'Egyptian Games', 'Observation card game with three challenge levels.', 'Use questions to identify a repeated action or pattern.', NULL, NULL, 40.00, NULL, 'https://diwanegypt.com/product/system-card-game/', 'Egyptian/official listing observed; not Playroom inventory. Market listing observed through web retrieval on 2026-12-20; source crawl may be older. Retailer stock is not Playroom stock; supplier relationship not established. Arabic title is a search transliteration unless marked sourced. Source image not imported (reuse permission not verified). Retail listing older displayed EGP 40; newer category listing EGP 45, confirm at purchase. Three levels noted; not assigned single difficulty. source_sku: 6224002198211 source_availability: In stock on source source_availability: In stock on source Arabic name is an unverified transliteration for search.', CURDATE(), 'MARKET_VERIFIED', 'APPROVED');
INSERT INTO product_categories (product_id, category_id) VALUES (50, 4);
INSERT INTO product_categories (product_id, category_id) VALUES (50, 10);
INSERT INTO product_categories (product_id, category_id) VALUES (50, 3);
INSERT INTO product_suppliers (product_id, supplier_id, is_available) VALUES (50, 6, 0);
INSERT INTO brands (brand_id, brand_name) VALUES (19, 'Nilco');
INSERT INTO products (product_id, category_id, product_name, description, price, stock_quantity, reorder_level, min_players, max_players, min_age, play_time, is_active, sku, arabic_name, brand_id, subcategory, short_description, gameplay_instructions, difficulty, game_language, market_price, market_discount, source_url, source_note, researched_at, data_origin, approval_status) VALUES (51, 10, 'Bedoon Kalam', 'Magnetic edition of a silent acting game.', 275.00, 0, 5, 2, 12, NULL, 30, 1, 'PLAY-BEDOON-KALAM-A3F2D0E9', 'بدون كلام', 19, 'Egyptian Games', 'Magnetic edition of a silent acting game.', 'Spin the wheel and mime the film, play, series or song for opponents to identify.', NULL, NULL, 275.00, NULL, 'https://nilco-int.com/en/products/241-bedoon-kalaam-magnetic', 'Egyptian/official listing observed; not Playroom inventory. Market listing observed through web retrieval on 2026-12-20; source crawl may be older. Retailer stock is not Playroom stock; supplier relationship not established. Arabic title is a search transliteration unless marked sourced. Source image not imported (reuse permission not verified). Source confirms magnetic edition; minimum age absent. source_sku: 6223007321068 source_availability: In stock on source source_availability: In stock on source Arabic name is an unverified transliteration for search.', CURDATE(), 'MARKET_VERIFIED', 'APPROVED');
INSERT INTO product_categories (product_id, category_id) VALUES (51, 4);
INSERT INTO product_categories (product_id, category_id) VALUES (51, 10);
INSERT INTO product_categories (product_id, category_id) VALUES (51, 2);
INSERT INTO product_categories (product_id, category_id) VALUES (51, 3);
INSERT INTO product_categories (product_id, category_id) VALUES (51, 15);
INSERT INTO product_suppliers (product_id, supplier_id, is_available) VALUES (51, 6, 0);
INSERT INTO products (product_id, category_id, product_name, description, price, stock_quantity, reorder_level, min_players, max_players, min_age, play_time, is_active, sku, arabic_name, brand_id, subcategory, short_description, gameplay_instructions, difficulty, game_language, market_price, market_discount, source_url, source_note, researched_at, data_origin, approval_status) VALUES (52, 10, 'Mafia', 'A group social-deduction game.', 295.00, 0, 5, 6, 20, 8, 20, 1, 'PLAY-MAFIA-8D0133E8', 'مافيا', 19, 'Egyptian Games', 'A group social-deduction game.', 'Work out which participants belong to the hidden mafia team.', NULL, NULL, 295.00, NULL, 'https://nilco-int.com/en/products/94-mafia', 'Egyptian/official listing observed; not Playroom inventory. Market listing observed through web retrieval on 2026-12-20; source crawl may be older. Retailer stock is not Playroom stock; supplier relationship not established. Arabic title is a search transliteration unless marked sourced. Source image not imported (reuse permission not verified). source_sku: 6223007320856 source_availability: In stock on source source_availability: In stock on source Arabic name is an unverified transliteration for search.', CURDATE(), 'MARKET_VERIFIED', 'APPROVED');
INSERT INTO product_categories (product_id, category_id) VALUES (52, 9);
INSERT INTO product_categories (product_id, category_id) VALUES (52, 10);
INSERT INTO product_categories (product_id, category_id) VALUES (52, 3);
INSERT INTO product_categories (product_id, category_id) VALUES (52, 1);
INSERT INTO product_suppliers (product_id, supplier_id, is_available) VALUES (52, 6, 0);
INSERT INTO brands (brand_id, brand_name) VALUES (21, 'Jokeyjoy');
INSERT INTO products (product_id, category_id, product_name, description, price, stock_quantity, reorder_level, min_players, max_players, min_age, play_time, is_active, sku, arabic_name, brand_id, subcategory, short_description, gameplay_instructions, difficulty, game_language, market_price, market_discount, source_url, source_note, researched_at, data_origin, approval_status) VALUES (53, 10, 'Shake Me', 'A wooden-box collection of six games with 200 cards.', 365.00, 0, 5, NULL, NULL, 12, NULL, 1, 'PLAY-SHAKE-ME-BD8DD14A', 'هزني', 21, 'Egyptian Games', 'A wooden-box collection of six games with 200 cards.', 'Play through the individual rounds and challenges.', NULL, NULL, 365.00, NULL, 'https://diwanegypt.com/product/shake-me-card-game/', 'Egyptian/official listing observed; not Playroom inventory. Market listing observed through web retrieval on 2026-12-20; source crawl may be older. Retailer stock is not Playroom stock; supplier relationship not established. Arabic title is a search transliteration unless marked sourced. Source image not imported (reuse permission not verified). source_sku: 6225000642072 source_availability: In stock on source source_availability: In stock on source', CURDATE(), 'MARKET_VERIFIED', 'APPROVED');
INSERT INTO product_categories (product_id, category_id) VALUES (53, 4);
INSERT INTO product_categories (product_id, category_id) VALUES (53, 10);
INSERT INTO product_categories (product_id, category_id) VALUES (53, 2);
INSERT INTO product_categories (product_id, category_id) VALUES (53, 3);
INSERT INTO product_suppliers (product_id, supplier_id, is_available) VALUES (53, 6, 0);
INSERT INTO products (product_id, category_id, product_name, description, price, stock_quantity, reorder_level, min_players, max_players, min_age, play_time, is_active, sku, arabic_name, brand_id, subcategory, short_description, gameplay_instructions, difficulty, game_language, market_price, market_discount, source_url, source_note, researched_at, data_origin, approval_status) VALUES (54, 10, 'Mn Ka2el', 'Trivia game using popular online references, films and music.', 40.00, 0, 5, NULL, NULL, 9, 20, 1, 'PLAY-MN-KA2EL-00287EAE', 'مين القائل', 18, 'Egyptian Games', 'Trivia game using popular online references, films and music.', 'Test the group’s ability to recognise references.', NULL, NULL, 40.00, NULL, 'https://diwanegypt.com/product/mn-ka2el-card-game/', 'Egyptian/official listing observed; not Playroom inventory. Market listing observed through web retrieval on 2026-12-20; source crawl may be older. Retailer stock is not Playroom stock; supplier relationship not established. Arabic title is a search transliteration unless marked sourced. Source image not imported (reuse permission not verified). Retail listing older shows EGP 40; newer category shows EGP 45; confirm price. source_sku: 6224002198204 source_availability: In stock on source source_availability: In stock on source Arabic name is an unverified transliteration for search.', CURDATE(), 'MARKET_VERIFIED', 'APPROVED');
INSERT INTO product_categories (product_id, category_id) VALUES (54, 4);
INSERT INTO product_categories (product_id, category_id) VALUES (54, 10);
INSERT INTO product_categories (product_id, category_id) VALUES (54, 3);
INSERT INTO product_suppliers (product_id, supplier_id, is_available) VALUES (54, 6, 0);
INSERT INTO brands (brand_id, brand_name) VALUES (23, 'Mattel');
INSERT INTO products (product_id, category_id, product_name, description, price, stock_quantity, reorder_level, min_players, max_players, min_age, play_time, is_active, sku, arabic_name, brand_id, subcategory, short_description, gameplay_instructions, difficulty, game_language, market_price, market_discount, source_url, source_note, researched_at, data_origin, approval_status) VALUES (55, 4, 'UNO Flex', 'UNO variant for family game nights.', 495.00, 0, 5, NULL, NULL, NULL, NULL, 1, 'PLAY-UNO-FLEX-55E1B89D', NULL, 23, 'Card Games', 'UNO variant for family game nights.', NULL, NULL, NULL, 495.00, NULL, 'https://www.bingo.eg/product/mattel-uno-flex-card-game-fun-games-for-family-and-game-nights/', 'Egyptian/official listing observed; not Playroom inventory. Observed listing only; actual platform inventory and supplier relationship unverified.', CURDATE(), 'MARKET_VERIFIED', 'APPROVED');
INSERT INTO product_categories (product_id, category_id) VALUES (55, 4);
INSERT INTO product_suppliers (product_id, supplier_id, is_available) VALUES (55, 6, 0);
INSERT INTO products (product_id, category_id, product_name, description, price, stock_quantity, reorder_level, min_players, max_players, min_age, play_time, is_active, sku, arabic_name, brand_id, subcategory, short_description, gameplay_instructions, difficulty, game_language, market_price, market_discount, source_url, source_note, researched_at, data_origin, approval_status) VALUES (56, 4, 'UNO All Wild', 'Every card is wild; matching numbers or colours is unnecessary.', 495.00, 0, 5, NULL, NULL, NULL, NULL, 1, 'PLAY-UNO-ALL-WILD-8B316FCF', NULL, 23, 'Card Games', 'Every card is wild; matching numbers or colours is unnecessary.', NULL, NULL, NULL, 495.00, NULL, 'https://www.bingo.eg/product/mattel-uno-all-wild-card-game-for-family-night-no-matching-colors-or-numbers-because-all-cards-are-wild/', 'Egyptian/official listing observed; not Playroom inventory. Observed listing only; actual platform inventory and supplier relationship unverified.', CURDATE(), 'MARKET_VERIFIED', 'APPROVED');
INSERT INTO product_categories (product_id, category_id) VALUES (56, 4);
INSERT INTO product_suppliers (product_id, supplier_id, is_available) VALUES (56, 6, 0);
INSERT INTO products (product_id, category_id, product_name, description, price, stock_quantity, reorder_level, min_players, max_players, min_age, play_time, is_active, sku, arabic_name, brand_id, subcategory, short_description, gameplay_instructions, difficulty, game_language, market_price, market_discount, source_url, source_note, researched_at, data_origin, approval_status) VALUES (57, 4, 'UNO Show ''Em No Mercy', 'UNO No Mercy edition.', 750.00, 0, 5, NULL, NULL, NULL, NULL, 1, 'PLAY-UNO-SHOW-EM-NO-MERCY-A72ABECC', NULL, 23, 'Card Games', 'UNO No Mercy edition.', NULL, NULL, NULL, 750.00, NULL, 'https://www.bingo.eg/product/mattel-uno-show-em-no-mercy/', 'Egyptian/official listing observed; not Playroom inventory. Bingo category lists 750 EGP; another indexed snapshot had a promotional 375 EGP. Use category-listed reference, not a platform sale.', CURDATE(), 'MARKET_VERIFIED', 'APPROVED');
INSERT INTO product_categories (product_id, category_id) VALUES (57, 4);
INSERT INTO product_suppliers (product_id, supplier_id, is_available) VALUES (57, 6, 0);
INSERT INTO products (product_id, category_id, product_name, description, price, stock_quantity, reorder_level, min_players, max_players, min_age, play_time, is_active, sku, arabic_name, brand_id, subcategory, short_description, gameplay_instructions, difficulty, game_language, market_price, market_discount, source_url, source_note, researched_at, data_origin, approval_status) VALUES (58, 4, 'UNO Deluxe', 'UNO in a protective tin with deck, instructions and scoring supplies.', 950.00, 0, 5, 2, 10, 7, NULL, 1, 'PLAY-UNO-DELUXE-E9180080', NULL, 23, 'Card Games', 'UNO in a protective tin with deck, instructions and scoring supplies.', 'Empty your hand by matching cards; score points across rounds.', NULL, NULL, 950.00, NULL, 'https://www.bingo.eg/product/mattel-uno-deluxe/', 'Egyptian/official listing observed; not Playroom inventory. Bingo description says ages 7+, although its site category Age field says 3+; use description.', CURDATE(), 'MARKET_VERIFIED', 'APPROVED');
INSERT INTO product_categories (product_id, category_id) VALUES (58, 4);
INSERT INTO product_categories (product_id, category_id) VALUES (58, 15);
INSERT INTO product_suppliers (product_id, supplier_id, is_available) VALUES (58, 6, 0);
INSERT INTO products (product_id, category_id, product_name, description, price, stock_quantity, reorder_level, min_players, max_players, min_age, play_time, is_active, sku, arabic_name, brand_id, subcategory, short_description, gameplay_instructions, difficulty, game_language, market_price, market_discount, source_url, source_note, researched_at, data_origin, approval_status) VALUES (59, 4, 'UNO Junior', 'Animal matching edition for children.', 450.00, 0, 5, 2, 4, NULL, NULL, 1, 'PLAY-UNO-JUNIOR-86579048', NULL, 23, 'Card Games', 'Animal matching edition for children.', NULL, NULL, NULL, 450.00, NULL, 'https://www.bingo.eg/product/mattel-uno-junior-card-game-for-kids-with-simple-rules-animal-matching-for-2-4-players/', 'Egyptian/official listing observed; not Playroom inventory. Observed listing only; actual platform inventory and supplier relationship unverified.', CURDATE(), 'MARKET_VERIFIED', 'APPROVED');
INSERT INTO product_categories (product_id, category_id) VALUES (59, 4);
INSERT INTO product_categories (product_id, category_id) VALUES (59, 15);
INSERT INTO product_suppliers (product_id, supplier_id, is_available) VALUES (59, 6, 0);
INSERT INTO products (product_id, category_id, product_name, description, price, stock_quantity, reorder_level, min_players, max_players, min_age, play_time, is_active, sku, arabic_name, brand_id, subcategory, short_description, gameplay_instructions, difficulty, game_language, market_price, market_discount, source_url, source_note, researched_at, data_origin, approval_status) VALUES (60, 4, 'UNO Zero', 'UNO variant focused on low scores.', 750.00, 0, 5, NULL, NULL, NULL, NULL, 1, 'PLAY-UNO-ZERO-6931601E', NULL, 23, 'Card Games', 'UNO variant focused on low scores.', NULL, NULL, NULL, 750.00, NULL, 'https://www.bingo.eg/product/mattel-uno-zero-score-low-to-win-big/', 'Egyptian/official listing observed; not Playroom inventory. Bingo category listed 750 EGP; product snapshot previously listed sale price 375 EGP. No platform sale assumed.', CURDATE(), 'MARKET_VERIFIED', 'APPROVED');
INSERT INTO product_categories (product_id, category_id) VALUES (60, 4);
INSERT INTO product_suppliers (product_id, supplier_id, is_available) VALUES (60, 6, 0);
INSERT INTO products (product_id, category_id, product_name, description, price, stock_quantity, reorder_level, min_players, max_players, min_age, play_time, is_active, sku, arabic_name, brand_id, subcategory, short_description, gameplay_instructions, difficulty, game_language, market_price, market_discount, source_url, source_note, researched_at, data_origin, approval_status) VALUES (61, 4, 'Liar''s UNO', 'UNO version introducing bluffing and trick play.', 495.00, 0, 5, NULL, NULL, NULL, NULL, 1, 'PLAY-LIAR-S-UNO-FEBF6485', NULL, 23, 'Card Games', 'UNO version introducing bluffing and trick play.', NULL, NULL, NULL, 495.00, NULL, 'https://www.bingo.eg/product/mattel-liars-uno-card-game-for-adults-kids-families-parties-game-nights-trick-play-bluffing/', 'Egyptian/official listing observed; not Playroom inventory. Observed listing only; actual platform inventory and supplier relationship unverified.', CURDATE(), 'MARKET_VERIFIED', 'APPROVED');
INSERT INTO product_categories (product_id, category_id) VALUES (61, 4);
INSERT INTO product_suppliers (product_id, supplier_id, is_available) VALUES (61, 6, 0);
INSERT INTO products (product_id, category_id, product_name, description, price, stock_quantity, reorder_level, min_players, max_players, min_age, play_time, is_active, sku, arabic_name, brand_id, subcategory, short_description, gameplay_instructions, difficulty, game_language, market_price, market_discount, source_url, source_note, researched_at, data_origin, approval_status) VALUES (62, 4, 'Phase 10', 'Rummy-style game with ten phases.', 250.00, 0, 5, 2, 6, 7, 30, 1, 'PLAY-PHASE-10-3DD7601A', 'بلاسيتك بوكس - المراحل العاشره', 19, 'Card Games', 'Rummy-style game with ten phases.', 'Complete one phase per round; if you fail, repeat the phase next round.', NULL, NULL, 250.00, NULL, 'https://nilco-int.com/en/products/246-plastic-box-phase-10', 'Egyptian/official listing observed; not Playroom inventory. Observed plastic-box Phase 10 edition from Nilco; do not assume retailer stock.', CURDATE(), 'MARKET_VERIFIED', 'APPROVED');
INSERT INTO product_categories (product_id, category_id) VALUES (62, 4);
INSERT INTO product_categories (product_id, category_id) VALUES (62, 15);
INSERT INTO product_suppliers (product_id, supplier_id, is_available) VALUES (62, 6, 0);
INSERT INTO products (product_id, category_id, product_name, description, price, stock_quantity, reorder_level, min_players, max_players, min_age, play_time, is_active, sku, arabic_name, brand_id, subcategory, short_description, gameplay_instructions, difficulty, game_language, market_price, market_discount, source_url, source_note, researched_at, data_origin, approval_status) VALUES (63, 4, 'Deal Millionaire', 'Card-based property trading game.', 250.00, 0, 5, NULL, NULL, NULL, NULL, 1, 'PLAY-DEAL-MILLIONAIRE-3C4AE9EC', NULL, NULL, 'Card Games', 'Card-based property trading game.', NULL, NULL, NULL, 250.00, NULL, 'https://nilco-int.com/en/products/244-plastic-box-deal-millionaire', 'Egyptian/official listing observed; not Playroom inventory. Nilco Plastic Box Deal Millionaire variant; price only applies to that exact variant.', CURDATE(), 'MARKET_VERIFIED', 'APPROVED');
INSERT INTO product_categories (product_id, category_id) VALUES (63, 4);
INSERT INTO product_suppliers (product_id, supplier_id, is_available) VALUES (63, 6, 0);
INSERT INTO products (product_id, category_id, product_name, description, price, stock_quantity, reorder_level, min_players, max_players, min_age, play_time, is_active, sku, arabic_name, brand_id, subcategory, short_description, gameplay_instructions, difficulty, game_language, market_price, market_discount, source_url, source_note, researched_at, data_origin, approval_status) VALUES (64, 4, 'Exploding Kittens', 'Players draw from a deck and use action cards to avoid elimination.', 1550.00, 0, 5, NULL, NULL, NULL, NULL, 1, 'PLAY-EXPLODING-KITTENS-0F9C22BB', NULL, NULL, 'Card Games', 'Players draw from a deck and use action cards to avoid elimination.', 'Draw cards in turns; use action cards to alter draws or avoid an exploding kitten.', NULL, NULL, 1550.00, NULL, 'https://www.hobbycorneregypt.com/products/exploding-kittens-1', 'Egyptian/official listing observed; not Playroom inventory. Observed listing only; actual platform inventory and supplier relationship unverified.', CURDATE(), 'MARKET_VERIFIED', 'APPROVED');
INSERT INTO product_categories (product_id, category_id) VALUES (64, 4);
INSERT INTO product_suppliers (product_id, supplier_id, is_available) VALUES (64, 6, 0);
INSERT INTO products (product_id, category_id, product_name, description, price, stock_quantity, reorder_level, min_players, max_players, min_age, play_time, is_active, sku, arabic_name, brand_id, subcategory, short_description, gameplay_instructions, difficulty, game_language, market_price, market_discount, source_url, source_note, researched_at, data_origin, approval_status) VALUES (65, 4, 'Exploding Kittens Good vs Evil', 'Standalone version inspired by the animated series and adding Armageddon cards.', 1795.00, 0, 5, NULL, NULL, NULL, NULL, 1, 'PLAY-EXPLODING-KITTENS-GOOD-VS-EVIL-E00ABF5E', NULL, NULL, 'Card Games', 'Standalone version inspired by the animated series and adding Armageddon cards.', 'Use your cards to survive drawing exploding kittens; the surviving player wins.', NULL, NULL, 1795.00, NULL, 'https://www.hobbycorneregypt.com/products/exploding-kittens-good-vs-evil', 'Egyptian/official listing observed; not Playroom inventory. Observed listing only; actual platform inventory and supplier relationship unverified.', CURDATE(), 'MARKET_VERIFIED', 'APPROVED');
INSERT INTO product_categories (product_id, category_id) VALUES (65, 4);
INSERT INTO product_suppliers (product_id, supplier_id, is_available) VALUES (65, 6, 0);
INSERT INTO brands (brand_id, brand_name) VALUES (31, 'Blue Orange');
INSERT INTO products (product_id, category_id, product_name, description, price, stock_quantity, reorder_level, min_players, max_players, min_age, play_time, is_active, sku, arabic_name, brand_id, subcategory, short_description, gameplay_instructions, difficulty, game_language, market_price, market_discount, source_url, source_note, researched_at, data_origin, approval_status) VALUES (66, 4, 'Taco Cat Goat Cheese Pizza', 'Fast reaction card game.', 195.00, 0, 5, NULL, NULL, NULL, NULL, 1, 'PLAY-TACO-CAT-GOAT-CHEESE-PIZZA-821E71D1', NULL, 31, 'Card Games', 'Fast reaction card game.', 'Say words in sequence, turn cards over and slap the central pile when a word matches the card.', NULL, NULL, 195.00, NULL, 'https://nilco-int.com/en/products/31-taco', 'Egyptian/official listing observed; not Playroom inventory. Nilco TACO product description identifies Taco Cat Goat Cheese Pizza. Price varies by indexed snapshot; observed 195 EGP product page.', CURDATE(), 'MARKET_VERIFIED', 'APPROVED');
INSERT INTO product_categories (product_id, category_id) VALUES (66, 4);
INSERT INTO product_suppliers (product_id, supplier_id, is_available) VALUES (66, 6, 0);
INSERT INTO products (product_id, category_id, product_name, description, price, stock_quantity, reorder_level, min_players, max_players, min_age, play_time, is_active, sku, arabic_name, brand_id, subcategory, short_description, gameplay_instructions, difficulty, game_language, market_price, market_discount, source_url, source_note, researched_at, data_origin, approval_status) VALUES (67, 4, 'Taco 2', 'Card game listed in Nilco’s catalogue.', 285.00, 0, 5, NULL, NULL, NULL, NULL, 1, 'PLAY-TACO-2-C266538A', NULL, NULL, 'Card Games', 'Card game listed in Nilco’s catalogue.', NULL, NULL, NULL, 285.00, NULL, 'https://nilco-int.com/en/products/174-taco-2', 'Egyptian/official listing observed; not Playroom inventory. Observed listing only; actual platform inventory and supplier relationship unverified.', CURDATE(), 'MARKET_VERIFIED', 'APPROVED');
INSERT INTO product_categories (product_id, category_id) VALUES (67, 4);
INSERT INTO product_suppliers (product_id, supplier_id, is_available) VALUES (67, 6, 0);
INSERT INTO products (product_id, category_id, product_name, description, price, stock_quantity, reorder_level, min_players, max_players, min_age, play_time, is_active, sku, arabic_name, brand_id, subcategory, short_description, gameplay_instructions, difficulty, game_language, market_price, market_discount, source_url, source_note, researched_at, data_origin, approval_status) VALUES (68, 4, 'Go Fish', 'Product information pending verification.', NULL, 0, 5, NULL, NULL, NULL, NULL, 1, 'PLAY-GO-FISH-11EDC1F2', NULL, 19, 'Card Games', NULL, NULL, NULL, NULL, NULL, NULL, 'https://kassemstore.com/product/go-fish-card-game-stitch', 'Egyptian/official listing observed; not Playroom inventory. Local retailer verified Disney Stitch variant at 295 EGP; original unspecified edition differs, price left unverified. No verified EGP price.', CURDATE(), 'MARKET_VERIFIED', 'APPROVED');
INSERT INTO product_categories (product_id, category_id) VALUES (68, 4);
INSERT INTO product_suppliers (product_id, supplier_id, is_available) VALUES (68, 6, 0);
INSERT INTO products (product_id, category_id, product_name, description, price, stock_quantity, reorder_level, min_players, max_players, min_age, play_time, is_active, sku, arabic_name, brand_id, subcategory, short_description, gameplay_instructions, difficulty, game_language, market_price, market_discount, source_url, source_note, researched_at, data_origin, approval_status) VALUES (69, 4, 'Scout', 'Card game about building and improving a performance lineup.', 1195.00, 0, 5, NULL, NULL, NULL, NULL, 1, 'PLAY-SCOUT-3608E4BD', NULL, NULL, 'Card Games', 'Card game about building and improving a performance lineup.', NULL, NULL, NULL, 1195.00, NULL, 'https://www.hobbycorneregypt.com/products/scout', 'Egyptian/official listing observed; not Playroom inventory. Hobby Corner product listing observed in older indexed snapshot; current price/availability may differ.', CURDATE(), 'MARKET_VERIFIED', 'APPROVED');
INSERT INTO product_categories (product_id, category_id) VALUES (69, 4);
INSERT INTO product_suppliers (product_id, supplier_id, is_available) VALUES (69, 6, 0);
INSERT INTO products (product_id, category_id, product_name, description, price, stock_quantity, reorder_level, min_players, max_players, min_age, play_time, is_active, sku, arabic_name, brand_id, subcategory, short_description, gameplay_instructions, difficulty, game_language, market_price, market_discount, source_url, source_note, researched_at, data_origin, approval_status) VALUES (70, 4, '12 Days', 'Holiday-themed card game played over twelve rounds.', 995.00, 0, 5, NULL, NULL, NULL, NULL, 1, 'PLAY-12-DAYS-5BB95899', NULL, NULL, 'Card Games', 'Holiday-themed card game played over twelve rounds.', 'Pass a gift card, reveal competing cards, collect round points and score remaining gifts.', NULL, NULL, 995.00, NULL, 'https://www.hobbycorneregypt.com/products/12-days', 'Egyptian/official listing observed; not Playroom inventory. Observed listing only; actual platform inventory and supplier relationship unverified.', CURDATE(), 'MARKET_VERIFIED', 'APPROVED');
INSERT INTO product_categories (product_id, category_id) VALUES (70, 4);
INSERT INTO product_suppliers (product_id, supplier_id, is_available) VALUES (70, 6, 0);
INSERT INTO products (product_id, category_id, product_name, description, price, stock_quantity, reorder_level, min_players, max_players, min_age, play_time, is_active, sku, arabic_name, brand_id, subcategory, short_description, gameplay_instructions, difficulty, game_language, market_price, market_discount, source_url, source_note, researched_at, data_origin, approval_status) VALUES (71, 4, '9 Lives', 'Push-your-luck card game based on a running total of nine.', 1395.00, 0, 5, NULL, NULL, NULL, NULL, 1, 'PLAY-9-LIVES-BC867356', NULL, NULL, 'Card Games', 'Push-your-luck card game based on a running total of nine.', 'Play numbered and action cards; force opponents to bust, and collect points.', NULL, NULL, 1395.00, NULL, 'https://www.hobbycorneregypt.com/products/9-lives', 'Egyptian/official listing observed; not Playroom inventory. Observed listing only; actual platform inventory and supplier relationship unverified.', CURDATE(), 'MARKET_VERIFIED', 'APPROVED');
INSERT INTO product_categories (product_id, category_id) VALUES (71, 4);
INSERT INTO product_suppliers (product_id, supplier_id, is_available) VALUES (71, 6, 0);
INSERT INTO products (product_id, category_id, product_name, description, price, stock_quantity, reorder_level, min_players, max_players, min_age, play_time, is_active, sku, arabic_name, brand_id, subcategory, short_description, gameplay_instructions, difficulty, game_language, market_price, market_discount, source_url, source_note, researched_at, data_origin, approval_status) VALUES (72, 4, '12 Gangsters', 'Product information pending verification.', 295.00, 0, 5, 3, 6, 9, NULL, 1, 'PLAY-12-GANGSTERS-B7ACE878', NULL, 31, 'Card Games', NULL, NULL, NULL, NULL, 295.00, NULL, 'https://nilco-int.com/en/products/169-12-gangsters', 'Egyptian/official listing observed; not Playroom inventory. Observed listing only; platform inventory and supplier relationship unverified.', CURDATE(), 'MARKET_VERIFIED', 'APPROVED');
INSERT INTO product_categories (product_id, category_id) VALUES (72, 4);
INSERT INTO product_suppliers (product_id, supplier_id, is_available) VALUES (72, 6, 0);
INSERT INTO products (product_id, category_id, product_name, description, price, stock_quantity, reorder_level, min_players, max_players, min_age, play_time, is_active, sku, arabic_name, brand_id, subcategory, short_description, gameplay_instructions, difficulty, game_language, market_price, market_discount, source_url, source_note, researched_at, data_origin, approval_status) VALUES (73, 4, 'Oh My Gold', 'Product information pending verification.', 275.00, 0, 5, 2, 4, 6, NULL, 1, 'PLAY-OH-MY-GOLD-CD78648C', NULL, 31, 'Card Games', NULL, NULL, NULL, NULL, 275.00, NULL, 'https://nilco-int.com/en/products/172-oh-my-gold', 'Egyptian/official listing observed; not Playroom inventory. Observed listing only; actual platform inventory and supplier relationship unverified.', CURDATE(), 'MARKET_VERIFIED', 'APPROVED');
INSERT INTO product_categories (product_id, category_id) VALUES (73, 4);
INSERT INTO product_categories (product_id, category_id) VALUES (73, 15);
INSERT INTO product_suppliers (product_id, supplier_id, is_available) VALUES (73, 6, 0);
INSERT INTO products (product_id, category_id, product_name, description, price, stock_quantity, reorder_level, min_players, max_players, min_age, play_time, is_active, sku, arabic_name, brand_id, subcategory, short_description, gameplay_instructions, difficulty, game_language, market_price, market_discount, source_url, source_note, researched_at, data_origin, approval_status) VALUES (74, 4, 'Uly & Polly', 'Search for a hidden wolf among the sheep.', 275.00, 0, 5, 2, 5, 5, 15, 1, 'PLAY-ULY-POLLY-7F2DDEE0', NULL, 31, 'Card Games', 'Search for a hidden wolf among the sheep.', 'One player hides the wolf; others move the sheepdog to locate it.', NULL, NULL, 275.00, NULL, 'https://nilco-int.com/en/products/175-uly-amp-polly', 'Egyptian/official listing observed; not Playroom inventory. Observed listing only; platform inventory and supplier relationship unverified.', CURDATE(), 'MARKET_VERIFIED', 'APPROVED');
INSERT INTO product_categories (product_id, category_id) VALUES (74, 4);
INSERT INTO product_categories (product_id, category_id) VALUES (74, 15);
INSERT INTO product_suppliers (product_id, supplier_id, is_available) VALUES (74, 6, 0);
INSERT INTO products (product_id, category_id, product_name, description, price, stock_quantity, reorder_level, min_players, max_players, min_age, play_time, is_active, sku, arabic_name, brand_id, subcategory, short_description, gameplay_instructions, difficulty, game_language, market_price, market_discount, source_url, source_note, researched_at, data_origin, approval_status) VALUES (75, 4, 'Bubble Stories', 'Product information pending verification.', 275.00, 0, 5, 2, 4, 6, NULL, 1, 'PLAY-BUBBLE-STORIES-6D8F556D', NULL, 31, 'Card Games', NULL, NULL, NULL, NULL, 275.00, NULL, 'https://nilco-int.com/en/products/176-bubble-stories', 'Egyptian/official listing observed; not Playroom inventory. Observed listing only; actual platform inventory and supplier relationship unverified.', CURDATE(), 'MARKET_VERIFIED', 'APPROVED');
INSERT INTO product_categories (product_id, category_id) VALUES (75, 4);
INSERT INTO product_categories (product_id, category_id) VALUES (75, 15);
INSERT INTO product_suppliers (product_id, supplier_id, is_available) VALUES (75, 6, 0);
INSERT INTO products (product_id, category_id, product_name, description, price, stock_quantity, reorder_level, min_players, max_players, min_age, play_time, is_active, sku, arabic_name, brand_id, subcategory, short_description, gameplay_instructions, difficulty, game_language, market_price, market_discount, source_url, source_note, researched_at, data_origin, approval_status) VALUES (76, 4, 'I Am a Banana', 'Product information pending verification.', 395.00, 0, 5, NULL, NULL, NULL, NULL, 1, 'PLAY-I-AM-A-BANANA-A2FBD734', NULL, 31, 'Card Games', NULL, NULL, NULL, NULL, 395.00, NULL, 'https://nilco-int.com/en/products/167-i-am-a-banana', 'Egyptian/official listing observed; not Playroom inventory. Observed listing only; actual platform inventory and supplier relationship unverified.', CURDATE(), 'MARKET_VERIFIED', 'APPROVED');
INSERT INTO product_categories (product_id, category_id) VALUES (76, 4);
INSERT INTO product_suppliers (product_id, supplier_id, is_available) VALUES (76, 6, 0);
INSERT INTO products (product_id, category_id, product_name, description, price, stock_quantity, reorder_level, min_players, max_players, min_age, play_time, is_active, sku, arabic_name, brand_id, subcategory, short_description, gameplay_instructions, difficulty, game_language, market_price, market_discount, source_url, source_note, researched_at, data_origin, approval_status) VALUES (77, 4, 'Shut Up!', 'Product information pending verification.', 395.00, 0, 5, 3, 12, NULL, NULL, 1, 'PLAY-SHUT-UP-36B4E265', NULL, NULL, 'Card Games', NULL, NULL, NULL, NULL, 395.00, NULL, 'https://nilco-int.com/en/products/171-shut-up', 'Egyptian/official listing observed; not Playroom inventory. Observed listing only; actual platform inventory and supplier relationship unverified.', CURDATE(), 'MARKET_VERIFIED', 'APPROVED');
INSERT INTO product_categories (product_id, category_id) VALUES (77, 4);
INSERT INTO product_suppliers (product_id, supplier_id, is_available) VALUES (77, 6, 0);
INSERT INTO products (product_id, category_id, product_name, description, price, stock_quantity, reorder_level, min_players, max_players, min_age, play_time, is_active, sku, arabic_name, brand_id, subcategory, short_description, gameplay_instructions, difficulty, game_language, market_price, market_discount, source_url, source_note, researched_at, data_origin, approval_status) VALUES (78, 4, 'Shitty Questions', 'Question-and-answer party game.', 395.00, 0, 5, NULL, NULL, NULL, NULL, 1, 'PLAY-SHITTY-QUESTIONS-F4A3C223', NULL, 31, 'Card Games', 'Question-and-answer party game.', 'Ask questions and secretly rate each response with the game pieces.', NULL, NULL, 395.00, NULL, 'https://nilco-int.com/en/products/170-shitty-questions', 'Egyptian/official listing observed; not Playroom inventory. Observed listing only; actual platform inventory and supplier relationship unverified.', CURDATE(), 'MARKET_VERIFIED', 'APPROVED');
INSERT INTO product_categories (product_id, category_id) VALUES (78, 4);
INSERT INTO product_suppliers (product_id, supplier_id, is_available) VALUES (78, 6, 0);
INSERT INTO brands (brand_id, brand_name) VALUES (39, 'ABtalks');
INSERT INTO products (product_id, category_id, product_name, description, price, stock_quantity, reorder_level, min_players, max_players, min_age, play_time, is_active, sku, arabic_name, brand_id, subcategory, short_description, gameplay_instructions, difficulty, game_language, market_price, market_discount, source_url, source_note, researched_at, data_origin, approval_status) VALUES (79, 4, '#ABtalks', 'Conversation cards inspired by the interview show.', 900.00, 0, 5, NULL, NULL, 12, NULL, 1, 'PLAY-ABTALKS-3DAFE668', NULL, 39, 'Card Games', 'Conversation cards inspired by the interview show.', NULL, NULL, NULL, 900.00, NULL, 'https://nilco-int.com/en/products/342-abtalks-official-card-game', 'Egyptian/official listing observed; not Playroom inventory. Nilco product listing; official brand title retained. Supplier relationship and platform stock unverified.', CURDATE(), 'MARKET_VERIFIED', 'APPROVED');
INSERT INTO product_categories (product_id, category_id) VALUES (79, 4);
INSERT INTO product_suppliers (product_id, supplier_id, is_available) VALUES (79, 6, 0);
INSERT INTO products (product_id, category_id, product_name, description, price, stock_quantity, reorder_level, min_players, max_players, min_age, play_time, is_active, sku, arabic_name, brand_id, subcategory, short_description, gameplay_instructions, difficulty, game_language, market_price, market_discount, source_url, source_note, researched_at, data_origin, approval_status) VALUES (80, 2, 'Monopoly Empire', 'Compete over brand-themed properties with tokens, money, cards and dice.', 595.00, 0, 5, NULL, NULL, NULL, NULL, 1, 'PLAY-MONOPOLY-EMPIRE-BA711C73', NULL, NULL, 'Family Games', 'Compete over brand-themed properties with tokens, money, cards and dice.', NULL, NULL, 'English', 595.00, NULL, 'https://diwanegypt.com/product/monopoly-empire-game-english-sc801/', 'Egyptian/official listing observed; not Playroom inventory. Exact Diwan listing SC801; publisher/brand unconfirmed. source_sku: 2026011150150 market_availability: In stock at source', CURDATE(), 'MARKET_VERIFIED', 'APPROVED');
INSERT INTO product_categories (product_id, category_id) VALUES (80, 9);
INSERT INTO product_categories (product_id, category_id) VALUES (80, 2);
INSERT INTO product_suppliers (product_id, supplier_id, is_available) VALUES (80, 6, 0);
INSERT INTO products (product_id, category_id, product_name, description, price, stock_quantity, reorder_level, min_players, max_players, min_age, play_time, is_active, sku, arabic_name, brand_id, subcategory, short_description, gameplay_instructions, difficulty, game_language, market_price, market_discount, source_url, source_note, researched_at, data_origin, approval_status) VALUES (81, 2, 'Monopoly for Millennials', 'Millennial-themed Monopoly edition with themed tokens, cards, money and challenges.', 690.00, 0, 5, NULL, NULL, NULL, NULL, 1, 'PLAY-MONOPOLY-FOR-MILLENNIALS-73DB46BB', NULL, NULL, 'Family Games', 'Millennial-themed Monopoly edition with themed tokens, cards, money and challenges.', NULL, NULL, NULL, 690.00, NULL, 'https://diwanegypt.com/product/monopoly-for-millennials-game-sc806/', 'Egyptian/official listing observed; not Playroom inventory. Diwan SC806 listing; publisher unconfirmed. source_sku: 2026011150129 market_availability: In stock at source', CURDATE(), 'MARKET_VERIFIED', 'APPROVED');
INSERT INTO product_categories (product_id, category_id) VALUES (81, 9);
INSERT INTO product_categories (product_id, category_id) VALUES (81, 2);
INSERT INTO product_suppliers (product_id, supplier_id, is_available) VALUES (81, 6, 0);
INSERT INTO products (product_id, category_id, product_name, description, price, stock_quantity, reorder_level, min_players, max_players, min_age, play_time, is_active, sku, arabic_name, brand_id, subcategory, short_description, gameplay_instructions, difficulty, game_language, market_price, market_discount, source_url, source_note, researched_at, data_origin, approval_status) VALUES (82, 2, 'Bank El Haz', 'Compete to acquire properties and take control of the city.', 475.00, 0, 5, NULL, NULL, 10, 30, 1, 'PLAY-BANK-EL-HAZ-64A54D19', 'بنك الحظ الأصلى', 19, 'Family Games', 'Compete to acquire properties and take control of the city.', NULL, NULL, NULL, 475.00, NULL, 'https://nilco-int.com/en/products/221-original-bank-el-hazz', 'Egyptian/official listing observed; not Playroom inventory. Original Bank El-Hazz. Product metadata says 2–6 but description says 2–4: players left unverified. arabic_source_url: https://nilco-int.com/index.php/ar/products/221-original-bank-el-hazz source_sku: 6223007320238 market_availability: In stock at source', CURDATE(), 'MARKET_VERIFIED', 'APPROVED');
INSERT INTO product_categories (product_id, category_id) VALUES (82, 9);
INSERT INTO product_categories (product_id, category_id) VALUES (82, 2);
INSERT INTO product_suppliers (product_id, supplier_id, is_available) VALUES (82, 6, 0);
INSERT INTO products (product_id, category_id, product_name, description, price, stock_quantity, reorder_level, min_players, max_players, min_age, play_time, is_active, sku, arabic_name, brand_id, subcategory, short_description, gameplay_instructions, difficulty, game_language, market_price, market_discount, source_url, source_note, researched_at, data_origin, approval_status) VALUES (83, 2, 'Jackaroo', 'Use playing cards to move marbles around a wooden board.', 650.00, 0, 5, 2, 4, 10, 30, 1, 'PLAY-JACKAROO-F01FD152', 'جكارو', 19, 'Family Games', 'Use playing cards to move marbles around a wooden board.', NULL, NULL, NULL, 650.00, NULL, 'https://nilco-int.com/en/products/216-jackaroo', 'Egyptian/official listing observed; not Playroom inventory. arabic_source_url: https://nilco-int.com/ar/products/216-%D8%AC%D9%83%D8%A7%D8%B1%D9%88 source_sku: 6223007320016 market_availability: In stock at source', CURDATE(), 'MARKET_VERIFIED', 'APPROVED');
INSERT INTO product_categories (product_id, category_id) VALUES (83, 9);
INSERT INTO product_categories (product_id, category_id) VALUES (83, 2);
INSERT INTO product_categories (product_id, category_id) VALUES (83, 15);
INSERT INTO product_suppliers (product_id, supplier_id, is_available) VALUES (83, 6, 0);
INSERT INTO products (product_id, category_id, product_name, description, price, stock_quantity, reorder_level, min_players, max_players, min_age, play_time, is_active, sku, arabic_name, brand_id, subcategory, short_description, gameplay_instructions, difficulty, game_language, market_price, market_discount, source_url, source_note, researched_at, data_origin, approval_status) VALUES (84, 2, 'Jackaroo Deluxe', 'Deluxe wooden board for moving marbles using playing cards.', 1190.00, 0, 5, 2, 4, 10, 30, 1, 'PLAY-JACKAROO-DELUXE-A4305F57', 'جاكارو ديلوكس', 19, 'Family Games', 'Deluxe wooden board for moving marbles using playing cards.', NULL, NULL, NULL, 1190.00, NULL, 'https://nilco-int.com/en/products/218-%D8%AC%D8%A7%D9%83%D8%A7%D8%B1%D9%88-%D8%AF%D9%8A%D9%84%D9%88%D9%83%D8%B3', 'Egyptian/official listing observed; not Playroom inventory. Nilco Delux edition, not estimated price. source_sku: 6223007322515 market_availability: Out of stock', CURDATE(), 'MARKET_VERIFIED', 'APPROVED');
INSERT INTO product_categories (product_id, category_id) VALUES (84, 9);
INSERT INTO product_categories (product_id, category_id) VALUES (84, 2);
INSERT INTO product_categories (product_id, category_id) VALUES (84, 15);
INSERT INTO product_suppliers (product_id, supplier_id, is_available) VALUES (84, 6, 0);
INSERT INTO products (product_id, category_id, product_name, description, price, stock_quantity, reorder_level, min_players, max_players, min_age, play_time, is_active, sku, arabic_name, brand_id, subcategory, short_description, gameplay_instructions, difficulty, game_language, market_price, market_discount, source_url, source_note, researched_at, data_origin, approval_status) VALUES (85, 2, 'Jackaroo LOC', 'Move marbles using playing cards on a wooden game board.', 695.00, 0, 5, 2, 4, 10, NULL, 1, 'PLAY-JACKAROO-LOC-0567743F', NULL, 19, 'Family Games', 'Move marbles using playing cards on a wooden game board.', NULL, NULL, NULL, 695.00, NULL, 'https://nilco-int.com/en/products/361-jackaroo-loc', 'Egyptian/official listing observed; not Playroom inventory. Nilco brand catalog lists price and specs; product URL confirmed. source_sku: 6223007323529', CURDATE(), 'MARKET_VERIFIED', 'APPROVED');
INSERT INTO product_categories (product_id, category_id) VALUES (85, 9);
INSERT INTO product_categories (product_id, category_id) VALUES (85, 2);
INSERT INTO product_categories (product_id, category_id) VALUES (85, 15);
INSERT INTO product_suppliers (product_id, supplier_id, is_available) VALUES (85, 6, 0);
INSERT INTO products (product_id, category_id, product_name, description, price, stock_quantity, reorder_level, min_players, max_players, min_age, play_time, is_active, sku, arabic_name, brand_id, subcategory, short_description, gameplay_instructions, difficulty, game_language, market_price, market_discount, source_url, source_note, researched_at, data_origin, approval_status) VALUES (86, 2, 'Backgammon', 'Roll dice, move your pieces around the board and race to bear them all off.', 389.00, 0, 5, 2, 2, 7, 15, 1, 'PLAY-BACKGAMMON-7EE67380', 'نيلكو طاولة كارتون شو بوكس', 19, 'Family Games', 'Roll dice, move your pieces around the board and race to bear them all off.', NULL, NULL, NULL, 389.00, NULL, 'https://nilco-int.com/en/products/358-nilco-tawla-show-box-carton', 'Egyptian/official listing observed; not Playroom inventory. Tawla show-box carton edition. arabic_source_url: https://nilco-int.com/ar/products/358-%D9%86%D9%8A%D9%84%D9%83%D9%88-%D8%B7%D8%A7%D9%88%D9%84%D8%A9-%D9%83%D8%A7%D8%B1%D8%AA%D9%88%D9%86-%D8%B4%D9%88-%D8%A8%D9%88%D9%83%D8%B3 source_sku: 6223007324151 market_availability: In stock at source', CURDATE(), 'MARKET_VERIFIED', 'APPROVED');
INSERT INTO product_categories (product_id, category_id) VALUES (86, 9);
INSERT INTO product_categories (product_id, category_id) VALUES (86, 2);
INSERT INTO product_categories (product_id, category_id) VALUES (86, 15);
INSERT INTO product_suppliers (product_id, supplier_id, is_available) VALUES (86, 6, 0);
INSERT INTO products (product_id, category_id, product_name, description, price, stock_quantity, reorder_level, min_players, max_players, min_age, play_time, is_active, sku, arabic_name, brand_id, subcategory, short_description, gameplay_instructions, difficulty, game_language, market_price, market_discount, source_url, source_note, researched_at, data_origin, approval_status) VALUES (87, 2, 'Ludo', 'Race four pieces from the starting area to the home triangle.', 49.00, 0, 5, NULL, NULL, NULL, NULL, 1, 'PLAY-LUDO-9363F895', NULL, 19, 'Family Games', 'Race four pieces from the starting area to the home triangle.', NULL, NULL, NULL, 49.00, NULL, 'https://diwanegypt.com/product/nilco-ludo/', 'Egyptian/official listing observed; not Playroom inventory. source_sku: 6223007320153 market_availability: Out of stock', CURDATE(), 'MARKET_VERIFIED', 'APPROVED');
INSERT INTO product_categories (product_id, category_id) VALUES (87, 9);
INSERT INTO product_categories (product_id, category_id) VALUES (87, 2);
INSERT INTO product_suppliers (product_id, supplier_id, is_available) VALUES (87, 6, 0);
INSERT INTO products (product_id, category_id, product_name, description, price, stock_quantity, reorder_level, min_players, max_players, min_age, play_time, is_active, sku, arabic_name, brand_id, subcategory, short_description, gameplay_instructions, difficulty, game_language, market_price, market_discount, source_url, source_note, researched_at, data_origin, approval_status) VALUES (88, 2, 'Snakes and Ladders', 'Roll dice and race to the end of a numbered board; ladders advance you and snakes set you back.', 245.00, 0, 5, 2, 4, 4, 15, 1, 'PLAY-SNAKES-AND-LADDERS-47516149', NULL, 19, 'Family Games', 'Roll dice and race to the end of a numbered board; ladders advance you and snakes set you back.', NULL, NULL, NULL, 245.00, NULL, 'https://nilco-int.com/en/products/227-giant-snakes-and-ladders', 'Egyptian/official listing observed; not Playroom inventory. Giant edition; availability not recorded because source data inconsistent. source_sku: 6223007320115', CURDATE(), 'MARKET_VERIFIED', 'APPROVED');
INSERT INTO product_categories (product_id, category_id) VALUES (88, 9);
INSERT INTO product_categories (product_id, category_id) VALUES (88, 2);
INSERT INTO product_categories (product_id, category_id) VALUES (88, 15);
INSERT INTO product_suppliers (product_id, supplier_id, is_available) VALUES (88, 6, 0);
INSERT INTO brands (brand_id, brand_name) VALUES (47, 'IKEA');
INSERT INTO products (product_id, category_id, product_name, description, price, stock_quantity, reorder_level, min_players, max_players, min_age, play_time, is_active, sku, arabic_name, brand_id, subcategory, short_description, gameplay_instructions, difficulty, game_language, market_price, market_discount, source_url, source_note, researched_at, data_origin, approval_status) VALUES (89, 2, 'Tic Tac Toe', 'Product information pending verification.', 1999.00, 0, 5, NULL, NULL, NULL, NULL, 1, 'PLAY-TIC-TAC-TOE-66B35CE4', NULL, 47, 'Family Games', NULL, NULL, NULL, NULL, 1999.00, NULL, 'https://www.ikea.com/eg/en/p/grejsimojs-board-game-tic-tac-toe-multicolour-50602032/', 'Egyptian/official listing observed; not Playroom inventory. GREJSIMOJS physical tic-tac-toe board game. No claim about availability.', CURDATE(), 'MARKET_VERIFIED', 'APPROVED');
INSERT INTO product_categories (product_id, category_id) VALUES (89, 9);
INSERT INTO product_categories (product_id, category_id) VALUES (89, 2);
INSERT INTO product_suppliers (product_id, supplier_id, is_available) VALUES (89, 6, 0);
INSERT INTO brands (brand_id, brand_name) VALUES (48, 'Disney');
INSERT INTO products (product_id, category_id, product_name, description, price, stock_quantity, reorder_level, min_players, max_players, min_age, play_time, is_active, sku, arabic_name, brand_id, subcategory, short_description, gameplay_instructions, difficulty, game_language, market_price, market_discount, source_url, source_note, researched_at, data_origin, approval_status) VALUES (90, 2, 'Checkers', 'A Lion King themed checkers board game.', 260.00, 0, 5, 2, 2, 8, 15, 1, 'PLAY-CHECKERS-D18CFCD6', NULL, 48, 'Family Games', 'A Lion King themed checkers board game.', NULL, NULL, NULL, 260.00, NULL, 'https://nilco-int.com/en/products/200-disney-checkers-lion-king', 'Egyptian/official listing observed; not Playroom inventory. Source is Disney Lion King edition. source_sku: 6223007321983 market_availability: In stock at source', CURDATE(), 'MARKET_VERIFIED', 'APPROVED');
INSERT INTO product_categories (product_id, category_id) VALUES (90, 9);
INSERT INTO product_categories (product_id, category_id) VALUES (90, 2);
INSERT INTO product_categories (product_id, category_id) VALUES (90, 15);
INSERT INTO product_suppliers (product_id, supplier_id, is_available) VALUES (90, 6, 0);
INSERT INTO brands (brand_id, brand_name) VALUES (49, 'Hasbro Gaming');
INSERT INTO products (product_id, category_id, product_name, description, price, stock_quantity, reorder_level, min_players, max_players, min_age, play_time, is_active, sku, arabic_name, brand_id, subcategory, short_description, gameplay_instructions, difficulty, game_language, market_price, market_discount, source_url, source_note, researched_at, data_origin, approval_status) VALUES (91, 2, 'Jenga', 'Remove a wooden block and place it on top of the tower without causing it to collapse.', 1149.00, 0, 5, NULL, NULL, 6, NULL, 1, 'PLAY-JENGA-D6F7410F', 'جينجا كلاسيك', 49, 'Family Games', 'Remove a wooden block and place it on top of the tower without causing it to collapse.', NULL, NULL, NULL, 1149.00, NULL, 'https://z4eg.com/product/hasbro-gaming-jenga-classic/', 'Egyptian/official listing observed; not Playroom inventory. Original classic 54-block Hasbro Gaming edition. Players are 1+; no maximum stated. source_sku: 6223007320672', CURDATE(), 'MARKET_VERIFIED', 'APPROVED');
INSERT INTO product_categories (product_id, category_id) VALUES (91, 9);
INSERT INTO product_categories (product_id, category_id) VALUES (91, 2);
INSERT INTO product_suppliers (product_id, supplier_id, is_available) VALUES (91, 6, 0);
INSERT INTO products (product_id, category_id, product_name, description, price, stock_quantity, reorder_level, min_players, max_players, min_age, play_time, is_active, sku, arabic_name, brand_id, subcategory, short_description, gameplay_instructions, difficulty, game_language, market_price, market_discount, source_url, source_note, researched_at, data_origin, approval_status) VALUES (92, 2, 'Rummikub', 'Arrange numbered tiles and rearrange existing groups to empty your rack.', 1095.00, 0, 5, 2, 4, 7, 20, 1, 'PLAY-RUMMIKUB-59308DFF', 'رامي كاب', NULL, 'Family Games', 'Arrange numbered tiles and rearrange existing groups to empty your rack.', NULL, NULL, NULL, 1095.00, NULL, 'https://nilco-int.com/en/products/87-rummikub', 'Egyptian/official listing observed; not Playroom inventory. arabic_source_url: https://nilco-int.com/ar/products/87-rummikub source_sku: 6223007321075 market_availability: Out of stock', CURDATE(), 'MARKET_VERIFIED', 'APPROVED');
INSERT INTO product_categories (product_id, category_id) VALUES (92, 9);
INSERT INTO product_categories (product_id, category_id) VALUES (92, 2);
INSERT INTO product_categories (product_id, category_id) VALUES (92, 15);
INSERT INTO product_suppliers (product_id, supplier_id, is_available) VALUES (92, 6, 0);
INSERT INTO products (product_id, category_id, product_name, description, price, stock_quantity, reorder_level, min_players, max_players, min_age, play_time, is_active, sku, arabic_name, brand_id, subcategory, short_description, gameplay_instructions, difficulty, game_language, market_price, market_discount, source_url, source_note, researched_at, data_origin, approval_status) VALUES (93, 2, 'Sequence', 'Place counters according to cards and try to form connected lines of five.', 450.00, 0, 5, 2, 8, 7, 30, 1, 'PLAY-SEQUENCE-BF37C7C2', NULL, 19, 'Family Games', 'Place counters according to cards and try to form connected lines of five.', NULL, NULL, NULL, 450.00, NULL, 'https://nilco-int.com/en/products/364-sequence-classic-local-plastic-chips-', 'Egyptian/official listing observed; not Playroom inventory. Classic local plastic chips edition; source details rather than Deluxe version. source_sku: 6223007324670', CURDATE(), 'MARKET_VERIFIED', 'APPROVED');
INSERT INTO product_categories (product_id, category_id) VALUES (93, 9);
INSERT INTO product_categories (product_id, category_id) VALUES (93, 2);
INSERT INTO product_categories (product_id, category_id) VALUES (93, 15);
INSERT INTO product_suppliers (product_id, supplier_id, is_available) VALUES (93, 6, 0);
INSERT INTO products (product_id, category_id, product_name, description, price, stock_quantity, reorder_level, min_players, max_players, min_age, play_time, is_active, sku, arabic_name, brand_id, subcategory, short_description, gameplay_instructions, difficulty, game_language, market_price, market_discount, source_url, source_note, researched_at, data_origin, approval_status) VALUES (94, 2, 'Triominos', 'Place triangular numbered tiles to match adjacent sides and accumulate points.', 795.00, 0, 5, 2, 4, NULL, 15, 1, 'PLAY-TRIOMINOS-7C0CB6AC', 'نيلكو تريومينوس', 19, 'Family Games', 'Place triangular numbered tiles to match adjacent sides and accumulate points.', NULL, NULL, NULL, 795.00, NULL, 'https://nilco-int.com/en/products/346-nilco-triominos', 'Egyptian/official listing observed; not Playroom inventory. Age differs between detail page and newer listing; min age left unverified. arabic_source_url: https://nilco-int.com/ar/products/346-%D9%86%D9%8A%D9%84%D9%83%D9%88-%D8%AA%D8%B1%D9%8A%D9%88%D9%85%D9%8A%D9%86%D9%88%D8%B3 source_sku: 6223007324274 market_availability: In stock at source', CURDATE(), 'MARKET_VERIFIED', 'APPROVED');
INSERT INTO product_categories (product_id, category_id) VALUES (94, 9);
INSERT INTO product_categories (product_id, category_id) VALUES (94, 2);
INSERT INTO product_categories (product_id, category_id) VALUES (94, 15);
INSERT INTO product_suppliers (product_id, supplier_id, is_available) VALUES (94, 6, 0);
INSERT INTO products (product_id, category_id, product_name, description, price, stock_quantity, reorder_level, min_players, max_players, min_age, play_time, is_active, sku, arabic_name, brand_id, subcategory, short_description, gameplay_instructions, difficulty, game_language, market_price, market_discount, source_url, source_note, researched_at, data_origin, approval_status) VALUES (95, 2, 'Gobblet Gobblers', 'Line up three of your pieces; larger pieces can cover smaller ones.', 425.00, 0, 5, NULL, NULL, 5, 5, 1, 'PLAY-GOBBLET-GOBBLERS-03106D21', 'جوبلت جوبليرز', 31, 'Family Games', 'Line up three of your pieces; larger pieces can cover smaller ones.', NULL, NULL, NULL, 425.00, NULL, 'https://nilco-int.com/en/products/41-gobblet-gobblers', 'Egyptian/official listing observed; not Playroom inventory. Source lists 2–4 but game description is not explicit; player count omitted pending publisher verification. arabic_source_url: https://nilco-int.com/ar/products/41-%D8%AC%D9%88%D8%A8%D9%84%D8%AA-%D8%AC%D9%88%D8%A8%D9%84%D9%8A%D8%B1%D8%B2 source_sku: 6223007321013 market_availability: Out of stock', CURDATE(), 'MARKET_VERIFIED', 'APPROVED');
INSERT INTO product_categories (product_id, category_id) VALUES (95, 9);
INSERT INTO product_categories (product_id, category_id) VALUES (95, 2);
INSERT INTO product_suppliers (product_id, supplier_id, is_available) VALUES (95, 6, 0);
INSERT INTO products (product_id, category_id, product_name, description, price, stock_quantity, reorder_level, min_players, max_players, min_age, play_time, is_active, sku, arabic_name, brand_id, subcategory, short_description, gameplay_instructions, difficulty, game_language, market_price, market_discount, source_url, source_note, researched_at, data_origin, approval_status) VALUES (96, 2, 'Dots and Lines', 'Take turns placing horizontal or vertical lines on a grid of dots to accumulate points.', 350.00, 0, 5, 2, 2, 7, 15, 1, 'PLAY-DOTS-AND-LINES-E5273890', 'دوتس أند لاينز', 19, 'Family Games', 'Take turns placing horizontal or vertical lines on a grid of dots to accumulate points.', NULL, NULL, NULL, 350.00, NULL, 'https://nilco-int.com/en/products/92-dots-and-lines', 'Egyptian/official listing observed; not Playroom inventory. arabic_source_url: https://nilco-int.com/index.php/ar/products/92-%D8%AF%D9%88%D8%AA%D8%B3-%D8%A3%D9%86%D8%AF-%D9%84%D8%A7%D9%8A%D9%86%D8%B2 source_sku: 6223007320092 market_availability: Out of stock', CURDATE(), 'MARKET_VERIFIED', 'APPROVED');
INSERT INTO product_categories (product_id, category_id) VALUES (96, 9);
INSERT INTO product_categories (product_id, category_id) VALUES (96, 2);
INSERT INTO product_categories (product_id, category_id) VALUES (96, 15);
INSERT INTO product_suppliers (product_id, supplier_id, is_available) VALUES (96, 6, 0);
INSERT INTO products (product_id, category_id, product_name, description, price, stock_quantity, reorder_level, min_players, max_players, min_age, play_time, is_active, sku, arabic_name, brand_id, subcategory, short_description, gameplay_instructions, difficulty, game_language, market_price, market_discount, source_url, source_note, researched_at, data_origin, approval_status) VALUES (97, 2, 'Arabic Crosswords', 'Arabic-language crossword word puzzle game.', 345.00, 0, 5, NULL, NULL, 10, NULL, 1, 'PLAY-ARABIC-CROSSWORDS-50C18960', NULL, 19, 'Family Games', 'Arabic-language crossword word puzzle game.', NULL, NULL, 'Arabic', 345.00, NULL, 'https://nilco-int.com/en/products/224-cross-words-arabic', 'Egyptian/official listing observed; not Playroom inventory.', CURDATE(), 'MARKET_VERIFIED', 'APPROVED');
INSERT INTO product_categories (product_id, category_id) VALUES (97, 9);
INSERT INTO product_categories (product_id, category_id) VALUES (97, 7);
INSERT INTO product_categories (product_id, category_id) VALUES (97, 2);
INSERT INTO product_suppliers (product_id, supplier_id, is_available) VALUES (97, 6, 0);
INSERT INTO products (product_id, category_id, product_name, description, price, stock_quantity, reorder_level, min_players, max_players, min_age, play_time, is_active, sku, arabic_name, brand_id, subcategory, short_description, gameplay_instructions, difficulty, game_language, market_price, market_discount, source_url, source_note, researched_at, data_origin, approval_status) VALUES (98, 2, 'Ocean Traps', 'Capture rival pirates and avoid being surrounded.', 275.00, 0, 5, 2, 6, 6, 15, 1, 'PLAY-OCEAN-TRAPS-DDA26497', NULL, 19, 'Family Games', 'Capture rival pirates and avoid being surrounded.', NULL, NULL, NULL, 275.00, NULL, 'https://nilco-int.com/en/products/116-ocean-traps', 'Egyptian/official listing observed; not Playroom inventory. source_sku: 6223007320535 market_availability: In stock at source', CURDATE(), 'MARKET_VERIFIED', 'APPROVED');
INSERT INTO product_categories (product_id, category_id) VALUES (98, 9);
INSERT INTO product_categories (product_id, category_id) VALUES (98, 2);
INSERT INTO product_categories (product_id, category_id) VALUES (98, 15);
INSERT INTO product_suppliers (product_id, supplier_id, is_available) VALUES (98, 6, 0);
INSERT INTO products (product_id, category_id, product_name, description, price, stock_quantity, reorder_level, min_players, max_players, min_age, play_time, is_active, sku, arabic_name, brand_id, subcategory, short_description, gameplay_instructions, difficulty, game_language, market_price, market_discount, source_url, source_note, researched_at, data_origin, approval_status) VALUES (99, 2, 'Twist and Turn', 'Follow the color prompts on a mat and maintain your balance.', 425.00, 0, 5, 2, 12, 6, 30, 1, 'PLAY-TWIST-AND-TURN-150A62A3', NULL, 19, 'Family Games', 'Follow the color prompts on a mat and maintain your balance.', NULL, NULL, NULL, 425.00, NULL, 'https://nilco-int.com/en/products/240-twist-and-turn', 'Egyptian/official listing observed; not Playroom inventory. source_sku: 6223007320214 market_availability: Out of stock', CURDATE(), 'MARKET_VERIFIED', 'APPROVED');
INSERT INTO product_categories (product_id, category_id) VALUES (99, 9);
INSERT INTO product_categories (product_id, category_id) VALUES (99, 2);
INSERT INTO product_categories (product_id, category_id) VALUES (99, 15);
INSERT INTO product_suppliers (product_id, supplier_id, is_available) VALUES (99, 6, 0);
INSERT INTO products (product_id, category_id, product_name, description, price, stock_quantity, reorder_level, min_players, max_players, min_age, play_time, is_active, sku, arabic_name, brand_id, subcategory, short_description, gameplay_instructions, difficulty, game_language, market_price, market_discount, source_url, source_note, researched_at, data_origin, approval_status) VALUES (100, 2, 'Pictionary', 'Teams take turns sketching clues while their teammates guess.', NULL, 0, 5, NULL, NULL, 8, NULL, 1, 'PLAY-PICTIONARY-F6915651', NULL, 23, 'Family Games', 'Teams take turns sketching clues while their teammates guess.', NULL, NULL, NULL, NULL, NULL, 'https://shop.mattel.com/products/pictionary-dkd47', 'Egyptian/official listing observed; not Playroom inventory. Official Mattel classic family board game product DKD47. Egyptian price for this exact edition not confirmed; card game and other versions excluded. No verified EGP price.', CURDATE(), 'MARKET_VERIFIED', 'APPROVED');
INSERT INTO product_categories (product_id, category_id) VALUES (100, 9);
INSERT INTO product_categories (product_id, category_id) VALUES (100, 2);
INSERT INTO product_suppliers (product_id, supplier_id, is_available) VALUES (100, 6, 0);
INSERT INTO products (product_id, category_id, product_name, description, price, stock_quantity, reorder_level, min_players, max_players, min_age, play_time, is_active, sku, arabic_name, brand_id, subcategory, short_description, gameplay_instructions, difficulty, game_language, market_price, market_discount, source_url, source_note, researched_at, data_origin, approval_status) VALUES (101, 2, 'Floor is Lava', 'Move between colored foam tiles without touching the floor and follow the challenges.', 790.00, 0, 5, 2, 6, 5, 15, 1, 'PLAY-FLOOR-IS-LAVA-790FD194', 'نيلكو فلورز لافا', 19, 'Family Games', 'Move between colored foam tiles without touching the floor and follow the challenges.', NULL, NULL, NULL, 790.00, NULL, 'https://nilco-int.com/en/products/343-nilco-floor-is-lava', 'Egyptian/official listing observed; not Playroom inventory. arabic_source_url: https://nilco-int.com/ar/products/343-%D9%86%D9%8A%D9%84%D9%83%D9%88-%D9%81%D9%84%D9%88%D8%B1%D8%B2-%D9%84%D8%A7%D9%81%D8%A7 source_sku: 6223007324250 market_availability: In stock at source', CURDATE(), 'MARKET_VERIFIED', 'APPROVED');
INSERT INTO product_categories (product_id, category_id) VALUES (101, 9);
INSERT INTO product_categories (product_id, category_id) VALUES (101, 2);
INSERT INTO product_categories (product_id, category_id) VALUES (101, 15);
INSERT INTO product_suppliers (product_id, supplier_id, is_available) VALUES (101, 6, 0);
INSERT INTO products (product_id, category_id, product_name, description, price, stock_quantity, reorder_level, min_players, max_players, min_age, play_time, is_active, sku, arabic_name, brand_id, subcategory, short_description, gameplay_instructions, difficulty, game_language, market_price, market_discount, source_url, source_note, researched_at, data_origin, approval_status) VALUES (102, 1, 'Catan', 'Gather and trade resources to build settlements on a changing island map.', 2495.00, 0, 5, 3, 4, NULL, 90, 1, 'PLAY-CATAN-5A30976A', NULL, NULL, 'Strategy Games', 'Gather and trade resources to build settlements on a changing island map.', NULL, NULL, 'Arabic / English', 2495.00, NULL, 'https://www.hobbycorneregypt.com/products/catan-ar-en-3-4-players', 'Egyptian/official listing observed; not Playroom inventory. Bilingual base-game edition. market_availability: Out of stock', CURDATE(), 'MARKET_VERIFIED', 'APPROVED');
INSERT INTO product_categories (product_id, category_id) VALUES (102, 9);
INSERT INTO product_categories (product_id, category_id) VALUES (102, 1);
INSERT INTO product_suppliers (product_id, supplier_id, is_available) VALUES (102, 6, 0);
INSERT INTO products (product_id, category_id, product_name, description, price, stock_quantity, reorder_level, min_players, max_players, min_age, play_time, is_active, sku, arabic_name, brand_id, subcategory, short_description, gameplay_instructions, difficulty, game_language, market_price, market_discount, source_url, source_note, researched_at, data_origin, approval_status) VALUES (103, 1, 'Catan Seafarers', 'Build ships and explore islands in an expansion to Catan.', 2495.00, 0, 5, 3, 4, NULL, NULL, 1, 'PLAY-CATAN-SEAFARERS-AD505FCD', NULL, NULL, 'Strategy Games', 'Build ships and explore islands in an expansion to Catan.', NULL, NULL, 'Arabic / English', 2495.00, NULL, 'https://www.hobbycorneregypt.com/products/catan-seafarers-ar-en-3-4-players', 'Egyptian/official listing observed; not Playroom inventory. Requires European-version Catan base game, not standalone. market_availability: Out of stock', CURDATE(), 'MARKET_VERIFIED', 'APPROVED');
INSERT INTO product_categories (product_id, category_id) VALUES (103, 9);
INSERT INTO product_categories (product_id, category_id) VALUES (103, 1);
INSERT INTO product_suppliers (product_id, supplier_id, is_available) VALUES (103, 6, 0);
INSERT INTO brands (brand_id, brand_name) VALUES (59, 'Days of Wonder');
INSERT INTO products (product_id, category_id, product_name, description, price, stock_quantity, reorder_level, min_players, max_players, min_age, play_time, is_active, sku, arabic_name, brand_id, subcategory, short_description, gameplay_instructions, difficulty, game_language, market_price, market_discount, source_url, source_note, researched_at, data_origin, approval_status) VALUES (104, 1, 'Ticket to Ride', 'Collect train cards to claim routes across North America and complete destination tickets.', 4765.00, 0, 5, 2, 5, 8, 60, 1, 'PLAY-TICKET-TO-RIDE-C1150593', NULL, 59, 'Strategy Games', 'Collect train cards to claim routes across North America and complete destination tickets.', NULL, NULL, 'English', 4765.00, NULL, 'https://www.hobbycorneregypt.com/products/ticket-to-ride-english', 'Egyptian/official listing observed; not Playroom inventory. North America English edition.', CURDATE(), 'MARKET_VERIFIED', 'APPROVED');
INSERT INTO product_categories (product_id, category_id) VALUES (104, 9);
INSERT INTO product_categories (product_id, category_id) VALUES (104, 1);
INSERT INTO product_categories (product_id, category_id) VALUES (104, 15);
INSERT INTO product_suppliers (product_id, supplier_id, is_available) VALUES (104, 6, 0);
INSERT INTO products (product_id, category_id, product_name, description, price, stock_quantity, reorder_level, min_players, max_players, min_age, play_time, is_active, sku, arabic_name, brand_id, subcategory, short_description, gameplay_instructions, difficulty, game_language, market_price, market_discount, source_url, source_note, researched_at, data_origin, approval_status) VALUES (105, 1, 'Splendor', 'Collect gems, buy developments and attract noble patrons to gain prestige.', 3330.00, 0, 5, 2, 4, 10, 45, 1, 'PLAY-SPLENDOR-C3C0EDD8', NULL, NULL, 'Strategy Games', 'Collect gems, buy developments and attract noble patrons to gain prestige.', NULL, NULL, NULL, 3330.00, NULL, 'https://www.hobbycorneregypt.com/products/splendor', 'Egyptian/official listing observed; not Playroom inventory.', CURDATE(), 'MARKET_VERIFIED', 'APPROVED');
INSERT INTO product_categories (product_id, category_id) VALUES (105, 9);
INSERT INTO product_categories (product_id, category_id) VALUES (105, 1);
INSERT INTO product_categories (product_id, category_id) VALUES (105, 15);
INSERT INTO product_suppliers (product_id, supplier_id, is_available) VALUES (105, 6, 0);
INSERT INTO brands (brand_id, brand_name) VALUES (60, 'Stonemaier Games');
INSERT INTO products (product_id, category_id, product_name, description, price, stock_quantity, reorder_level, min_players, max_players, min_age, play_time, is_active, sku, arabic_name, brand_id, subcategory, short_description, gameplay_instructions, difficulty, game_language, market_price, market_discount, source_url, source_note, researched_at, data_origin, approval_status) VALUES (106, 1, 'Wingspan', 'Build an engine by collecting and playing bird cards.', 4985.00, 0, 5, 1, 5, 10, 70, 1, 'PLAY-WINGSPAN-7E3E1D2C', NULL, 60, 'Strategy Games', 'Build an engine by collecting and playing bird cards.', NULL, 'Medium', NULL, 4985.00, NULL, 'https://www.hobbycorneregypt.com/products/wingspan', 'Egyptian/official listing observed; not Playroom inventory. Source lists 40–70 minutes; duration field uses maximum, complexity 2.45/5.', CURDATE(), 'MARKET_VERIFIED', 'APPROVED');
INSERT INTO product_categories (product_id, category_id) VALUES (106, 9);
INSERT INTO product_categories (product_id, category_id) VALUES (106, 1);
INSERT INTO product_categories (product_id, category_id) VALUES (106, 15);
INSERT INTO product_suppliers (product_id, supplier_id, is_available) VALUES (106, 6, 0);
INSERT INTO brands (brand_id, brand_name) VALUES (61, 'Repos Production');
INSERT INTO products (product_id, category_id, product_name, description, price, stock_quantity, reorder_level, min_players, max_players, min_age, play_time, is_active, sku, arabic_name, brand_id, subcategory, short_description, gameplay_instructions, difficulty, game_language, market_price, market_discount, source_url, source_note, researched_at, data_origin, approval_status) VALUES (107, 1, '7 Wonders', 'Draft cards across three ages to develop an ancient city and improve your wonder.', 4385.00, 0, 5, 3, 7, 10, 30, 1, 'PLAY-7-WONDERS-F4E960B7', NULL, 61, 'Strategy Games', 'Draft cards across three ages to develop an ancient city and improve your wonder.', NULL, NULL, NULL, 4385.00, NULL, 'https://www.hobbycorneregypt.com/products/7-wonders-new-ed', 'Egyptian/official listing observed; not Playroom inventory. New edition. Source complexity 2.20/5.', CURDATE(), 'MARKET_VERIFIED', 'APPROVED');
INSERT INTO product_categories (product_id, category_id) VALUES (107, 9);
INSERT INTO product_categories (product_id, category_id) VALUES (107, 1);
INSERT INTO product_suppliers (product_id, supplier_id, is_available) VALUES (107, 6, 0);
INSERT INTO products (product_id, category_id, product_name, description, price, stock_quantity, reorder_level, min_players, max_players, min_age, play_time, is_active, sku, arabic_name, brand_id, subcategory, short_description, gameplay_instructions, difficulty, game_language, market_price, market_discount, source_url, source_note, researched_at, data_origin, approval_status) VALUES (108, 1, '7 Wonders Duel', 'Two rivals select cards across three ages to develop their civilization and build wonders.', 2235.00, 0, 5, 2, 2, 10, 30, 1, 'PLAY-7-WONDERS-DUEL-BFE214DE', NULL, 61, 'Strategy Games', 'Two rivals select cards across three ages to develop their civilization and build wonders.', NULL, NULL, NULL, 2235.00, NULL, 'https://www.hobbycorneregypt.com/products/7-wonders-duel', 'Egyptian/official listing observed; not Playroom inventory. market_availability: Out of stock', CURDATE(), 'MARKET_VERIFIED', 'APPROVED');
INSERT INTO product_categories (product_id, category_id) VALUES (108, 9);
INSERT INTO product_categories (product_id, category_id) VALUES (108, 1);
INSERT INTO product_categories (product_id, category_id) VALUES (108, 15);
INSERT INTO product_suppliers (product_id, supplier_id, is_available) VALUES (108, 6, 0);
INSERT INTO brands (brand_id, brand_name) VALUES (63, 'Z-Man Games');
INSERT INTO products (product_id, category_id, product_name, description, price, stock_quantity, reorder_level, min_players, max_players, min_age, play_time, is_active, sku, arabic_name, brand_id, subcategory, short_description, gameplay_instructions, difficulty, game_language, market_price, market_discount, source_url, source_note, researched_at, data_origin, approval_status) VALUES (109, 1, 'Carcassonne', 'Create a medieval landscape by strategically placing tiles and meeples.', 1745.00, 0, 5, 2, 5, 7, 45, 1, 'PLAY-CARCASSONNE-F582E865', NULL, 63, 'Strategy Games', 'Create a medieval landscape by strategically placing tiles and meeples.', NULL, NULL, 'Arabic / English', 1745.00, NULL, 'https://www.hobbycorneregypt.com/products/carcassonne-ar-en', 'Egyptian/official listing observed; not Playroom inventory. Includes Lords and River mini-expansions. market_availability: Out of stock', CURDATE(), 'MARKET_VERIFIED', 'APPROVED');
INSERT INTO product_categories (product_id, category_id) VALUES (109, 9);
INSERT INTO product_categories (product_id, category_id) VALUES (109, 1);
INSERT INTO product_categories (product_id, category_id) VALUES (109, 15);
INSERT INTO product_suppliers (product_id, supplier_id, is_available) VALUES (109, 6, 0);
INSERT INTO products (product_id, category_id, product_name, description, price, stock_quantity, reorder_level, min_players, max_players, min_age, play_time, is_active, sku, arabic_name, brand_id, subcategory, short_description, gameplay_instructions, difficulty, game_language, market_price, market_discount, source_url, source_note, researched_at, data_origin, approval_status) VALUES (110, 1, 'Pandemic', 'Work cooperatively to treat outbreaks and discover cures for four diseases.', 3775.00, 0, 5, 2, 4, 8, 45, 1, 'PLAY-PANDEMIC-A94A011D', NULL, 63, 'Strategy Games', 'Work cooperatively to treat outbreaks and discover cures for four diseases.', NULL, NULL, NULL, 3775.00, NULL, 'https://www.hobbycorneregypt.com/products/pandemic', 'Egyptian/official listing observed; not Playroom inventory.', CURDATE(), 'MARKET_VERIFIED', 'APPROVED');
INSERT INTO product_categories (product_id, category_id) VALUES (110, 9);
INSERT INTO product_categories (product_id, category_id) VALUES (110, 1);
INSERT INTO product_categories (product_id, category_id) VALUES (110, 15);
INSERT INTO product_suppliers (product_id, supplier_id, is_available) VALUES (110, 6, 0);
INSERT INTO brands (brand_id, brand_name) VALUES (65, 'Zygomatic');
INSERT INTO products (product_id, category_id, product_name, description, price, stock_quantity, reorder_level, min_players, max_players, min_age, play_time, is_active, sku, arabic_name, brand_id, subcategory, short_description, gameplay_instructions, difficulty, game_language, market_price, market_discount, source_url, source_note, researched_at, data_origin, approval_status) VALUES (111, 1, 'Abalone', 'Push opposing marbles off the board with carefully positioned groups of your own marbles.', 2365.00, 0, 5, 2, 2, 7, 20, 1, 'PLAY-ABALONE-4BD86464', NULL, 65, 'Strategy Games', 'Push opposing marbles off the board with carefully positioned groups of your own marbles.', NULL, NULL, NULL, 2365.00, NULL, 'https://www.hobbycorneregypt.com/products/abalone', 'Egyptian/official listing observed; not Playroom inventory. Base game for two teams; additional sets required for variants. market_availability: Out of stock', CURDATE(), 'MARKET_VERIFIED', 'APPROVED');
INSERT INTO product_categories (product_id, category_id) VALUES (111, 9);
INSERT INTO product_categories (product_id, category_id) VALUES (111, 1);
INSERT INTO product_categories (product_id, category_id) VALUES (111, 15);
INSERT INTO product_suppliers (product_id, supplier_id, is_available) VALUES (111, 6, 0);
INSERT INTO brands (brand_id, brand_name) VALUES (66, 'Red Raven');
INSERT INTO products (product_id, category_id, product_name, description, price, stock_quantity, reorder_level, min_players, max_players, min_age, play_time, is_active, sku, arabic_name, brand_id, subcategory, short_description, gameplay_instructions, difficulty, game_language, market_price, market_discount, source_url, source_note, researched_at, data_origin, approval_status) VALUES (112, 1, 'Above and Below', 'Build a village and explore underground stories and encounters.', 4385.00, 0, 5, 2, 4, 13, 90, 1, 'PLAY-ABOVE-AND-BELOW-EF6BACEE', NULL, 66, 'Strategy Games', 'Build a village and explore underground stories and encounters.', NULL, NULL, NULL, 4385.00, NULL, 'https://www.hobbycorneregypt.com/products/above-and-below', 'Egyptian/official listing observed; not Playroom inventory. Source complexity 2.52/5.', CURDATE(), 'MARKET_VERIFIED', 'APPROVED');
INSERT INTO product_categories (product_id, category_id) VALUES (112, 9);
INSERT INTO product_categories (product_id, category_id) VALUES (112, 1);
INSERT INTO product_categories (product_id, category_id) VALUES (112, 15);
INSERT INTO product_suppliers (product_id, supplier_id, is_available) VALUES (112, 6, 0);
INSERT INTO products (product_id, category_id, product_name, description, price, stock_quantity, reorder_level, min_players, max_players, min_age, play_time, is_active, sku, arabic_name, brand_id, subcategory, short_description, gameplay_instructions, difficulty, game_language, market_price, market_discount, source_url, source_note, researched_at, data_origin, approval_status) VALUES (113, 1, 'Atlantis Exodus', 'Rescue citizens and knowledge from Atlantis before a catastrophic downfall.', 5465.00, 0, 5, 1, 4, NULL, 90, 1, 'PLAY-ATLANTIS-EXODUS-B65DFB41', NULL, NULL, 'Strategy Games', 'Rescue citizens and knowledge from Atlantis before a catastrophic downfall.', NULL, NULL, NULL, 5465.00, NULL, 'https://capstone-games.com/products/atlantis-exodus', 'Egyptian/official listing observed; not Playroom inventory. Official publisher page confirms players and duration; Egyptian store collection lists EGP 5,465. price_source_url: https://www.hobbycorneregypt.com/collections/board-games?page=2', CURDATE(), 'MARKET_VERIFIED', 'APPROVED');
INSERT INTO product_categories (product_id, category_id) VALUES (113, 9);
INSERT INTO product_categories (product_id, category_id) VALUES (113, 1);
INSERT INTO product_categories (product_id, category_id) VALUES (113, 15);
INSERT INTO product_suppliers (product_id, supplier_id, is_available) VALUES (113, 6, 0);
INSERT INTO brands (brand_id, brand_name) VALUES (67, 'Starling Games');
INSERT INTO products (product_id, category_id, product_name, description, price, stock_quantity, reorder_level, min_players, max_players, min_age, play_time, is_active, sku, arabic_name, brand_id, subcategory, short_description, gameplay_instructions, difficulty, game_language, market_price, market_discount, source_url, source_note, researched_at, data_origin, approval_status) VALUES (114, 1, 'A War of Whispers', 'Secret societies deploy agents to influence rival empires and score from concealed loyalties.', 3975.00, 0, 5, 2, 4, NULL, NULL, 1, 'PLAY-A-WAR-OF-WHISPERS-CCE22535', NULL, 67, 'Strategy Games', 'Secret societies deploy agents to influence rival empires and score from concealed loyalties.', NULL, NULL, NULL, 3975.00, NULL, 'https://www.hobbycorneregypt.com/products/a-war-of-whispers-2nd-ed', 'Egyptian/official listing observed; not Playroom inventory. Second edition. market_availability: Out of stock', CURDATE(), 'MARKET_VERIFIED', 'APPROVED');
INSERT INTO product_categories (product_id, category_id) VALUES (114, 9);
INSERT INTO product_categories (product_id, category_id) VALUES (114, 1);
INSERT INTO product_categories (product_id, category_id) VALUES (114, 15);
INSERT INTO product_suppliers (product_id, supplier_id, is_available) VALUES (114, 6, 0);
INSERT INTO brands (brand_id, brand_name) VALUES (68, 'dV Giochi');
INSERT INTO products (product_id, category_id, product_name, description, price, stock_quantity, reorder_level, min_players, max_players, min_age, play_time, is_active, sku, arabic_name, brand_id, subcategory, short_description, gameplay_instructions, difficulty, game_language, market_price, market_discount, source_url, source_note, researched_at, data_origin, approval_status) VALUES (115, 1, '13 Clues', 'Use deductive clues to solve your individual mystery before the other investigators.', 2375.00, 0, 5, 2, 6, 8, NULL, 1, 'PLAY-13-CLUES-B8975C30', NULL, 68, 'Strategy Games', 'Use deductive clues to solve your individual mystery before the other investigators.', NULL, NULL, NULL, 2375.00, NULL, 'https://www.hobbycorneregypt.com/products/13-clues', 'Egyptian/official listing observed; not Playroom inventory. Exact product page linked from Hobby Corner catalog; price from collection listing.', CURDATE(), 'MARKET_VERIFIED', 'APPROVED');
INSERT INTO product_categories (product_id, category_id) VALUES (115, 9);
INSERT INTO product_categories (product_id, category_id) VALUES (115, 1);
INSERT INTO product_categories (product_id, category_id) VALUES (115, 15);
INSERT INTO product_suppliers (product_id, supplier_id, is_available) VALUES (115, 6, 0);
INSERT INTO products (product_id, category_id, product_name, description, price, stock_quantity, reorder_level, min_players, max_players, min_age, play_time, is_active, sku, arabic_name, brand_id, subcategory, short_description, gameplay_instructions, difficulty, game_language, market_price, market_discount, source_url, source_note, researched_at, data_origin, approval_status) VALUES (116, 1, 'Codenames Arabic', 'Team leaders give clues to reveal their team''s hidden words.', 1655.00, 0, 5, NULL, NULL, NULL, NULL, 1, 'PLAY-CODENAMES-ARABIC-F6F5C6C2', NULL, NULL, 'Strategy Games', 'Team leaders give clues to reveal their team''s hidden words.', NULL, NULL, 'Arabic', 1655.00, NULL, 'https://www.hobbycorneregypt.com/products/codenames-arabic', 'Egyptian/official listing observed; not Playroom inventory.', CURDATE(), 'MARKET_VERIFIED', 'APPROVED');
INSERT INTO product_categories (product_id, category_id) VALUES (116, 9);
INSERT INTO product_categories (product_id, category_id) VALUES (116, 1);
INSERT INTO product_suppliers (product_id, supplier_id, is_available) VALUES (116, 6, 0);
INSERT INTO brands (brand_id, brand_name) VALUES (69, 'Czech Games Edition');
INSERT INTO products (product_id, category_id, product_name, description, price, stock_quantity, reorder_level, min_players, max_players, min_age, play_time, is_active, sku, arabic_name, brand_id, subcategory, short_description, gameplay_instructions, difficulty, game_language, market_price, market_discount, source_url, source_note, researched_at, data_origin, approval_status) VALUES (117, 1, 'Codenames English', 'Competing spymasters give one-word clues to identify their team''s words without selecting the assassin.', 1985.00, 0, 5, NULL, NULL, 10, 15, 1, 'PLAY-CODENAMES-ENGLISH-32041A4E', NULL, 69, 'Strategy Games', 'Competing spymasters give one-word clues to identify their team''s words without selecting the assassin.', NULL, NULL, 'English', 1985.00, NULL, 'https://www.hobbycorneregypt.com/products/codenames-english', 'Egyptian/official listing observed; not Playroom inventory. Second edition.', CURDATE(), 'MARKET_VERIFIED', 'APPROVED');
INSERT INTO product_categories (product_id, category_id) VALUES (117, 9);
INSERT INTO product_categories (product_id, category_id) VALUES (117, 1);
INSERT INTO product_suppliers (product_id, supplier_id, is_available) VALUES (117, 6, 0);
INSERT INTO brands (brand_id, brand_name) VALUES (70, 'Libellud');
INSERT INTO products (product_id, category_id, product_name, description, price, stock_quantity, reorder_level, min_players, max_players, min_age, play_time, is_active, sku, arabic_name, brand_id, subcategory, short_description, gameplay_instructions, difficulty, game_language, market_price, market_discount, source_url, source_note, researched_at, data_origin, approval_status) VALUES (118, 1, 'Dixit', 'Use imaginative illustrations to tell a clue and vote on the image that matches it.', 2880.00, 0, 5, 3, 8, 8, 30, 1, 'PLAY-DIXIT-24F8A3D9', NULL, 70, 'Strategy Games', 'Use imaginative illustrations to tell a clue and vote on the image that matches it.', NULL, NULL, NULL, 2880.00, NULL, 'https://www.hobbycorneregypt.com/products/dixit-revised-ed', 'Egyptian/official listing observed; not Playroom inventory. Revised edition.', CURDATE(), 'MARKET_VERIFIED', 'APPROVED');
INSERT INTO product_categories (product_id, category_id) VALUES (118, 9);
INSERT INTO product_categories (product_id, category_id) VALUES (118, 1);
INSERT INTO product_suppliers (product_id, supplier_id, is_available) VALUES (118, 6, 0);
INSERT INTO brands (brand_id, brand_name) VALUES (71, 'Allplay');
INSERT INTO products (product_id, category_id, product_name, description, price, stock_quantity, reorder_level, min_players, max_players, min_age, play_time, is_active, sku, arabic_name, brand_id, subcategory, short_description, gameplay_instructions, difficulty, game_language, market_price, market_discount, source_url, source_note, researched_at, data_origin, approval_status) VALUES (119, 1, 'A Message from the Stars', 'Decode alien transmissions with deduction and communication, cooperatively or in teams.', 3275.00, 0, 5, 2, 8, 11, 45, 1, 'PLAY-A-MESSAGE-FROM-THE-STARS-1D02BD44', NULL, 71, 'Strategy Games', 'Decode alien transmissions with deduction and communication, cooperatively or in teams.', NULL, NULL, NULL, 3275.00, NULL, 'https://www.hobbycorneregypt.com/products/a-message-from-the-stars', 'Egyptian/official listing observed; not Playroom inventory. market_availability: Out of stock', CURDATE(), 'MARKET_VERIFIED', 'APPROVED');
INSERT INTO product_categories (product_id, category_id) VALUES (119, 9);
INSERT INTO product_categories (product_id, category_id) VALUES (119, 1);
INSERT INTO product_categories (product_id, category_id) VALUES (119, 15);
INSERT INTO product_suppliers (product_id, supplier_id, is_available) VALUES (119, 6, 0);
INSERT INTO products (product_id, category_id, product_name, description, price, stock_quantity, reorder_level, min_players, max_players, min_age, play_time, is_active, sku, arabic_name, brand_id, subcategory, short_description, gameplay_instructions, difficulty, game_language, market_price, market_discount, source_url, source_note, researched_at, data_origin, approval_status) VALUES (120, 14, 'Pengoloo', 'A penguin-themed color-matching and memory game.', 425.00, 0, 5, 2, 4, 4, 15, 1, 'PLAY-PENGOLOO-9D7E0F27', 'بينجولو', 31, 'Kids Games', 'A penguin-themed color-matching and memory game.', 'Roll colored dice, try to find matching eggs beneath penguins, and collect six penguins with their eggs to win.', NULL, NULL, 425.00, NULL, 'https://nilco-int.com/en/products/40-pengoloo', 'Egyptian/official listing observed; not Playroom inventory. Egyptian Nilco edition. Arabic name confirmed on Nilco Arabic page for identical SKU. EGP 425 was observed on the source; Games 2 Egypt listed another price (599 EGP). Retailer availability is not Playroom stock. source_sku: 6223007320931', CURDATE(), 'MARKET_VERIFIED', 'APPROVED');
INSERT INTO product_categories (product_id, category_id) VALUES (120, 2);
INSERT INTO product_categories (product_id, category_id) VALUES (120, 14);
INSERT INTO product_categories (product_id, category_id) VALUES (120, 15);
INSERT INTO product_suppliers (product_id, supplier_id, is_available) VALUES (120, 6, 0);
INSERT INTO products (product_id, category_id, product_name, description, price, stock_quantity, reorder_level, min_players, max_players, min_age, play_time, is_active, sku, arabic_name, brand_id, subcategory, short_description, gameplay_instructions, difficulty, game_language, market_price, market_discount, source_url, source_note, researched_at, data_origin, approval_status) VALUES (121, 14, 'Dr. Eureka', 'A speed-based laboratory challenge involving tubes and colorful balls.', 675.00, 0, 5, 2, 4, 6, 15, 1, 'PLAY-DR-EUREKA-C60C3636', 'دكتور يوريكا', 31, 'Kids Games', 'A speed-based laboratory challenge involving tubes and colorful balls.', 'Move colored balls from tube to tube to recreate the arrangement on a challenge card before your opponents, without touching the contents.', NULL, NULL, 675.00, NULL, 'https://nilco-int.com/en/products/39-dr-eureka', 'Egyptian/official listing observed; not Playroom inventory. Egyptian Nilco specification, not the US edition. Arabic name confirmed on same-SKU Arabic listing. Source snapshots differ in price (425 older; 675 recent). Retailer availability is not Playroom stock. source_sku: 6223007320986', CURDATE(), 'MARKET_VERIFIED', 'APPROVED');
INSERT INTO product_categories (product_id, category_id) VALUES (121, 2);
INSERT INTO product_categories (product_id, category_id) VALUES (121, 14);
INSERT INTO product_categories (product_id, category_id) VALUES (121, 15);
INSERT INTO product_suppliers (product_id, supplier_id, is_available) VALUES (121, 6, 0);
INSERT INTO products (product_id, category_id, product_name, description, price, stock_quantity, reorder_level, min_players, max_players, min_age, play_time, is_active, sku, arabic_name, brand_id, subcategory, short_description, gameplay_instructions, difficulty, game_language, market_price, market_discount, source_url, source_note, researched_at, data_origin, approval_status) VALUES (122, 14, 'Go Go Gelato', 'A dexterity race in which players assemble ice cream orders from colored scoops.', 675.00, 0, 5, 2, 4, 6, 30, 1, 'PLAY-GO-GO-GELATO-029EFFC5', NULL, 31, 'Kids Games', 'A dexterity race in which players assemble ice cream orders from colored scoops.', 'Move scoops between cones without touching or dropping them; match the order on the challenge card first.', NULL, NULL, 675.00, NULL, 'https://nilco-int.com/en/products/119-go-go-gelato', 'Egyptian/official listing observed; not Playroom inventory. Nilco regular price observed. A separate promotional snapshot was 472.50 EGP; no live discount assumed. Retailer availability is not Playroom stock. source_sku: 6223007320955', CURDATE(), 'MARKET_VERIFIED', 'APPROVED');
INSERT INTO product_categories (product_id, category_id) VALUES (122, 2);
INSERT INTO product_categories (product_id, category_id) VALUES (122, 14);
INSERT INTO product_categories (product_id, category_id) VALUES (122, 15);
INSERT INTO product_suppliers (product_id, supplier_id, is_available) VALUES (122, 6, 0);
INSERT INTO products (product_id, category_id, product_name, description, price, stock_quantity, reorder_level, min_players, max_players, min_age, play_time, is_active, sku, arabic_name, brand_id, subcategory, short_description, gameplay_instructions, difficulty, game_language, market_price, market_discount, source_url, source_note, researched_at, data_origin, approval_status) VALUES (123, 14, 'Cupcake Academy', 'A cooperative challenge in which pastry chefs arrange cupcake cups to solve assignments.', 675.00, 0, 5, 2, 4, 8, 10, 1, 'PLAY-CUPCAKE-ACADEMY-A87C0E56', 'كب كيك أكاديمي', 31, 'Kids Games', 'A cooperative challenge in which pastry chefs arrange cupcake cups to solve assignments.', 'Work together to organize the cups according to each assignment card before time runs out.', NULL, NULL, 675.00, NULL, 'https://nilco-int.com/en/products/38-cupcake-academy', 'Egyptian/official listing observed; not Playroom inventory. Regular Nilco list price 675 EGP; observed promotional snapshot 472.50 EGP. No live discount assumed. Same-SKU Arabic name verified. Retailer availability is not Playroom stock. source_sku: 6223007320993', CURDATE(), 'MARKET_VERIFIED', 'APPROVED');
INSERT INTO product_categories (product_id, category_id) VALUES (123, 2);
INSERT INTO product_categories (product_id, category_id) VALUES (123, 14);
INSERT INTO product_categories (product_id, category_id) VALUES (123, 15);
INSERT INTO product_suppliers (product_id, supplier_id, is_available) VALUES (123, 6, 0);
INSERT INTO products (product_id, category_id, product_name, description, price, stock_quantity, reorder_level, min_players, max_players, min_age, play_time, is_active, sku, arabic_name, brand_id, subcategory, short_description, gameplay_instructions, difficulty, game_language, market_price, market_discount, source_url, source_note, researched_at, data_origin, approval_status) VALUES (124, 14, 'Rings Up', 'A dexterity game challenging players to stack colored rings in the correct sequence.', 575.00, 0, 5, 2, 6, 6, 10, 1, 'PLAY-RINGS-UP-8B49AFBA', 'رينجز أب', 31, 'Kids Games', 'A dexterity game challenging players to stack colored rings in the correct sequence.', 'Reveal a challenge card and race to arrange the rings on a thumb in its indicated order. Win seven challenges to win.', NULL, NULL, 575.00, NULL, 'https://nilco-int.com/en/products/43-rings-up', 'Egyptian/official listing observed; not Playroom inventory. Regular list price observed; a separate promotion displayed 402.50 EGP. Arabic name sourced by SKU. Retailer availability is not Playroom stock. source_sku: 6223007321006', CURDATE(), 'MARKET_VERIFIED', 'APPROVED');
INSERT INTO product_categories (product_id, category_id) VALUES (124, 2);
INSERT INTO product_categories (product_id, category_id) VALUES (124, 14);
INSERT INTO product_categories (product_id, category_id) VALUES (124, 15);
INSERT INTO product_suppliers (product_id, supplier_id, is_available) VALUES (124, 6, 0);
INSERT INTO products (product_id, category_id, product_name, description, price, stock_quantity, reorder_level, min_players, max_players, min_age, play_time, is_active, sku, arabic_name, brand_id, subcategory, short_description, gameplay_instructions, difficulty, game_language, market_price, market_discount, source_url, source_note, researched_at, data_origin, approval_status) VALUES (125, 14, 'Spin Circus', 'A circus-themed race that combines luck, movement and playful performance.', 725.00, 0, 5, 2, 4, 5, 10, 1, 'PLAY-SPIN-CIRCUS-FD87CF8D', 'اسبين سيركل', 31, 'Kids Games', 'A circus-themed race that combines luck, movement and playful performance.', 'Roll to choose an acrobat, spin the wheel to move your artist, and perform the action on the space reached.', NULL, NULL, 725.00, NULL, 'https://nilco-int.com/en/products/173-spin-circus', 'Egyptian/official listing observed; not Playroom inventory. Recent product page specifies 2–4 players and 5+; category summary lists 4+ and an older product snapshot says 2–5 players. Product page values used, verification against package advised. Recent regular price 725 EGP; promotional snapshot 507.50 EGP. Arabic name sourced from Nilco Arabic listing by matching SKU. source_sku: 6223007321570', CURDATE(), 'MARKET_VERIFIED', 'APPROVED');
INSERT INTO product_categories (product_id, category_id) VALUES (125, 2);
INSERT INTO product_categories (product_id, category_id) VALUES (125, 14);
INSERT INTO product_categories (product_id, category_id) VALUES (125, 15);
INSERT INTO product_suppliers (product_id, supplier_id, is_available) VALUES (125, 6, 0);
INSERT INTO products (product_id, category_id, product_name, description, price, stock_quantity, reorder_level, min_players, max_players, min_age, play_time, is_active, sku, arabic_name, brand_id, subcategory, short_description, gameplay_instructions, difficulty, game_language, market_price, market_discount, source_url, source_note, researched_at, data_origin, approval_status) VALUES (126, 14, 'Fish Club', 'A two-player aquarium placement game where rival fish families compete to group their pieces.', 575.00, 0, 5, 2, 2, 6, 5, 1, 'PLAY-FISH-CLUB-2A5ABCE8', 'فيش كلوب', 31, 'Kids Games', 'A two-player aquarium placement game where rival fish families compete to group their pieces.', 'Choose a piece and drop it into the aquarium. Form a connected group of five fish in your color before the other player.', NULL, NULL, 575.00, NULL, 'https://nilco-int.com/index.php/en/products/168-fish-club', 'Egyptian/official listing observed; not Playroom inventory. Regular list price observed; 402.50 EGP was also displayed in a promotion. Product-page age 6+ conflicts with category-summary 5+. Arabic name and product values cross-checked by identical SKU. Retailer availability is not Playroom stock. source_sku: 6223007321587', CURDATE(), 'MARKET_VERIFIED', 'APPROVED');
INSERT INTO product_categories (product_id, category_id) VALUES (126, 2);
INSERT INTO product_categories (product_id, category_id) VALUES (126, 14);
INSERT INTO product_categories (product_id, category_id) VALUES (126, 15);
INSERT INTO product_suppliers (product_id, supplier_id, is_available) VALUES (126, 6, 0);
INSERT INTO products (product_id, category_id, product_name, description, price, stock_quantity, reorder_level, min_players, max_players, min_age, play_time, is_active, sku, arabic_name, brand_id, subcategory, short_description, gameplay_instructions, difficulty, game_language, market_price, market_discount, source_url, source_note, researched_at, data_origin, approval_status) VALUES (127, 14, 'Draw n Roll', 'A social drawing and deduction game using illustrated dice as clues.', 875.00, 0, 5, 3, 6, 9, 20, 1, 'PLAY-DRAW-N-ROLL-59D833A9', 'درو اند رول', 31, 'Kids Games', 'A social drawing and deduction game using illustrated dice as clues.', 'Take a theme card, draw six clues related to it, and try to identify the themes of the other players.', NULL, NULL, 875.00, NULL, 'https://nilco-int.com/index.php/en/products/166-draw-n-roll', 'Egyptian/official listing observed; not Playroom inventory. Product page gives 9+ while newer category summary gives 7+. Product-page specification retained pending physical box verification. List price 875 EGP; separate promotional snapshot 612.50 EGP. Arabic name confirmed. source_sku: 6223007321518', CURDATE(), 'MARKET_VERIFIED', 'APPROVED');
INSERT INTO product_categories (product_id, category_id) VALUES (127, 2);
INSERT INTO product_categories (product_id, category_id) VALUES (127, 14);
INSERT INTO product_suppliers (product_id, supplier_id, is_available) VALUES (127, 6, 0);
INSERT INTO brands (brand_id, brand_name) VALUES (80, 'Gibo');
INSERT INTO products (product_id, category_id, product_name, description, price, stock_quantity, reorder_level, min_players, max_players, min_age, play_time, is_active, sku, arabic_name, brand_id, subcategory, short_description, gameplay_instructions, difficulty, game_language, market_price, market_discount, source_url, source_note, researched_at, data_origin, approval_status) VALUES (128, 14, 'Which Belongs Where', 'An educational matching puzzle teaching children to associate objects or animals with relevant places.', 219.00, 0, 5, 1, 4, 4, 10, 1, 'PLAY-WHICH-BELONGS-WHERE-91BA5E70', 'تعلم اماكن الاشياء', 80, 'Kids Games', 'An educational matching puzzle teaching children to associate objects or animals with relevant places.', 'Match the subject to its natural or familiar location, such as an animal to its habitat.', NULL, NULL, 219.00, NULL, 'https://nilco-int.com/en/products/164-which-belongs-where', 'Egyptian/official listing observed; not Playroom inventory. Source age range 4–8. Arabic name confirmed on same-SKU listing. Retailer availability is not Playroom stock. source_sku: 6223007321341', CURDATE(), 'MARKET_VERIFIED', 'APPROVED');
INSERT INTO product_categories (product_id, category_id) VALUES (128, 7);
INSERT INTO product_categories (product_id, category_id) VALUES (128, 2);
INSERT INTO product_categories (product_id, category_id) VALUES (128, 14);
INSERT INTO product_categories (product_id, category_id) VALUES (128, 15);
INSERT INTO product_suppliers (product_id, supplier_id, is_available) VALUES (128, 6, 0);
INSERT INTO products (product_id, category_id, product_name, description, price, stock_quantity, reorder_level, min_players, max_players, min_age, play_time, is_active, sku, arabic_name, brand_id, subcategory, short_description, gameplay_instructions, difficulty, game_language, market_price, market_discount, source_url, source_note, researched_at, data_origin, approval_status) VALUES (129, 14, 'Play With Time', 'An educational puzzle introducing time concepts through children''s everyday activities.', 219.00, 0, 5, NULL, NULL, 5, 10, 1, 'PLAY-PLAY-WITH-TIME-F820F815', 'تعليم الساعة', 80, 'Kids Games', 'An educational puzzle introducing time concepts through children''s everyday activities.', 'Put routine events into sequence and relate each activity to the time at which it happens.', NULL, NULL, 219.00, NULL, 'https://nilco-int.com/en/products/69-play-with-time', 'Egyptian/official listing observed; not Playroom inventory. Source age range 5–8. Listed player range is invalid (5 TO 2), so both player values remain unverified. Regular price 219 EGP; another promotional snapshot was 109.50 EGP. Arabic name confirmed by identical SKU. source_sku: 6223007320375', CURDATE(), 'MARKET_VERIFIED', 'APPROVED');
INSERT INTO product_categories (product_id, category_id) VALUES (129, 7);
INSERT INTO product_categories (product_id, category_id) VALUES (129, 2);
INSERT INTO product_categories (product_id, category_id) VALUES (129, 14);
INSERT INTO product_suppliers (product_id, supplier_id, is_available) VALUES (129, 6, 0);
INSERT INTO products (product_id, category_id, product_name, description, price, stock_quantity, reorder_level, min_players, max_players, min_age, play_time, is_active, sku, arabic_name, brand_id, subcategory, short_description, gameplay_instructions, difficulty, game_language, market_price, market_discount, source_url, source_note, researched_at, data_origin, approval_status) VALUES (130, 14, 'Disney Memory Game', 'The Stitch edition of Disney''s pair-matching memory card game.', 175.00, 0, 5, 2, 4, 3, NULL, 1, 'PLAY-DISNEY-MEMORY-GAME-5555FB52', 'ديزني ميموري جيم إستيتش', 48, 'Kids Games', 'The Stitch edition of Disney''s pair-matching memory card game.', 'Shuffle and lay the cards face down, turn over two per turn, keep matching pairs, and count pairs when all have been found.', NULL, NULL, 175.00, NULL, 'https://nilco-int.com/en/products/334-disney-memory-game-stitch', 'Egyptian/official listing observed; not Playroom inventory. Broad requested name matched to exact Disney Memory game Stitch edition. Product page gives age 3+, category summary 4+; product-page value used. Duration not stated. Arabic name cross-checked by SKU. source_sku: 6223007323963', CURDATE(), 'MARKET_VERIFIED', 'APPROVED');
INSERT INTO product_categories (product_id, category_id) VALUES (130, 2);
INSERT INTO product_categories (product_id, category_id) VALUES (130, 14);
INSERT INTO product_categories (product_id, category_id) VALUES (130, 15);
INSERT INTO product_suppliers (product_id, supplier_id, is_available) VALUES (130, 6, 0);
INSERT INTO products (product_id, category_id, product_name, description, price, stock_quantity, reorder_level, min_players, max_players, min_age, play_time, is_active, sku, arabic_name, brand_id, subcategory, short_description, gameplay_instructions, difficulty, game_language, market_price, market_discount, source_url, source_note, researched_at, data_origin, approval_status) VALUES (131, 14, 'Disney Stitch Bingo', 'A Disney Stitch picture bingo game for children and families.', 350.00, 0, 5, 2, 6, 3, 15, 1, 'PLAY-DISNEY-STITCH-BINGO-B1E13420', 'بينجو ديزني ستيتش', 48, 'Kids Games', 'A Disney Stitch picture bingo game for children and families.', 'One player calls pictures; everyone marks matching icons on their board. Complete the agreed pattern first and verify it.', NULL, NULL, 350.00, NULL, 'https://nilco-int.com/en/products/330-bingo-disney-stitch', 'Egyptian/official listing observed; not Playroom inventory. Regular English listing 350 EGP. Earlier Arabic promotional snapshot 245 EGP; no live discount assumed. Arabic name confirmed on same-SKU listing. source_sku: 6223007324113', CURDATE(), 'MARKET_VERIFIED', 'APPROVED');
INSERT INTO product_categories (product_id, category_id) VALUES (131, 2);
INSERT INTO product_categories (product_id, category_id) VALUES (131, 14);
INSERT INTO product_categories (product_id, category_id) VALUES (131, 15);
INSERT INTO product_suppliers (product_id, supplier_id, is_available) VALUES (131, 6, 0);
INSERT INTO products (product_id, category_id, product_name, description, price, stock_quantity, reorder_level, min_players, max_players, min_age, play_time, is_active, sku, arabic_name, brand_id, subcategory, short_description, gameplay_instructions, difficulty, game_language, market_price, market_discount, source_url, source_note, researched_at, data_origin, approval_status) VALUES (132, 14, 'Disney Ludo', 'The Disney Mickey and Friends edition of Ludo.', 265.00, 0, 5, 2, 4, 6, 15, 1, 'PLAY-DISNEY-LUDO-4BBF3FFD', 'ديزني ليدو ميكي', 48, 'Kids Games', 'The Disney Mickey and Friends edition of Ludo.', 'Roll the die to bring tokens onto the board, move along the track, capture opposing pieces when permitted, and get all four tokens home first.', NULL, NULL, 265.00, NULL, 'https://nilco-int.com/en/products/201-disney-ludo-mickey-and-friends', 'Egyptian/official listing observed; not Playroom inventory. Broad requested name matched to exact Disney Ludo Mickey and Friends edition. Regular price 265 EGP; another Arabic snapshot had promotion 132.50 EGP. Arabic name confirmed. source_sku: 6223007321969', CURDATE(), 'MARKET_VERIFIED', 'APPROVED');
INSERT INTO product_categories (product_id, category_id) VALUES (132, 2);
INSERT INTO product_categories (product_id, category_id) VALUES (132, 14);
INSERT INTO product_categories (product_id, category_id) VALUES (132, 15);
INSERT INTO product_suppliers (product_id, supplier_id, is_available) VALUES (132, 6, 0);
INSERT INTO products (product_id, category_id, product_name, description, price, stock_quantity, reorder_level, min_players, max_players, min_age, play_time, is_active, sku, arabic_name, brand_id, subcategory, short_description, gameplay_instructions, difficulty, game_language, market_price, market_discount, source_url, source_note, researched_at, data_origin, approval_status) VALUES (133, 14, 'Disney Tic Tac Trio', 'Disney Stitch-themed tic-tac-toe with alternative play modes.', 345.00, 0, 5, 2, 4, 3, 15, 1, 'PLAY-DISNEY-TIC-TAC-TRIO-8DB5A44F', 'ديزني تيك تاك تريو إستيتش', 48, 'Kids Games', 'Disney Stitch-themed tic-tac-toe with alternative play modes.', 'Choose a game mode, then take turns placing or moving tokens to form a row of three icons.', NULL, NULL, 345.00, NULL, 'https://nilco-int.com/en/products/332-disney-tic-tac-trio-stitch', 'Egyptian/official listing observed; not Playroom inventory. Exact source edition: Disney Tic Tac Trio Stitch. Product page gives age 3+, category summary 6+; source detail used. Arabic promotional snapshot showed 241.50 EGP; regular price 345 EGP. Arabic name confirmed. source_sku: 6223007323970', CURDATE(), 'MARKET_VERIFIED', 'APPROVED');
INSERT INTO product_categories (product_id, category_id) VALUES (133, 2);
INSERT INTO product_categories (product_id, category_id) VALUES (133, 14);
INSERT INTO product_categories (product_id, category_id) VALUES (133, 15);
INSERT INTO product_suppliers (product_id, supplier_id, is_available) VALUES (133, 6, 0);
INSERT INTO brands (brand_id, brand_name) VALUES (86, 'Exploding Kittens');
INSERT INTO products (product_id, category_id, product_name, description, price, stock_quantity, reorder_level, min_players, max_players, min_age, play_time, is_active, sku, arabic_name, brand_id, subcategory, short_description, gameplay_instructions, difficulty, game_language, market_price, market_discount, source_url, source_note, researched_at, data_origin, approval_status) VALUES (134, 14, 'A Game of Cat & Mouth', 'A head-to-head physical arcade-style game in which magnetic paw launchers flick balls through a cat-shaped barrier.', 3375.00, 0, 5, 2, 2, 7, 10, 1, 'PLAY-A-GAME-OF-CAT-MOUTH-7265DD06', NULL, 86, 'Kids Games', 'A head-to-head physical arcade-style game in which magnetic paw launchers flick balls through a cat-shaped barrier.', 'Open the game box as the playing arena, use each paw launcher to flick balls onto the opposite side, and score by clearing a complete color group from your side.', NULL, NULL, 3375.00, NULL, 'https://www.hobbycorneregypt.com/products/a-game-of-cat-mouth', 'Egyptian/official listing observed; not Playroom inventory. Egyptian retailer''s observed price EGP 3375. Retailer lists 10 min while publisher lists 20 min: retailer value used for local listing. Brand confirmed at https://www.explodingkittens.com/products/a-game-of-cat-mouth. No stock inference.', CURDATE(), 'MARKET_VERIFIED', 'APPROVED');
INSERT INTO product_categories (product_id, category_id) VALUES (134, 2);
INSERT INTO product_categories (product_id, category_id) VALUES (134, 14);
INSERT INTO product_categories (product_id, category_id) VALUES (134, 15);
INSERT INTO product_suppliers (product_id, supplier_id, is_available) VALUES (134, 6, 0);
INSERT INTO products (product_id, category_id, product_name, description, price, stock_quantity, reorder_level, min_players, max_players, min_age, play_time, is_active, sku, arabic_name, brand_id, subcategory, short_description, gameplay_instructions, difficulty, game_language, market_price, market_discount, source_url, source_note, researched_at, data_origin, approval_status) VALUES (135, 14, 'Gibo Educational Cards', 'Gibo educational flash cards for learning the Arabic alphabet.', 79.00, 0, 5, NULL, NULL, 3, NULL, 1, 'PLAY-GIBO-EDUCATIONAL-CARDS-2E45C79D', 'جيبو فلاش كارد تعلم الحروف الابجدية', 80, 'Kids Games', 'Gibo educational flash cards for learning the Arabic alphabet.', NULL, NULL, 'Arabic', 79.00, NULL, 'https://nilco-int.com/en/products/180-gibo-flash-card-learn-the-arabic-alphabet', 'Egyptian/official listing observed; not Playroom inventory. Broad requested name matched to exact Gibo Learn the Arabic Alphabet flash-card pack. Source age range 3–6; not a timed competitive game, player count/duration absent. Arabic name verified. Arabic and English listing snapshots disagree on retail availability; no stock inference. source_sku: 6223007321709', CURDATE(), 'MARKET_VERIFIED', 'APPROVED');
INSERT INTO product_categories (product_id, category_id) VALUES (135, 7);
INSERT INTO product_categories (product_id, category_id) VALUES (135, 2);
INSERT INTO product_categories (product_id, category_id) VALUES (135, 14);
INSERT INTO product_suppliers (product_id, supplier_id, is_available) VALUES (135, 6, 0);

-- Packaged, reviewed product photographs
UPDATE products SET image_path='market-49-3e10ed9f2c.jpg', source_note=CONCAT(COALESCE(source_note,''),' | Source photo: https://diwanegypt.com/wp-content/uploads/2026/07/6224002198600.jpg; photo listing: https://diwanegypt.com/product/eb3t-location-card-game/; local demonstration reference, republication rights unverified.') WHERE product_name='Eb3t Location' AND source_url='https://diwanegypt.com/product/eb3t-location-card-game/' AND data_origin='MARKET_VERIFIED' AND image_path IS NULL;
UPDATE products SET image_path='market-50-96af29e05c.jpg', source_note=CONCAT(COALESCE(source_note,''),' | Source photo: https://diwanegypt.com/wp-content/uploads/2026/07/6224002198648.jpg; photo listing: https://diwanegypt.com/product/elde7k-l-mamnoo3-card-game/; local demonstration reference, republication rights unverified.') WHERE product_name='El De7k El Mamnoo3' AND source_url='https://diwanegypt.com/product/elde7k-l-mamnoo3-card-game/' AND data_origin='MARKET_VERIFIED' AND image_path IS NULL;
UPDATE products SET image_path='market-51-2d1ffdbc2c.jpg', source_note=CONCAT(COALESCE(source_note,''),' | Source photo: https://diwanegypt.com/wp-content/uploads/2026/07/6224002198631.jpg; photo listing: https://diwanegypt.com/product/el-cinema2i-card-game/; local demonstration reference, republication rights unverified.') WHERE product_name='El Cinema2i' AND source_url='https://diwanegypt.com/product/el-cinema2i-card-game/' AND data_origin='MARKET_VERIFIED' AND image_path IS NULL;
UPDATE products SET image_path='market-52-4f8460d7bd.jpg', source_note=CONCAT(COALESCE(source_note,''),' | Source photo: https://diwanegypt.com/wp-content/uploads/2026/07/6224002198617.jpg; photo listing: https://diwanegypt.com/product/kelma-graphic-card-game/; local demonstration reference, republication rights unverified.') WHERE product_name='Kelma Graphic' AND source_url='https://diwanegypt.com/product/kelma-graphic-card-game/' AND data_origin='MARKET_VERIFIED' AND image_path IS NULL;
UPDATE products SET image_path='market-53-bb5adae70f.jpg', source_note=CONCAT(COALESCE(source_note,''),' | Source photo: https://diwanegypt.com/wp-content/uploads/2026/07/6224002198563.jpg; photo listing: https://diwanegypt.com/product/fy-el-markez-el-tani-card-game/; local demonstration reference, republication rights unverified.') WHERE product_name='Fy El Markaz El Tany' AND source_url='https://diwanegypt.com/product/fy-el-markez-el-tani-card-game/' AND data_origin='MARKET_VERIFIED' AND image_path IS NULL;
UPDATE products SET image_path='market-54-13a1a7921c.jpg', source_note=CONCAT(COALESCE(source_note,''),' | Source photo: https://diwanegypt.com/wp-content/uploads/2026/07/6224002198655.jpg; photo listing: https://diwanegypt.com/product/kelma-5atar-card-game/; local demonstration reference, republication rights unverified.') WHERE product_name='Kelma 5atar' AND source_url='https://diwanegypt.com/product/kelma-5atar-card-game/' AND data_origin='MARKET_VERIFIED' AND image_path IS NULL;
UPDATE products SET image_path='market-55-63cbe7deb0.jpg', source_note=CONCAT(COALESCE(source_note,''),' | Source photo: https://diwanegypt.com/wp-content/uploads/2026/07/6224002198570.jpg; photo listing: https://diwanegypt.com/product/3andleb-el-23da-card-game/; local demonstration reference, republication rights unverified.') WHERE product_name='3andleb El 23da' AND source_url='https://diwanegypt.com/product/3andleb-el-23da-card-game/' AND data_origin='MARKET_VERIFIED' AND image_path IS NULL;
UPDATE products SET image_path='market-56-2d3b71f61c.jpg', source_note=CONCAT(COALESCE(source_note,''),' | Source photo: https://diwanegypt.com/wp-content/uploads/2026/07/6224002198594.jpg; photo listing: https://diwanegypt.com/product/mn-el-alef-lel-ya2-card-game/; local demonstration reference, republication rights unverified.') WHERE product_name='Mn El Alef Lel Ya2' AND source_url='https://diwanegypt.com/product/mn-el-alef-lel-ya2-card-game/' AND data_origin='MARKET_VERIFIED' AND image_path IS NULL;
UPDATE products SET image_path='market-57-869aaecb90.jpg', source_note=CONCAT(COALESCE(source_note,''),' | Source photo: https://diwanegypt.com/wp-content/uploads/2026/07/6224002198587.jpg; photo listing: https://diwanegypt.com/product/kamelha-enta-card-game/; local demonstration reference, republication rights unverified.') WHERE product_name='Kamelha Enta' AND source_url='https://diwanegypt.com/product/kamelha-enta-card-game/' AND data_origin='MARKET_VERIFIED' AND image_path IS NULL;
UPDATE products SET image_path='market-58-1a01bec337.jpg', source_note=CONCAT(COALESCE(source_note,''),' | Source photo: https://diwanegypt.com/wp-content/uploads/2026/07/6224002198624.jpg; photo listing: https://diwanegypt.com/product/selselet-nogoom-card-game/; local demonstration reference, republication rights unverified.') WHERE product_name='Selselet Nogoom' AND source_url='https://diwanegypt.com/product/selselet-nogoom-card-game/' AND data_origin='MARKET_VERIFIED' AND image_path IS NULL;
UPDATE products SET image_path='market-59-ebe86430b2.jpg', source_note=CONCAT(COALESCE(source_note,''),' | Source photo: https://diwanegypt.com/wp-content/uploads/2024/07/6224002198211-1.jpg; photo listing: https://diwanegypt.com/product/system-card-game/; local demonstration reference, republication rights unverified.') WHERE product_name='System' AND source_url='https://diwanegypt.com/product/system-card-game/' AND data_origin='MARKET_VERIFIED' AND image_path IS NULL;
UPDATE products SET image_path='market-64-cc602b3670.webp', source_note=CONCAT(COALESCE(source_note,''),' | Source photo: https://nilcoint.fra1.cdn.digitaloceanspaces.com/catalog/products/241/4fe09789-79ff-4409-b233-7ab8ff89bf9a.webp; photo listing: https://nilco-int.com/en/products/241-bedoon-kalaam-magnetic; local demonstration reference, republication rights unverified.') WHERE product_name='Bedoon Kalam' AND source_url='https://nilco-int.com/en/products/241-bedoon-kalaam-magnetic' AND data_origin='MARKET_VERIFIED' AND image_path IS NULL;
UPDATE products SET image_path='market-66-a700ad59d4.webp', source_note=CONCAT(COALESCE(source_note,''),' | Source photo: https://nilcoint.fra1.cdn.digitaloceanspaces.com/catalog/products/94/12ae4a2b-c887-482c-90cc-a1793d26ab80.webp; photo listing: https://nilco-int.com/en/products/94-mafia; local demonstration reference, republication rights unverified.') WHERE product_name='Mafia' AND source_url='https://nilco-int.com/en/products/94-mafia' AND data_origin='MARKET_VERIFIED' AND image_path IS NULL;
UPDATE products SET image_path='market-68-060dc18079.png', source_note=CONCAT(COALESCE(source_note,''),' | Source photo: https://diwanegypt.com/wp-content/uploads/2025/01/6225000642072.png; photo listing: https://diwanegypt.com/product/shake-me-card-game/; local demonstration reference, republication rights unverified.') WHERE product_name='Shake Me' AND source_url='https://diwanegypt.com/product/shake-me-card-game/' AND data_origin='MARKET_VERIFIED' AND image_path IS NULL;
UPDATE products SET image_path='market-69-423079cec6.jpg', source_note=CONCAT(COALESCE(source_note,''),' | Source photo: https://diwanegypt.com/wp-content/uploads/2024/07/6224002198204-1.jpg; photo listing: https://diwanegypt.com/product/mn-ka2el-card-game/; local demonstration reference, republication rights unverified.') WHERE product_name='Mn Ka2el' AND source_url='https://diwanegypt.com/product/mn-ka2el-card-game/' AND data_origin='MARKET_VERIFIED' AND image_path IS NULL;
UPDATE products SET image_path='market-82-2a1c37819a.webp', source_note=CONCAT(COALESCE(source_note,''),' | Source photo: https://nilcoint.fra1.cdn.digitaloceanspaces.com/catalog/products/246/ca13aaf5-22d0-4439-aec6-bee246edf6da.webp; photo listing: https://nilco-int.com/en/products/246-plastic-box-phase-10; local demonstration reference, republication rights unverified.') WHERE product_name='Phase 10' AND source_url='https://nilco-int.com/en/products/246-plastic-box-phase-10' AND data_origin='MARKET_VERIFIED' AND image_path IS NULL;
UPDATE products SET image_path='market-84-4ae141488d.webp', source_note=CONCAT(COALESCE(source_note,''),' | Source photo: https://nilcoint.fra1.cdn.digitaloceanspaces.com/catalog/products/244/673ef767-4071-4549-a544-afe1b76d7ddb.webp; photo listing: https://nilco-int.com/en/products/244-plastic-box-deal-millionaire; local demonstration reference, republication rights unverified.') WHERE product_name='Deal Millionaire' AND source_url='https://nilco-int.com/en/products/244-plastic-box-deal-millionaire' AND data_origin='MARKET_VERIFIED' AND image_path IS NULL;
UPDATE products SET image_path='market-87-3f4277a3f5.webp', source_note=CONCAT(COALESCE(source_note,''),' | Source photo: https://nilcoint.fra1.cdn.digitaloceanspaces.com/catalog/products/31/aa9dcb7a-fef6-4a9c-989a-7668e377ba88.webp; photo listing: https://nilco-int.com/en/products/31-taco; local demonstration reference, republication rights unverified.') WHERE product_name='Taco Cat Goat Cheese Pizza' AND source_url='https://nilco-int.com/en/products/31-taco' AND data_origin='MARKET_VERIFIED' AND image_path IS NULL;
UPDATE products SET image_path='market-88-9f7082aebd.webp', source_note=CONCAT(COALESCE(source_note,''),' | Source photo: https://nilcoint.fra1.cdn.digitaloceanspaces.com/catalog/products/174/0386ae8f-4794-4455-9835-0715e7c7739c.webp; photo listing: https://nilco-int.com/en/products/174-taco-2; local demonstration reference, republication rights unverified.') WHERE product_name='Taco 2' AND source_url='https://nilco-int.com/en/products/174-taco-2' AND data_origin='MARKET_VERIFIED' AND image_path IS NULL;
UPDATE products SET image_path='market-94-3b6b3e9b64.webp', source_note=CONCAT(COALESCE(source_note,''),' | Source photo: https://nilcoint.fra1.cdn.digitaloceanspaces.com/catalog/products/169/b5977415-8f9f-47d7-a2d3-ded31550b86c.webp; photo listing: https://nilco-int.com/en/products/169-12-gangsters; local demonstration reference, republication rights unverified.') WHERE product_name='12 Gangsters' AND source_url='https://nilco-int.com/en/products/169-12-gangsters' AND data_origin='MARKET_VERIFIED' AND image_path IS NULL;
UPDATE products SET image_path='market-95-a7e9c35baf.webp', source_note=CONCAT(COALESCE(source_note,''),' | Source photo: https://nilcoint.fra1.cdn.digitaloceanspaces.com/catalog/products/172/552f7c97-9aaf-4595-9869-81bc6d8d43d0.webp; photo listing: https://nilco-int.com/en/products/172-oh-my-gold; local demonstration reference, republication rights unverified.') WHERE product_name='Oh My Gold' AND source_url='https://nilco-int.com/en/products/172-oh-my-gold' AND data_origin='MARKET_VERIFIED' AND image_path IS NULL;
UPDATE products SET image_path='market-96-67a94f21cd.webp', source_note=CONCAT(COALESCE(source_note,''),' | Source photo: https://nilcoint.fra1.cdn.digitaloceanspaces.com/catalog/products/175/7f4265b0-e254-48fb-a6bb-2b173c68d89c.webp; photo listing: https://nilco-int.com/en/products/175-uly-amp-polly; local demonstration reference, republication rights unverified.') WHERE product_name='Uly & Polly' AND source_url='https://nilco-int.com/en/products/175-uly-amp-polly' AND data_origin='MARKET_VERIFIED' AND image_path IS NULL;
UPDATE products SET image_path='market-97-031471786c.webp', source_note=CONCAT(COALESCE(source_note,''),' | Source photo: https://nilcoint.fra1.cdn.digitaloceanspaces.com/catalog/products/176/ba4be53d-129f-4be0-b6c1-0326d54c6dc7.webp; photo listing: https://nilco-int.com/en/products/176-bubble-stories; local demonstration reference, republication rights unverified.') WHERE product_name='Bubble Stories' AND source_url='https://nilco-int.com/en/products/176-bubble-stories' AND data_origin='MARKET_VERIFIED' AND image_path IS NULL;
UPDATE products SET image_path='market-98-b9ab7a72f5.webp', source_note=CONCAT(COALESCE(source_note,''),' | Source photo: https://nilcoint.fra1.cdn.digitaloceanspaces.com/catalog/products/167/fc2d88c4-d813-42f4-84b7-b8ccf18c282e.webp; photo listing: https://nilco-int.com/en/products/167-i-am-a-banana; local demonstration reference, republication rights unverified.') WHERE product_name='I Am a Banana' AND source_url='https://nilco-int.com/en/products/167-i-am-a-banana' AND data_origin='MARKET_VERIFIED' AND image_path IS NULL;
UPDATE products SET image_path='market-99-45b908bc38.webp', source_note=CONCAT(COALESCE(source_note,''),' | Source photo: https://nilcoint.fra1.cdn.digitaloceanspaces.com/catalog/products/171/01bb3df4-1bb3-4a9d-b114-9009b7bacd98.webp; photo listing: https://nilco-int.com/en/products/171-shut-up; local demonstration reference, republication rights unverified.') WHERE product_name='Shut Up!' AND source_url='https://nilco-int.com/en/products/171-shut-up' AND data_origin='MARKET_VERIFIED' AND image_path IS NULL;
UPDATE products SET image_path='market-100-8b4adace6f.webp', source_note=CONCAT(COALESCE(source_note,''),' | Source photo: https://nilcoint.fra1.cdn.digitaloceanspaces.com/catalog/products/170/5f6c675a-d10d-4453-a9e4-bb01a9bea4dc.webp; photo listing: https://nilco-int.com/en/products/170-shitty-questions; local demonstration reference, republication rights unverified.') WHERE product_name='Shitty Questions' AND source_url='https://nilco-int.com/en/products/170-shitty-questions' AND data_origin='MARKET_VERIFIED' AND image_path IS NULL;
UPDATE products SET image_path='market-101-0d7b3571f1.webp', source_note=CONCAT(COALESCE(source_note,''),' | Source photo: https://nilcoint.fra1.cdn.digitaloceanspaces.com/catalog/products/342/097d29e5-c882-433c-9aa2-9051261a588b.webp; photo listing: https://nilco-int.com/en/products/342-abtalks-official-card-game; local demonstration reference, republication rights unverified.') WHERE product_name='#ABtalks' AND source_url='https://nilco-int.com/en/products/342-abtalks-official-card-game' AND data_origin='MARKET_VERIFIED' AND image_path IS NULL;
UPDATE products SET image_path='market-104-1dff025a10.jpg', source_note=CONCAT(COALESCE(source_note,''),' | Source photo: https://diwanegypt.com/wp-content/uploads/2026/08/2026011150150.jpg; photo listing: https://diwanegypt.com/product/monopoly-empire-game-english-sc801/; local demonstration reference, republication rights unverified.') WHERE product_name='Monopoly Empire' AND source_url='https://diwanegypt.com/product/monopoly-empire-game-english-sc801/' AND data_origin='MARKET_VERIFIED' AND image_path IS NULL;
UPDATE products SET image_path='market-105-6d28f428af.jpg', source_note=CONCAT(COALESCE(source_note,''),' | Source photo: https://diwanegypt.com/wp-content/uploads/2026/08/2026011150129.jpg; photo listing: https://diwanegypt.com/product/monopoly-for-millennials-game-sc806/; local demonstration reference, republication rights unverified.') WHERE product_name='Monopoly for Millennials' AND source_url='https://diwanegypt.com/product/monopoly-for-millennials-game-sc806/' AND data_origin='MARKET_VERIFIED' AND image_path IS NULL;
UPDATE products SET image_path='market-106-60706d12ba.webp', source_note=CONCAT(COALESCE(source_note,''),' | Source photo: https://nilcoint.fra1.cdn.digitaloceanspaces.com/catalog/products/221/ee8ad849-dac6-464d-af74-a97a56a1c7e4.webp; photo listing: https://nilco-int.com/en/products/221-original-bank-el-hazz; local demonstration reference, republication rights unverified.') WHERE product_name='Bank El Haz' AND source_url='https://nilco-int.com/en/products/221-original-bank-el-hazz' AND data_origin='MARKET_VERIFIED' AND image_path IS NULL;
UPDATE products SET image_path='market-107-a4f9189485.webp', source_note=CONCAT(COALESCE(source_note,''),' | Source photo: https://nilcoint.fra1.cdn.digitaloceanspaces.com/catalog/products/216/06377bd0-d7a0-41a1-9698-0c214e0a0928.webp; photo listing: https://nilco-int.com/en/products/216-jackaroo; local demonstration reference, republication rights unverified.') WHERE product_name='Jackaroo' AND source_url='https://nilco-int.com/en/products/216-jackaroo' AND data_origin='MARKET_VERIFIED' AND image_path IS NULL;
UPDATE products SET image_path='market-108-1c250c638f.webp', source_note=CONCAT(COALESCE(source_note,''),' | Source photo: https://nilcoint.fra1.cdn.digitaloceanspaces.com/catalog/products/218/7fb7051d-143f-4960-a4c2-eabe8e522669.webp; photo listing: https://nilco-int.com/en/products/218-%D8%AC%D8%A7%D9%83%D8%A7%D8%B1%D9%88-%D8%AF%D9%8A%D9%84%D9%88%D9%83%D8%B3; local demonstration reference, republication rights unverified.') WHERE product_name='Jackaroo Deluxe' AND source_url='https://nilco-int.com/en/products/218-%D8%AC%D8%A7%D9%83%D8%A7%D8%B1%D9%88-%D8%AF%D9%8A%D9%84%D9%88%D9%83%D8%B3' AND data_origin='MARKET_VERIFIED' AND image_path IS NULL;
UPDATE products SET image_path='market-109-014f8f003f.webp', source_note=CONCAT(COALESCE(source_note,''),' | Source photo: https://nilcoint.fra1.cdn.digitaloceanspaces.com/catalog/products/361/91986924-f92e-4041-b9e1-c0b3cc87138e.webp; photo listing: https://nilco-int.com/en/products/361-jackaroo-loc; local demonstration reference, republication rights unverified.') WHERE product_name='Jackaroo LOC' AND source_url='https://nilco-int.com/en/products/361-jackaroo-loc' AND data_origin='MARKET_VERIFIED' AND image_path IS NULL;
UPDATE products SET image_path='market-111-f2fda37ae4.webp', source_note=CONCAT(COALESCE(source_note,''),' | Source photo: https://nilcoint.fra1.cdn.digitaloceanspaces.com/catalog/products/358/1d961a3a-85a5-4acd-b5ca-261e99368ae2.webp; photo listing: https://nilco-int.com/en/products/358-nilco-tawla-show-box-carton; local demonstration reference, republication rights unverified.') WHERE product_name='Backgammon' AND source_url='https://nilco-int.com/en/products/358-nilco-tawla-show-box-carton' AND data_origin='MARKET_VERIFIED' AND image_path IS NULL;
UPDATE products SET image_path='market-113-6d7b571978.jpg', source_note=CONCAT(COALESCE(source_note,''),' | Source photo: https://diwanegypt.com/wp-content/uploads/2025/07/6223007320153-1.jpg; photo listing: https://diwanegypt.com/product/nilco-ludo/; local demonstration reference, republication rights unverified.') WHERE product_name='Ludo' AND source_url='https://diwanegypt.com/product/nilco-ludo/' AND data_origin='MARKET_VERIFIED' AND image_path IS NULL;
UPDATE products SET image_path='market-114-697c0364a5.webp', source_note=CONCAT(COALESCE(source_note,''),' | Source photo: https://nilcoint.fra1.cdn.digitaloceanspaces.com/catalog/products/227/ad34b3f3-5262-4c13-b638-669ef7e48279.webp; photo listing: https://nilco-int.com/en/products/227-giant-snakes-and-ladders; local demonstration reference, republication rights unverified.') WHERE product_name='Snakes and Ladders' AND source_url='https://nilco-int.com/en/products/227-giant-snakes-and-ladders' AND data_origin='MARKET_VERIFIED' AND image_path IS NULL;
UPDATE products SET image_path='market-117-b22cf52708.webp', source_note=CONCAT(COALESCE(source_note,''),' | Source photo: https://nilcoint.fra1.cdn.digitaloceanspaces.com/catalog/products/200/c1ccd4ba-d464-41dc-8a69-bb665564d4f5.webp; photo listing: https://nilco-int.com/en/products/200-disney-checkers-lion-king; local demonstration reference, republication rights unverified.') WHERE product_name='Checkers' AND source_url='https://nilco-int.com/en/products/200-disney-checkers-lion-king' AND data_origin='MARKET_VERIFIED' AND image_path IS NULL;
UPDATE products SET image_path='market-119-3e296e8e68.webp', source_note=CONCAT(COALESCE(source_note,''),' | Source photo: https://nilcoint.fra1.cdn.digitaloceanspaces.com/catalog/products/87/faf70930-418f-4a12-8592-bee0b3a6f422.webp; photo listing: https://nilco-int.com/en/products/87-rummikub; local demonstration reference, republication rights unverified.') WHERE product_name='Rummikub' AND source_url='https://nilco-int.com/en/products/87-rummikub' AND data_origin='MARKET_VERIFIED' AND image_path IS NULL;
UPDATE products SET image_path='market-120-db7895d3b1.webp', source_note=CONCAT(COALESCE(source_note,''),' | Source photo: https://nilcoint.fra1.cdn.digitaloceanspaces.com/catalog/products/364/bfeb8f3c-54c1-4388-a11e-4e0914ed80b1.webp; photo listing: https://nilco-int.com/en/products/364-sequence-classic-local-plastic-chips-; local demonstration reference, republication rights unverified.') WHERE product_name='Sequence' AND source_url='https://nilco-int.com/en/products/364-sequence-classic-local-plastic-chips-' AND data_origin='MARKET_VERIFIED' AND image_path IS NULL;
UPDATE products SET image_path='market-123-1618585fdb.webp', source_note=CONCAT(COALESCE(source_note,''),' | Source photo: https://nilcoint.fra1.cdn.digitaloceanspaces.com/catalog/products/346/ef96876d-1e0b-418a-b70e-8896c43cab89.webp; photo listing: https://nilco-int.com/en/products/346-nilco-triominos; local demonstration reference, republication rights unverified.') WHERE product_name='Triominos' AND source_url='https://nilco-int.com/en/products/346-nilco-triominos' AND data_origin='MARKET_VERIFIED' AND image_path IS NULL;
UPDATE products SET image_path='market-125-27ba682061.webp', source_note=CONCAT(COALESCE(source_note,''),' | Source photo: https://nilcoint.fra1.cdn.digitaloceanspaces.com/catalog/products/41/db5b09d6-e473-4844-b3ac-86634b365988.webp; photo listing: https://nilco-int.com/en/products/41-gobblet-gobblers; local demonstration reference, republication rights unverified.') WHERE product_name='Gobblet Gobblers' AND source_url='https://nilco-int.com/en/products/41-gobblet-gobblers' AND data_origin='MARKET_VERIFIED' AND image_path IS NULL;
UPDATE products SET image_path='market-126-469b20988d.webp', source_note=CONCAT(COALESCE(source_note,''),' | Source photo: https://nilcoint.fra1.cdn.digitaloceanspaces.com/catalog/products/92/5fe16282-a1e8-4605-a637-0a9eb831e126.webp; photo listing: https://nilco-int.com/en/products/92-dots-and-lines; local demonstration reference, republication rights unverified.') WHERE product_name='Dots and Lines' AND source_url='https://nilco-int.com/en/products/92-dots-and-lines' AND data_origin='MARKET_VERIFIED' AND image_path IS NULL;
UPDATE products SET image_path='market-127-0e3150f48d.webp', source_note=CONCAT(COALESCE(source_note,''),' | Source photo: https://nilcoint.fra1.cdn.digitaloceanspaces.com/catalog/products/224/7abd8502-6fa0-4dfc-bb6b-7272acf1a75e.webp; photo listing: https://nilco-int.com/en/products/224-cross-words-arabic; local demonstration reference, republication rights unverified.') WHERE product_name='Arabic Crosswords' AND source_url='https://nilco-int.com/en/products/224-cross-words-arabic' AND data_origin='MARKET_VERIFIED' AND image_path IS NULL;
UPDATE products SET image_path='market-128-9084c7e381.webp', source_note=CONCAT(COALESCE(source_note,''),' | Source photo: https://nilcoint.fra1.cdn.digitaloceanspaces.com/catalog/products/116/9782b7ce-37f2-4bb2-8241-1889d905e6f5.webp; photo listing: https://nilco-int.com/en/products/116-ocean-traps; local demonstration reference, republication rights unverified.') WHERE product_name='Ocean Traps' AND source_url='https://nilco-int.com/en/products/116-ocean-traps' AND data_origin='MARKET_VERIFIED' AND image_path IS NULL;
UPDATE products SET image_path='market-129-d47e37d9e8.webp', source_note=CONCAT(COALESCE(source_note,''),' | Source photo: https://nilcoint.fra1.cdn.digitaloceanspaces.com/catalog/products/240/766f2af5-dbd4-42b6-bc7e-539575ddaf2e.webp; photo listing: https://nilco-int.com/en/products/240-twist-and-turn; local demonstration reference, republication rights unverified.') WHERE product_name='Twist and Turn' AND source_url='https://nilco-int.com/en/products/240-twist-and-turn' AND data_origin='MARKET_VERIFIED' AND image_path IS NULL;
UPDATE products SET image_path='market-132-db8769c82a.webp', source_note=CONCAT(COALESCE(source_note,''),' | Source photo: https://nilcoint.fra1.cdn.digitaloceanspaces.com/catalog/products/343/a88e64f4-0e36-446c-b8d1-70d54b8859ab.webp; photo listing: https://nilco-int.com/en/products/343-nilco-floor-is-lava; local demonstration reference, republication rights unverified.') WHERE product_name='Floor is Lava' AND source_url='https://nilco-int.com/en/products/343-nilco-floor-is-lava' AND data_origin='MARKET_VERIFIED' AND image_path IS NULL;
UPDATE products SET image_path='market-153-4d799352a5.webp', source_note=CONCAT(COALESCE(source_note,''),' | Source photo: https://nilcoint.fra1.cdn.digitaloceanspaces.com/catalog/products/40/8b116e44-6a30-403d-ad00-e71659b31045.webp; photo listing: https://nilco-int.com/en/products/40-pengoloo; local demonstration reference, republication rights unverified.') WHERE product_name='Pengoloo' AND source_url='https://nilco-int.com/en/products/40-pengoloo' AND data_origin='MARKET_VERIFIED' AND image_path IS NULL;
UPDATE products SET image_path='market-154-b4e1c87184.webp', source_note=CONCAT(COALESCE(source_note,''),' | Source photo: https://nilcoint.fra1.cdn.digitaloceanspaces.com/catalog/products/39/f6aa1d03-f7aa-4a8d-8948-e74384cdcf44.webp; photo listing: https://nilco-int.com/en/products/39-dr-eureka; local demonstration reference, republication rights unverified.') WHERE product_name='Dr. Eureka' AND source_url='https://nilco-int.com/en/products/39-dr-eureka' AND data_origin='MARKET_VERIFIED' AND image_path IS NULL;
UPDATE products SET image_path='market-155-7efe17b1c9.webp', source_note=CONCAT(COALESCE(source_note,''),' | Source photo: https://nilcoint.fra1.cdn.digitaloceanspaces.com/catalog/products/119/571ef159-54bf-4d4d-99fc-6873c1a3cbfc.webp; photo listing: https://nilco-int.com/en/products/119-go-go-gelato; local demonstration reference, republication rights unverified.') WHERE product_name='Go Go Gelato' AND source_url='https://nilco-int.com/en/products/119-go-go-gelato' AND data_origin='MARKET_VERIFIED' AND image_path IS NULL;
UPDATE products SET image_path='market-156-740894e343.webp', source_note=CONCAT(COALESCE(source_note,''),' | Source photo: https://nilcoint.fra1.cdn.digitaloceanspaces.com/catalog/products/38/8c1d6ff6-ecb6-49f9-af48-dad02569e042.webp; photo listing: https://nilco-int.com/en/products/38-cupcake-academy; local demonstration reference, republication rights unverified.') WHERE product_name='Cupcake Academy' AND source_url='https://nilco-int.com/en/products/38-cupcake-academy' AND data_origin='MARKET_VERIFIED' AND image_path IS NULL;
UPDATE products SET image_path='market-157-8a87ba0f24.webp', source_note=CONCAT(COALESCE(source_note,''),' | Source photo: https://nilcoint.fra1.cdn.digitaloceanspaces.com/catalog/products/43/dc52762f-5ff4-4f98-a166-510116f711a9.webp; photo listing: https://nilco-int.com/en/products/43-rings-up; local demonstration reference, republication rights unverified.') WHERE product_name='Rings Up' AND source_url='https://nilco-int.com/en/products/43-rings-up' AND data_origin='MARKET_VERIFIED' AND image_path IS NULL;
UPDATE products SET image_path='market-158-b18f3fb9ac.webp', source_note=CONCAT(COALESCE(source_note,''),' | Source photo: https://nilcoint.fra1.cdn.digitaloceanspaces.com/catalog/products/173/484e6fe5-18a9-4d0c-9a8f-2fb21439350e.webp; photo listing: https://nilco-int.com/en/products/173-spin-circus; local demonstration reference, republication rights unverified.') WHERE product_name='Spin Circus' AND source_url='https://nilco-int.com/en/products/173-spin-circus' AND data_origin='MARKET_VERIFIED' AND image_path IS NULL;
UPDATE products SET image_path='market-162-7672112063.webp', source_note=CONCAT(COALESCE(source_note,''),' | Source photo: https://nilcoint.fra1.cdn.digitaloceanspaces.com/catalog/products/164/8da35b09-b402-45cf-a7af-31013d185dc4.webp; photo listing: https://nilco-int.com/en/products/164-which-belongs-where; local demonstration reference, republication rights unverified.') WHERE product_name='Which Belongs Where' AND source_url='https://nilco-int.com/en/products/164-which-belongs-where' AND data_origin='MARKET_VERIFIED' AND image_path IS NULL;
UPDATE products SET image_path='market-163-fb765e01f2.webp', source_note=CONCAT(COALESCE(source_note,''),' | Source photo: https://nilcoint.fra1.cdn.digitaloceanspaces.com/catalog/products/69/387eb1de-902a-4344-a5a4-31847853430d.webp; photo listing: https://nilco-int.com/en/products/69-play-with-time; local demonstration reference, republication rights unverified.') WHERE product_name='Play With Time' AND source_url='https://nilco-int.com/en/products/69-play-with-time' AND data_origin='MARKET_VERIFIED' AND image_path IS NULL;
UPDATE products SET image_path='market-164-4d75c13cf5.webp', source_note=CONCAT(COALESCE(source_note,''),' | Source photo: https://nilcoint.fra1.cdn.digitaloceanspaces.com/catalog/products/334/114b0018-98e3-4fcd-8add-38d8af5a3ed9.webp; photo listing: https://nilco-int.com/en/products/334-disney-memory-game-stitch; local demonstration reference, republication rights unverified.') WHERE product_name='Disney Memory Game' AND source_url='https://nilco-int.com/en/products/334-disney-memory-game-stitch' AND data_origin='MARKET_VERIFIED' AND image_path IS NULL;
UPDATE products SET image_path='market-165-4517be5f6a.webp', source_note=CONCAT(COALESCE(source_note,''),' | Source photo: https://nilcoint.fra1.cdn.digitaloceanspaces.com/catalog/products/330/d91677e3-e044-4c1e-b733-62b5882188d2.webp; photo listing: https://nilco-int.com/en/products/330-bingo-disney-stitch; local demonstration reference, republication rights unverified.') WHERE product_name='Disney Stitch Bingo' AND source_url='https://nilco-int.com/en/products/330-bingo-disney-stitch' AND data_origin='MARKET_VERIFIED' AND image_path IS NULL;
UPDATE products SET image_path='market-166-a1a5838fde.webp', source_note=CONCAT(COALESCE(source_note,''),' | Source photo: https://nilcoint.fra1.cdn.digitaloceanspaces.com/catalog/products/201/7bf8b805-ea5f-4834-9033-80a649ba0cd4.webp; photo listing: https://nilco-int.com/en/products/201-disney-ludo-mickey-and-friends; local demonstration reference, republication rights unverified.') WHERE product_name='Disney Ludo' AND source_url='https://nilco-int.com/en/products/201-disney-ludo-mickey-and-friends' AND data_origin='MARKET_VERIFIED' AND image_path IS NULL;
UPDATE products SET image_path='market-167-9e44c9ff11.webp', source_note=CONCAT(COALESCE(source_note,''),' | Source photo: https://nilcoint.fra1.cdn.digitaloceanspaces.com/catalog/products/332/2cb45fec-b533-4015-94a6-4b7e32d0009e.webp; photo listing: https://nilco-int.com/en/products/332-disney-tic-tac-trio-stitch; local demonstration reference, republication rights unverified.') WHERE product_name='Disney Tic Tac Trio' AND source_url='https://nilco-int.com/en/products/332-disney-tic-tac-trio-stitch' AND data_origin='MARKET_VERIFIED' AND image_path IS NULL;
UPDATE products SET image_path='market-169-9c18108b97.webp', source_note=CONCAT(COALESCE(source_note,''),' | Source photo: https://nilcoint.fra1.cdn.digitaloceanspaces.com/catalog/products/180/109191e8-e114-4382-9fb3-1e67c447435b.webp; photo listing: https://nilco-int.com/en/products/180-gibo-flash-card-learn-the-arabic-alphabet; local demonstration reference, republication rights unverified.') WHERE product_name='Gibo Educational Cards' AND source_url='https://nilco-int.com/en/products/180-gibo-flash-card-learn-the-arabic-alphabet' AND data_origin='MARKET_VERIFIED' AND image_path IS NULL;
UPDATE products SET image_path='market-29-d250a078a8.jpg', source_note=CONCAT(COALESCE(source_note,''),' | Source photo: https://2oolameme.com/cdn/shop/products/2oolawe3melegypt.webp?v=1716284222&width=2000; photo listing: https://2oolameme.com/products/2ool-aw-e3mel; local demonstration reference, republication rights unverified.') WHERE product_name='2ool Aw E3mel' AND source_url='https://2oolameme.com/products/2ool-aw-e3mel' AND data_origin='MARKET_VERIFIED' AND image_path IS NULL;
UPDATE products SET image_path='market-30-7d2ccf0223.jpg', source_note=CONCAT(COALESCE(source_note,''),' | Source photo: https://2oolameme.com/cdn/shop/files/IMG_8408.jpg?v=1716284346&width=2000; photo listing: https://2oolameme.com/products/2ool-aw-e3mel-extreme; local demonstration reference, republication rights unverified.') WHERE product_name='2ool Aw E3mel Extreme' AND source_url='https://2oolameme.com/products/2ool-aw-e3mel-extreme' AND data_origin='MARKET_VERIFIED' AND image_path IS NULL;
UPDATE products SET image_path='market-31-2b6cbbabd5.jpg', source_note=CONCAT(COALESCE(source_note,''),' | Source photo: https://2oolameme.com/cdn/shop/files/IMG_9697.jpg?v=1716284436&width=2000; photo listing: https://2oolameme.com/products/2ool-aw-e3mel-geib; local demonstration reference, republication rights unverified.') WHERE product_name='2ool Aw E3mel Geib' AND source_url='https://2oolameme.com/products/2ool-aw-e3mel-geib' AND data_origin='MARKET_VERIFIED' AND image_path IS NULL;
UPDATE products SET image_path='market-32-ec160257d9.jpg', source_note=CONCAT(COALESCE(source_note,''),' | Source photo: https://2oolameme.com/cdn/shop/files/IMG_2214_28b9f266-3474-4275-80da-c04684b99482.jpg?v=1742918530&width=2000; photo listing: https://2oolameme.com/products/2ool-aw-e3mel-extreme-geib; local demonstration reference, republication rights unverified.') WHERE product_name='2ool Aw E3mel Extreme Geib' AND source_url='https://2oolameme.com/products/2ool-aw-e3mel-extreme-geib' AND data_origin='MARKET_VERIFIED' AND image_path IS NULL;
UPDATE products SET image_path='market-33-9081f23a24.jpg', source_note=CONCAT(COALESCE(source_note,''),' | Source photo: https://casinoal3ab.com/cdn/shop/files/9.webp?v=1771458703&width=1445; photo listing: https://casinoal3ab.com/products/casino-al3ab; local demonstration reference, republication rights unverified.') WHERE product_name='Casino Al3ab' AND source_url='https://casinoal3ab.com/products/casino-al3ab' AND data_origin='MARKET_VERIFIED' AND image_path IS NULL;
UPDATE products SET image_path='market-36-b6832c20ed.jpg', source_note=CONCAT(COALESCE(source_note,''),' | Source photo: https://casinoal3ab.com/cdn/shop/files/3.webp?v=1766478077&width=1445; photo listing: https://casinoal3ab.com/products/gam3ya-w-dayra; local demonstration reference, republication rights unverified.') WHERE product_name='Gam3ya w Dayra' AND source_url='https://casinoal3ab.com/products/gam3ya-w-dayra' AND data_origin='MARKET_VERIFIED' AND image_path IS NULL;
UPDATE products SET image_path='market-37-eeac631e59.jpg', source_note=CONCAT(COALESCE(source_note,''),' | Source photo: https://casinoal3ab.com/cdn/shop/files/12.webp?v=1771458703&width=1445; photo listing: https://casinoal3ab.com/products/mahadsh-byl3bha-belsahel; local demonstration reference, republication rights unverified.') WHERE product_name='Mahdsh Byl3bha Bl Sahel' AND source_url='https://casinoal3ab.com/products/mahadsh-byl3bha-belsahel' AND data_origin='MARKET_VERIFIED' AND image_path IS NULL;
UPDATE products SET image_path='market-38-e633c9a398.jpg', source_note=CONCAT(COALESCE(source_note,''),' | Source photo: https://2oolameme.com/cdn/shop/products/anamsh3arefni2oolameme.jpg?v=1716284172&width=2000; photo listing: https://2oolameme.com/products/ana-msh-3arefni; local demonstration reference, republication rights unverified.') WHERE product_name='Ana Msh 3arefni' AND source_url='https://2oolameme.com/products/ana-msh-3arefni' AND data_origin='MARKET_VERIFIED' AND image_path IS NULL;
UPDATE products SET image_path='market-39-581d48801f.jpg', source_note=CONCAT(COALESCE(source_note,''),' | Source photo: https://2oolameme.com/cdn/shop/files/IMG_3562_jpg.jpg?v=1716284458&width=2000; photo listing: https://2oolameme.com/products/te3rafni-wala; local demonstration reference, republication rights unverified.') WHERE product_name='Te3rafni Wala' AND source_url='https://2oolameme.com/products/te3rafni-wala' AND data_origin='MARKET_VERIFIED' AND image_path IS NULL;
UPDATE products SET image_path='market-40-7d15363285.png', source_note=CONCAT(COALESCE(source_note,''),' | Source photo: https://2oolameme.com/cdn/shop/products/Ma3ahomwala3alehom.png?v=1716284259&width=2000; photo listing: https://2oolameme.com/products/ma3ahom-wala-3alehom; local demonstration reference, republication rights unverified.') WHERE product_name='Ma3ahom Wala 3alehom' AND source_url='https://2oolameme.com/products/ma3ahom-wala-3alehom' AND data_origin='MARKET_VERIFIED' AND image_path IS NULL;
UPDATE products SET image_path='market-41-98c63b3753.png', source_note=CONCAT(COALESCE(source_note,''),' | Source photo: https://2oolameme.com/cdn/shop/products/wala3agame.png?v=1716284290&width=2000; photo listing: https://2oolameme.com/products/wala3a; local demonstration reference, republication rights unverified.') WHERE product_name='Wala3a' AND source_url='https://2oolameme.com/products/wala3a' AND data_origin='MARKET_VERIFIED' AND image_path IS NULL;
UPDATE products SET image_path='market-42-2c3f24818f.jpg', source_note=CONCAT(COALESCE(source_note,''),' | Source photo: https://2oolameme.com/cdn/shop/files/IMG_5092.jpg?v=1716284480&width=2000; photo listing: https://2oolameme.com/products/yeegi-menno; local demonstration reference, republication rights unverified.') WHERE product_name='Yeegi Menno' AND source_url='https://2oolameme.com/products/yeegi-menno' AND data_origin='MARKET_VERIFIED' AND image_path IS NULL;
UPDATE products SET image_path='market-43-96f4133861.jpg', source_note=CONCAT(COALESCE(source_note,''),' | Source photo: https://2oolameme.com/cdn/shop/files/IMG_1165_jpg.jpg?v=1716284519&width=2000; photo listing: https://2oolameme.com/products/kalam-a-deep; local demonstration reference, republication rights unverified.') WHERE product_name='Kalam A-deep' AND source_url='https://2oolameme.com/products/kalam-a-deep' AND data_origin='MARKET_VERIFIED' AND image_path IS NULL;
UPDATE products SET image_path='market-44-e332e07188.jpg', source_note=CONCAT(COALESCE(source_note,''),' | Source photo: https://2oolameme.com/cdn/shop/files/1_afe3f82a-04fa-41f4-92b6-badc636853cf.png?v=1775228371&width=2000; photo listing: https://2oolameme.com/products/mesh-mertahlak; local demonstration reference, republication rights unverified.') WHERE product_name='Mesh Mertahlak' AND source_url='https://2oolameme.com/products/mesh-mertahlak' AND data_origin='MARKET_VERIFIED' AND image_path IS NULL;
UPDATE products SET image_path='market-45-4d64f054ab.jpg', source_note=CONCAT(COALESCE(source_note,''),' | Source photo: https://2oolameme.com/cdn/shop/files/Artboard.1.png?v=1741707357&width=2000; photo listing: https://2oolameme.com/products/kelmet-el-ser-mostathmer; local demonstration reference, republication rights unverified.') WHERE product_name='Kelmet El Ser Mostathmer' AND source_url='https://2oolameme.com/products/kelmet-el-ser-mostathmer' AND data_origin='MARKET_VERIFIED' AND image_path IS NULL;
UPDATE products SET image_path='market-46-7f63e6e269.jpg', source_note=CONCAT(COALESCE(source_note,''),' | Source photo: https://2oolameme.com/cdn/shop/files/WhatsAppImage2026-06-26at5.22.44PM_1.jpg?v=1782485309&width=2000; photo listing: https://2oolameme.com/products/playlist; local demonstration reference, republication rights unverified.') WHERE product_name='Playlist' AND source_url='https://2oolameme.com/products/playlist' AND data_origin='MARKET_VERIFIED' AND image_path IS NULL;
UPDATE products SET image_path='market-47-336a10dfe0.png', source_note=CONCAT(COALESCE(source_note,''),' | Source photo: https://2oolameme.com/cdn/shop/files/orangenotebook.png?v=1759853727&width=2000; photo listing: https://2oolameme.com/products/notebook; local demonstration reference, republication rights unverified.') WHERE product_name='The Playbook' AND source_url='https://2oolameme.com/products/notebook' AND data_origin='MARKET_VERIFIED' AND image_path IS NULL;
UPDATE products SET image_path='market-85-f0f17bf056.jpg', source_note=CONCAT(COALESCE(source_note,''),' | Source photo: https://www.hobbycorneregypt.com/cdn/shop/files/EKIEK01AR_Exploding_Kittens.png?v=1762974203&width=1445; photo listing: https://www.hobbycorneregypt.com/products/exploding-kittens-1; local demonstration reference, republication rights unverified.') WHERE product_name='Exploding Kittens' AND source_url='https://www.hobbycorneregypt.com/products/exploding-kittens-1' AND data_origin='MARKET_VERIFIED' AND image_path IS NULL;
UPDATE products SET image_path='market-86-aa3da35f7b.jpg', source_note=CONCAT(COALESCE(source_note,''),' | Source photo: https://www.hobbycorneregypt.com/cdn/shop/files/square-image_4df961a9-0208-4891-95c3-f1f2dc291fec.jpg?v=1777758203&width=1445; photo listing: https://www.hobbycorneregypt.com/products/exploding-kittens-good-vs-evil; local demonstration reference, republication rights unverified.') WHERE product_name='Exploding Kittens Good vs Evil' AND source_url='https://www.hobbycorneregypt.com/products/exploding-kittens-good-vs-evil' AND data_origin='MARKET_VERIFIED' AND image_path IS NULL;
UPDATE products SET image_path='market-91-16cf786330.jpg', source_note=CONCAT(COALESCE(source_note,''),' | Source photo: https://www.hobbycorneregypt.com/cdn/shop/files/scout-family-card-game_1024x1024_1a443f49-0ac9-46bd-8f2c-3a2e7ad2e3a9.webp?v=1763071585&width=1445; photo listing: https://www.hobbycorneregypt.com/products/scout; local demonstration reference, republication rights unverified.') WHERE product_name='Scout' AND source_url='https://www.hobbycorneregypt.com/products/scout' AND data_origin='MARKET_VERIFIED' AND image_path IS NULL;
UPDATE products SET image_path='market-92-2396061334.jpg', source_note=CONCAT(COALESCE(source_note,''),' | Source photo: https://www.hobbycorneregypt.com/cdn/shop/files/square-image_-_2025-11-12T205849.431.jpg?v=1762973969&width=1445; photo listing: https://www.hobbycorneregypt.com/products/12-days; local demonstration reference, republication rights unverified.') WHERE product_name='12 Days' AND source_url='https://www.hobbycorneregypt.com/products/12-days' AND data_origin='MARKET_VERIFIED' AND image_path IS NULL;
UPDATE products SET image_path='market-93-aaec00391a.jpg', source_note=CONCAT(COALESCE(source_note,''),' | Source photo: https://www.hobbycorneregypt.com/cdn/shop/files/EKNILI-CORE-6.webp?v=1789291954&width=1445; photo listing: https://www.hobbycorneregypt.com/products/9-lives; local demonstration reference, republication rights unverified.') WHERE product_name='9 Lives' AND source_url='https://www.hobbycorneregypt.com/products/9-lives' AND data_origin='MARKET_VERIFIED' AND image_path IS NULL;
UPDATE products SET image_path='market-133-f95b060031.jpg', source_note=CONCAT(COALESCE(source_note,''),' | Source photo: https://www.hobbycorneregypt.com/cdn/shop/files/ChatGPTImageJul26_2026_12_20_47AM.png?v=1785014600&width=1445; photo listing: https://www.hobbycorneregypt.com/products/catan-ar-en-3-4-players; local demonstration reference, republication rights unverified.') WHERE product_name='Catan' AND source_url='https://www.hobbycorneregypt.com/products/catan-ar-en-3-4-players' AND data_origin='MARKET_VERIFIED' AND image_path IS NULL;
UPDATE products SET image_path='market-134-dcbc24fe16.jpg', source_note=CONCAT(COALESCE(source_note,''),' | Source photo: https://www.hobbycorneregypt.com/cdn/shop/files/catan-seafarers-expansion-3-4-players-strategy-arabic-english-localized-settle-trade-build-board-game_1024x1024_2x_9a9d8d5b-2cf2-47fc-8d05-49152769ebad.webp?v=1785020052&width=1445; photo listing: https://www.hobbycorneregypt.com/products/catan-seafarers-ar-en-3-4-players; local demonstration reference, republication rights unverified.') WHERE product_name='Catan Seafarers' AND source_url='https://www.hobbycorneregypt.com/products/catan-seafarers-ar-en-3-4-players' AND data_origin='MARKET_VERIFIED' AND image_path IS NULL;
UPDATE products SET image_path='market-135-13e7071008.jpg', source_note=CONCAT(COALESCE(source_note,''),' | Source photo: https://www.hobbycorneregypt.com/cdn/shop/files/CopyofUntitled_6_ad02a7cd-a2e9-400e-8555-91f486a3d666.png?v=1785823055&width=1445; photo listing: https://www.hobbycorneregypt.com/products/ticket-to-ride-english; local demonstration reference, republication rights unverified.') WHERE product_name='Ticket to Ride' AND source_url='https://www.hobbycorneregypt.com/products/ticket-to-ride-english' AND data_origin='MARKET_VERIFIED' AND image_path IS NULL;
UPDATE products SET image_path='market-137-6cad67dc3b.jpg', source_note=CONCAT(COALESCE(source_note,''),' | Source photo: https://www.hobbycorneregypt.com/cdn/shop/files/square-image_18_dc98bcaa-df55-4a2b-85fa-374fa03200c2.jpg?v=1763071034&width=1445; photo listing: https://www.hobbycorneregypt.com/products/splendor; local demonstration reference, republication rights unverified.') WHERE product_name='Splendor' AND source_url='https://www.hobbycorneregypt.com/products/splendor' AND data_origin='MARKET_VERIFIED' AND image_path IS NULL;
UPDATE products SET image_path='market-138-c6d2bd4d7e.jpg', source_note=CONCAT(COALESCE(source_note,''),' | Source photo: https://www.hobbycorneregypt.com/cdn/shop/files/square-image_83_303aa718-07b6-49cb-a7a1-625a0da492c8.jpg?v=1769469529&width=1445; photo listing: https://www.hobbycorneregypt.com/products/wingspan; local demonstration reference, republication rights unverified.') WHERE product_name='Wingspan' AND source_url='https://www.hobbycorneregypt.com/products/wingspan' AND data_origin='MARKET_VERIFIED' AND image_path IS NULL;
UPDATE products SET image_path='market-139-1c9fb3673e.jpg', source_note=CONCAT(COALESCE(source_note,''),' | Source photo: https://www.hobbycorneregypt.com/cdn/shop/files/square-image-2026-04-27T232255.845.jpg?v=1777321390&width=1445; photo listing: https://www.hobbycorneregypt.com/products/7-wonders-new-ed; local demonstration reference, republication rights unverified.') WHERE product_name='7 Wonders' AND source_url='https://www.hobbycorneregypt.com/products/7-wonders-new-ed' AND data_origin='MARKET_VERIFIED' AND image_path IS NULL;
UPDATE products SET image_path='market-140-027f934033.jpg', source_note=CONCAT(COALESCE(source_note,''),' | Source photo: https://www.hobbycorneregypt.com/cdn/shop/files/RP7DU01M13_7Wonders_Duel.png?v=1777748496&width=1445; photo listing: https://www.hobbycorneregypt.com/products/7-wonders-duel; local demonstration reference, republication rights unverified.') WHERE product_name='7 Wonders Duel' AND source_url='https://www.hobbycorneregypt.com/products/7-wonders-duel' AND data_origin='MARKET_VERIFIED' AND image_path IS NULL;
UPDATE products SET image_path='market-141-d6791539e4.jpg', source_note=CONCAT(COALESCE(source_note,''),' | Source photo: https://www.hobbycorneregypt.com/cdn/shop/files/3D_box_carcassonne_tile_laying_strategy_game_arabic_1024x1024_2x_e4cab615-0abe-41b8-b317-7cec40881083.webp?v=1785012563&width=1445; photo listing: https://www.hobbycorneregypt.com/products/carcassonne-ar-en; local demonstration reference, republication rights unverified.') WHERE product_name='Carcassonne' AND source_url='https://www.hobbycorneregypt.com/products/carcassonne-ar-en' AND data_origin='MARKET_VERIFIED' AND image_path IS NULL;
UPDATE products SET image_path='market-142-9e6c8b9987.jpg', source_note=CONCAT(COALESCE(source_note,''),' | Source photo: https://www.hobbycorneregypt.com/cdn/shop/files/square-image_16.jpg?v=1763070738&width=1445; photo listing: https://www.hobbycorneregypt.com/products/pandemic; local demonstration reference, republication rights unverified.') WHERE product_name='Pandemic' AND source_url='https://www.hobbycorneregypt.com/products/pandemic' AND data_origin='MARKET_VERIFIED' AND image_path IS NULL;
UPDATE products SET image_path='market-144-f64ba72859.jpg', source_note=CONCAT(COALESCE(source_note,''),' | Source photo: https://www.hobbycorneregypt.com/cdn/shop/files/AB05AREN_Abalone.png?v=1768852102&width=1445; photo listing: https://www.hobbycorneregypt.com/products/abalone; local demonstration reference, republication rights unverified.') WHERE product_name='Abalone' AND source_url='https://www.hobbycorneregypt.com/products/abalone' AND data_origin='MARKET_VERIFIED' AND image_path IS NULL;
UPDATE products SET image_path='market-145-94f89403d9.jpg', source_note=CONCAT(COALESCE(source_note,''),' | Source photo: https://www.hobbycorneregypt.com/cdn/shop/files/box-abovebelow-shadow-815x1024__85425.jpg?v=1774634369&width=1445; photo listing: https://www.hobbycorneregypt.com/products/above-and-below; local demonstration reference, republication rights unverified.') WHERE product_name='Above and Below' AND source_url='https://www.hobbycorneregypt.com/products/above-and-below' AND data_origin='MARKET_VERIFIED' AND image_path IS NULL;
UPDATE products SET image_path='market-147-4ba71e2995.jpg', source_note=CONCAT(COALESCE(source_note,''),' | Source photo: https://www.hobbycorneregypt.com/cdn/shop/files/ChatGPT_Image_Sep_13_2026_01_37_46_PM.png?v=1789295907&width=1445; photo listing: https://www.hobbycorneregypt.com/products/a-war-of-whispers-2nd-ed; local demonstration reference, republication rights unverified.') WHERE product_name='A War of Whispers' AND source_url='https://www.hobbycorneregypt.com/products/a-war-of-whispers-2nd-ed' AND data_origin='MARKET_VERIFIED' AND image_path IS NULL;
UPDATE products SET image_path='market-148-a0fad79755.jpg', source_note=CONCAT(COALESCE(source_note,''),' | Source photo: https://www.hobbycorneregypt.com/cdn/shop/files/Untitled_design_20260701_011137_0000.png?v=1782857524&width=533; photo listing: https://www.hobbycorneregypt.com/products/13-clues; local demonstration reference, republication rights unverified.') WHERE product_name='13 Clues' AND source_url='https://www.hobbycorneregypt.com/products/13-clues' AND data_origin='MARKET_VERIFIED' AND image_path IS NULL;
UPDATE products SET image_path='market-149-49f0e22d02.jpg', source_note=CONCAT(COALESCE(source_note,''),' | Source photo: https://www.hobbycorneregypt.com/cdn/shop/files/square-image_-_2025-11-11T233438.025.jpg?v=1762896894&width=1445; photo listing: https://www.hobbycorneregypt.com/products/codenames-arabic; local demonstration reference, republication rights unverified.') WHERE product_name='Codenames Arabic' AND source_url='https://www.hobbycorneregypt.com/products/codenames-arabic' AND data_origin='MARKET_VERIFIED' AND image_path IS NULL;
UPDATE products SET image_path='market-150-7cb30187b0.jpg', source_note=CONCAT(COALESCE(source_note,''),' | Source photo: https://www.hobbycorneregypt.com/cdn/shop/files/square-image_02c32ba7-5f79-48eb-a16f-0751cdad433e.jpg?v=1779042169&width=1445; photo listing: https://www.hobbycorneregypt.com/products/codenames-english; local demonstration reference, republication rights unverified.') WHERE product_name='Codenames English' AND source_url='https://www.hobbycorneregypt.com/products/codenames-english' AND data_origin='MARKET_VERIFIED' AND image_path IS NULL;
UPDATE products SET image_path='market-151-4681ed73a2.jpg', source_note=CONCAT(COALESCE(source_note,''),' | Source photo: https://www.hobbycorneregypt.com/cdn/shop/files/71EitYeoSwL.jpg?v=1763070742&width=1445; photo listing: https://www.hobbycorneregypt.com/products/dixit-revised-ed; local demonstration reference, republication rights unverified.') WHERE product_name='Dixit' AND source_url='https://www.hobbycorneregypt.com/products/dixit-revised-ed' AND data_origin='MARKET_VERIFIED' AND image_path IS NULL;
UPDATE products SET image_path='market-152-cff7ab7c13.jpg', source_note=CONCAT(COALESCE(source_note,''),' | Source photo: https://www.hobbycorneregypt.com/cdn/shop/files/CopyofCopyofUntitled_12_852aae8d-4436-4702-9618-2084139258ad.png?v=1789295611&width=1445; photo listing: https://www.hobbycorneregypt.com/products/a-message-from-the-stars; local demonstration reference, republication rights unverified.') WHERE product_name='A Message from the Stars' AND source_url='https://www.hobbycorneregypt.com/products/a-message-from-the-stars' AND data_origin='MARKET_VERIFIED' AND image_path IS NULL;
UPDATE products SET image_path='market-168-eea95762cb.jpg', source_note=CONCAT(COALESCE(source_note,''),' | Source photo: https://www.hobbycorneregypt.com/cdn/shop/files/square-image-2026-03-27T194745.579.jpg?v=1774633847&width=1445; photo listing: https://www.hobbycorneregypt.com/products/a-game-of-cat-mouth; local demonstration reference, republication rights unverified.') WHERE product_name='A Game of Cat & Mouth' AND source_url='https://www.hobbycorneregypt.com/products/a-game-of-cat-mouth' AND data_origin='MARKET_VERIFIED' AND image_path IS NULL;
UPDATE products SET image_path='market-89-d66252a18c.png', source_note=CONCAT(COALESCE(source_note,''),' | Source photo: https://kassemstore.com/wp-content/uploads/2025/07/6223007324076.png; photo listing: https://kassemstore.com/product/go-fish-card-game-stitch; local demonstration reference, republication rights unverified.') WHERE product_name='Go Fish' AND source_url='https://kassemstore.com/product/go-fish-card-game-stitch' AND data_origin='MARKET_VERIFIED' AND image_path IS NULL;
UPDATE products SET image_path='market-115-d95a141bea.jpg', source_note=CONCAT(COALESCE(source_note,''),' | Source photo: https://www.ikea.com/eg/en/images/products/grejsimojs-board-game-tic-tac-toe-multicolour__1430658_pe982856_s5.jpg; photo listing: https://www.ikea.com/eg/en/p/grejsimojs-board-game-tic-tac-toe-multicolour-50602032/; local demonstration reference, republication rights unverified.') WHERE product_name='Tic Tac Toe' AND source_url='https://www.ikea.com/eg/en/p/grejsimojs-board-game-tic-tac-toe-multicolour-50602032/' AND data_origin='MARKET_VERIFIED' AND image_path IS NULL;
UPDATE products SET image_path='market-118-b85e5de0c2.jpg', source_note=CONCAT(COALESCE(source_note,''),' | Source photo: https://z4eg.com/wp-content/uploads/2026/10/z4eg-d984d8b9d8a8d8a9-d8acd98ad986d8acd8a7-d983d984d8a7d8b3d98ad983-jenga-classic-d985d986-hasbro-gaming-54-d982d8b7d8b9d8a9-d8aed8b4d8a8-f972dd.jpg; photo listing: https://z4eg.com/product/hasbro-gaming-jenga-classic/; local demonstration reference, republication rights unverified.') WHERE product_name='Jenga' AND source_url='https://z4eg.com/product/hasbro-gaming-jenga-classic/' AND data_origin='MARKET_VERIFIED' AND image_path IS NULL;
UPDATE products SET image_path='market-72-45722427e8.jpg', source_note=CONCAT(COALESCE(source_note,''),' | Source photo: https://images.mattel.net/image/upload/w_646%2Cf_auto%2Cc_scale/shop-us-prod/files/bwvzss5zgd3kpg7uiwq1.png; photo listing: https://shop.mattel.com/products/uno-flex-hmy99; local demonstration reference, republication rights unverified.') WHERE product_name='UNO Flex' AND source_url='https://www.bingo.eg/product/mattel-uno-flex-card-game-fun-games-for-family-and-game-nights/' AND data_origin='MARKET_VERIFIED' AND image_path IS NULL;
UPDATE products SET image_path='market-73-6e45047ebc.jpg', source_note=CONCAT(COALESCE(source_note,''),' | Source photo: https://images.mattel.net/image/upload/w_646%2Cf_auto%2Cq_60%2Cdpr_2.0%2Cc_pad/shop-emea-prod/products/j5mp85nxwqtubfldsxqy_343ec2a7-35e3-4716-83cc-6d7a5d3f31c4.jpg; photo listing: https://shopping.mattel.com/en-gb/products/uno-all-wild-card-game-hhl35-en-gb; local demonstration reference, republication rights unverified.') WHERE product_name='UNO All Wild' AND source_url='https://www.bingo.eg/product/mattel-uno-all-wild-card-game-for-family-night-no-matching-colors-or-numbers-because-all-cards-are-wild/' AND data_origin='MARKET_VERIFIED' AND image_path IS NULL;
UPDATE products SET image_path='market-74-7373451ea5.jpg', source_note=CONCAT(COALESCE(source_note,''),' | Source photo: https://images.mattel.net/image/upload/w_646%2Cf_auto%2Cc_scale/shop-us-prod/files/ujrclqqxjqbg4gkrmwax_0a086761-c6b0-4463-b82b-e8179e6a2665.png; photo listing: https://shop.mattel.com/products/uno-show-em-no-mercy-hwv18; local demonstration reference, republication rights unverified.') WHERE product_name='UNO Show ''Em No Mercy' AND source_url='https://www.bingo.eg/product/mattel-uno-show-em-no-mercy/' AND data_origin='MARKET_VERIFIED' AND image_path IS NULL;
UPDATE products SET image_path='market-75-ba44e8cea7.jpg', source_note=CONCAT(COALESCE(source_note,''),' | Source photo: https://images.mattel.net/image/upload/w_646%2Cf_auto%2Cq_60%2Cdpr_2.0%2Cc_pad/shop-emea-prod/products/n7yy0nxiudxrg2cn5dik_90331aed-080d-4f41-9007-5354f4d8df45.jpg; photo listing: https://shopping.mattel.com/en-gb/products/uno-deluxe-card-game-k0888-en-gb; local demonstration reference, republication rights unverified.') WHERE product_name='UNO Deluxe' AND source_url='https://www.bingo.eg/product/mattel-uno-deluxe/' AND data_origin='MARKET_VERIFIED' AND image_path IS NULL;
UPDATE products SET image_path='market-76-875e7c6437.jpg', source_note=CONCAT(COALESCE(source_note,''),' | Source photo: https://images.mattel.net/image/upload/w_646%2Cf_auto%2Cc_scale/shop-us-prod/files/odicsuzxfhkhwpn5yrvr.jpg; photo listing: https://shop.mattel.com/products/uno-junior-gkf04; local demonstration reference, republication rights unverified.') WHERE product_name='UNO Junior' AND source_url='https://www.bingo.eg/product/mattel-uno-junior-card-game-for-kids-with-simple-rules-animal-matching-for-2-4-players/' AND data_origin='MARKET_VERIFIED' AND image_path IS NULL;
UPDATE products SET image_path='market-80-d514bd9dee.jpg', source_note=CONCAT(COALESCE(source_note,''),' | Source photo: https://images.mattel.net/image/upload/w_646%2Cf_auto%2Cc_scale/shop-emea-prod/files/a02d3f8f5e15b4e9b7f97e472179a899660e05f9_6008b1b1-4cbe-4565-aca5-e16ca913749a.jpg; photo listing: https://shopping.mattel.com/en-gb/products/uno-zero-card-game-jhh48-en-gb; local demonstration reference, republication rights unverified.') WHERE product_name='UNO Zero' AND source_url='https://www.bingo.eg/product/mattel-uno-zero-score-low-to-win-big/' AND data_origin='MARKET_VERIFIED' AND image_path IS NULL;
UPDATE products SET image_path='market-81-038e0e5562.jpg', source_note=CONCAT(COALESCE(source_note,''),' | Source photo: https://images.mattel.net/image/upload/w_646%2Cf_auto%2Cc_scale/shop-us-prod/files/88e950984dd6394563da18c05d0f373c8adb5d76.jpg; photo listing: https://shop.mattel.com/products/liars-uno-card-game-jlh43; local demonstration reference, republication rights unverified.') WHERE product_name='Liar''s UNO' AND source_url='https://www.bingo.eg/product/mattel-liars-uno-card-game-for-adults-kids-families-parties-game-nights-trick-play-bluffing/' AND data_origin='MARKET_VERIFIED' AND image_path IS NULL;
UPDATE products SET image_path='market-131-ecac2b39a5.jpg', source_note=CONCAT(COALESCE(source_note,''),' | Source photo: https://images.mattel.net/image/upload/w_646%2Cf_auto%2Cc_scale/shop-us-prod/files/pm33kmhvfv4tm5jclzqc.jpg; photo listing: https://shop.mattel.com/products/pictionary-dkd47; local demonstration reference, republication rights unverified.') WHERE product_name='Pictionary' AND source_url='https://shop.mattel.com/products/pictionary-dkd47' AND data_origin='MARKET_VERIFIED' AND image_path IS NULL;
UPDATE products SET image_path='market-146-e89d274947.jpg', source_note=CONCAT(COALESCE(source_note,''),' | Source photo: https://capstone-games.com/cdn/shop/files/Atlantis-Exodus-New-Release.jpg?v=1753904596&width=416; photo listing: https://capstone-games.com/products/atlantis-exodus; local demonstration reference, republication rights unverified.') WHERE product_name='Atlantis Exodus' AND source_url='https://capstone-games.com/products/atlantis-exodus' AND data_origin='MARKET_VERIFIED' AND image_path IS NULL;
UPDATE products SET image_path='market-159-d60183c8c8.jpg', source_note=CONCAT(COALESCE(source_note,''),' | Source photo: https://nilco-int.com/_next/image?q=75&url=https%3A%2F%2Fnilcoint.fra1.cdn.digitaloceanspaces.com%2Fcatalog%2Fproducts%2F168%2Ff685b80b-e963-42f7-9ac8-542b04ca95bd.webp&w=3840; photo listing: https://nilco-int.com/en/products/168-fish-club; local demonstration reference, republication rights unverified.') WHERE product_name='Fish Club' AND source_url='https://nilco-int.com/index.php/en/products/168-fish-club' AND data_origin='MARKET_VERIFIED' AND image_path IS NULL;
UPDATE products SET image_path='market-160-cad35ce8fd.jpg', source_note=CONCAT(COALESCE(source_note,''),' | Source photo: https://nilco-int.com/_next/image?q=75&url=https%3A%2F%2Fnilcoint.fra1.cdn.digitaloceanspaces.com%2Fcatalog%2Fproducts%2F166%2F87e8fc87-17f5-4771-9920-e13f16e8a6b7.webp&w=3840; photo listing: https://nilco-int.com/en/products/166-draw-n-roll; local demonstration reference, republication rights unverified.') WHERE product_name='Draw n Roll' AND source_url='https://nilco-int.com/index.php/en/products/166-draw-n-roll' AND data_origin='MARKET_VERIFIED' AND image_path IS NULL;

-- Simulated inventory: supplier stock and audited receipt
UPDATE product_suppliers SET is_available=1,supplier_stock=50 WHERE supplier_id=6 AND product_id=23;
UPDATE products SET source_note=CONCAT(COALESCE(source_note,''),' ','[DEMO INVENTORY V1]',' Simulated store and supplier stock; not market availability.') WHERE product_id=23;
UPDATE product_suppliers SET is_available=1,supplier_stock=53 WHERE supplier_id=6 AND product_id=24;
UPDATE products SET source_note=CONCAT(COALESCE(source_note,''),' ','[DEMO INVENTORY V1]',' Simulated store and supplier stock; not market availability.') WHERE product_id=24;
UPDATE product_suppliers SET is_available=1,supplier_stock=41 WHERE supplier_id=6 AND product_id=25;
UPDATE products SET source_note=CONCAT(COALESCE(source_note,''),' ','[DEMO INVENTORY V1]',' Simulated store and supplier stock; not market availability.') WHERE product_id=25;
UPDATE product_suppliers SET is_available=1,supplier_stock=98 WHERE supplier_id=6 AND product_id=26;
UPDATE products SET source_note=CONCAT(COALESCE(source_note,''),' ','[DEMO INVENTORY V1]',' Simulated store and supplier stock; not market availability.') WHERE product_id=26;
UPDATE product_suppliers SET is_available=1,supplier_stock=49 WHERE supplier_id=6 AND product_id=27;
UPDATE products SET source_note=CONCAT(COALESCE(source_note,''),' ','[DEMO INVENTORY V1]',' Simulated store and supplier stock; not market availability.') WHERE product_id=27;
UPDATE product_suppliers SET is_available=1,supplier_stock=39 WHERE supplier_id=6 AND product_id=28;
UPDATE products SET source_note=CONCAT(COALESCE(source_note,''),' ','[DEMO INVENTORY V1]',' Simulated store and supplier stock; not market availability.') WHERE product_id=28;
UPDATE product_suppliers SET is_available=1,supplier_stock=57 WHERE supplier_id=6 AND product_id=29;
UPDATE products SET source_note=CONCAT(COALESCE(source_note,''),' ','[DEMO INVENTORY V1]',' Simulated store and supplier stock; not market availability.') WHERE product_id=29;
UPDATE product_suppliers SET is_available=1,supplier_stock=63 WHERE supplier_id=6 AND product_id=30;
UPDATE products SET source_note=CONCAT(COALESCE(source_note,''),' ','[DEMO INVENTORY V1]',' Simulated store and supplier stock; not market availability.') WHERE product_id=30;
UPDATE product_suppliers SET is_available=1,supplier_stock=84 WHERE supplier_id=6 AND product_id=31;
UPDATE products SET source_note=CONCAT(COALESCE(source_note,''),' ','[DEMO INVENTORY V1]',' Simulated store and supplier stock; not market availability.') WHERE product_id=31;
UPDATE product_suppliers SET is_available=1,supplier_stock=89 WHERE supplier_id=6 AND product_id=32;
UPDATE products SET source_note=CONCAT(COALESCE(source_note,''),' ','[DEMO INVENTORY V1]',' Simulated store and supplier stock; not market availability.') WHERE product_id=32;
UPDATE product_suppliers SET is_available=1,supplier_stock=26 WHERE supplier_id=6 AND product_id=33;
UPDATE products SET source_note=CONCAT(COALESCE(source_note,''),' ','[DEMO INVENTORY V1]',' Simulated store and supplier stock; not market availability.') WHERE product_id=33;
UPDATE product_suppliers SET is_available=1,supplier_stock=95 WHERE supplier_id=6 AND product_id=34;
UPDATE products SET source_note=CONCAT(COALESCE(source_note,''),' ','[DEMO INVENTORY V1]',' Simulated store and supplier stock; not market availability.') WHERE product_id=34;
UPDATE product_suppliers SET is_available=1,supplier_stock=85 WHERE supplier_id=6 AND product_id=35;
UPDATE products SET source_note=CONCAT(COALESCE(source_note,''),' ','[DEMO INVENTORY V1]',' Simulated store and supplier stock; not market availability.') WHERE product_id=35;
UPDATE product_suppliers SET is_available=1,supplier_stock=71 WHERE supplier_id=6 AND product_id=36;
UPDATE products SET source_note=CONCAT(COALESCE(source_note,''),' ','[DEMO INVENTORY V1]',' Simulated store and supplier stock; not market availability.') WHERE product_id=36;
UPDATE product_suppliers SET is_available=1,supplier_stock=93 WHERE supplier_id=6 AND product_id=37;
UPDATE products SET source_note=CONCAT(COALESCE(source_note,''),' ','[DEMO INVENTORY V1]',' Simulated store and supplier stock; not market availability.') WHERE product_id=37;
UPDATE product_suppliers SET is_available=1,supplier_stock=75 WHERE supplier_id=6 AND product_id=38;
UPDATE products SET source_note=CONCAT(COALESCE(source_note,''),' ','[DEMO INVENTORY V1]',' Simulated store and supplier stock; not market availability.') WHERE product_id=38;
UPDATE product_suppliers SET is_available=1,supplier_stock=37 WHERE supplier_id=6 AND product_id=39;
UPDATE products SET source_note=CONCAT(COALESCE(source_note,''),' ','[DEMO INVENTORY V1]',' Simulated store and supplier stock; not market availability.') WHERE product_id=39;
UPDATE product_suppliers SET is_available=1,supplier_stock=88 WHERE supplier_id=6 AND product_id=40;
UPDATE products SET source_note=CONCAT(COALESCE(source_note,''),' ','[DEMO INVENTORY V1]',' Simulated store and supplier stock; not market availability.') WHERE product_id=40;
UPDATE product_suppliers SET is_available=1,supplier_stock=53 WHERE supplier_id=6 AND product_id=41;
UPDATE products SET source_note=CONCAT(COALESCE(source_note,''),' ','[DEMO INVENTORY V1]',' Simulated store and supplier stock; not market availability.') WHERE product_id=41;
UPDATE product_suppliers SET is_available=1,supplier_stock=78 WHERE supplier_id=6 AND product_id=42;
UPDATE products SET source_note=CONCAT(COALESCE(source_note,''),' ','[DEMO INVENTORY V1]',' Simulated store and supplier stock; not market availability.') WHERE product_id=42;
UPDATE product_suppliers SET is_available=1,supplier_stock=54 WHERE supplier_id=6 AND product_id=43;
UPDATE products SET source_note=CONCAT(COALESCE(source_note,''),' ','[DEMO INVENTORY V1]',' Simulated store and supplier stock; not market availability.') WHERE product_id=43;
UPDATE product_suppliers SET is_available=1,supplier_stock=99 WHERE supplier_id=6 AND product_id=44;
UPDATE products SET source_note=CONCAT(COALESCE(source_note,''),' ','[DEMO INVENTORY V1]',' Simulated store and supplier stock; not market availability.') WHERE product_id=44;
UPDATE product_suppliers SET is_available=1,supplier_stock=58 WHERE supplier_id=6 AND product_id=45;
UPDATE products SET source_note=CONCAT(COALESCE(source_note,''),' ','[DEMO INVENTORY V1]',' Simulated store and supplier stock; not market availability.') WHERE product_id=45;
UPDATE product_suppliers SET is_available=1,supplier_stock=86 WHERE supplier_id=6 AND product_id=46;
UPDATE products SET source_note=CONCAT(COALESCE(source_note,''),' ','[DEMO INVENTORY V1]',' Simulated store and supplier stock; not market availability.') WHERE product_id=46;
UPDATE product_suppliers SET is_available=1,supplier_stock=48 WHERE supplier_id=6 AND product_id=47;
UPDATE products SET source_note=CONCAT(COALESCE(source_note,''),' ','[DEMO INVENTORY V1]',' Simulated store and supplier stock; not market availability.') WHERE product_id=47;
UPDATE product_suppliers SET is_available=1,supplier_stock=53 WHERE supplier_id=6 AND product_id=48;
UPDATE products SET source_note=CONCAT(COALESCE(source_note,''),' ','[DEMO INVENTORY V1]',' Simulated store and supplier stock; not market availability.') WHERE product_id=48;
UPDATE product_suppliers SET is_available=1,supplier_stock=102 WHERE supplier_id=6 AND product_id=49;
UPDATE products SET source_note=CONCAT(COALESCE(source_note,''),' ','[DEMO INVENTORY V1]',' Simulated store and supplier stock; not market availability.') WHERE product_id=49;
UPDATE product_suppliers SET is_available=1,supplier_stock=30 WHERE supplier_id=6 AND product_id=50;
UPDATE products SET source_note=CONCAT(COALESCE(source_note,''),' ','[DEMO INVENTORY V1]',' Simulated store and supplier stock; not market availability.') WHERE product_id=50;
UPDATE product_suppliers SET is_available=1,supplier_stock=39 WHERE supplier_id=6 AND product_id=51;
UPDATE products SET source_note=CONCAT(COALESCE(source_note,''),' ','[DEMO INVENTORY V1]',' Simulated store and supplier stock; not market availability.') WHERE product_id=51;
UPDATE product_suppliers SET is_available=1,supplier_stock=63 WHERE supplier_id=6 AND product_id=52;
UPDATE products SET source_note=CONCAT(COALESCE(source_note,''),' ','[DEMO INVENTORY V1]',' Simulated store and supplier stock; not market availability.') WHERE product_id=52;
UPDATE product_suppliers SET is_available=1,supplier_stock=71 WHERE supplier_id=6 AND product_id=53;
UPDATE products SET source_note=CONCAT(COALESCE(source_note,''),' ','[DEMO INVENTORY V1]',' Simulated store and supplier stock; not market availability.') WHERE product_id=53;
UPDATE product_suppliers SET is_available=1,supplier_stock=56 WHERE supplier_id=6 AND product_id=54;
UPDATE products SET source_note=CONCAT(COALESCE(source_note,''),' ','[DEMO INVENTORY V1]',' Simulated store and supplier stock; not market availability.') WHERE product_id=54;
UPDATE product_suppliers SET is_available=1,supplier_stock=60 WHERE supplier_id=6 AND product_id=55;
UPDATE products SET source_note=CONCAT(COALESCE(source_note,''),' ','[DEMO INVENTORY V1]',' Simulated store and supplier stock; not market availability.') WHERE product_id=55;
UPDATE product_suppliers SET is_available=1,supplier_stock=60 WHERE supplier_id=6 AND product_id=56;
UPDATE products SET source_note=CONCAT(COALESCE(source_note,''),' ','[DEMO INVENTORY V1]',' Simulated store and supplier stock; not market availability.') WHERE product_id=56;
UPDATE product_suppliers SET is_available=1,supplier_stock=49 WHERE supplier_id=6 AND product_id=57;
UPDATE products SET source_note=CONCAT(COALESCE(source_note,''),' ','[DEMO INVENTORY V1]',' Simulated store and supplier stock; not market availability.') WHERE product_id=57;
UPDATE product_suppliers SET is_available=1,supplier_stock=68 WHERE supplier_id=6 AND product_id=58;
UPDATE products SET source_note=CONCAT(COALESCE(source_note,''),' ','[DEMO INVENTORY V1]',' Simulated store and supplier stock; not market availability.') WHERE product_id=58;
UPDATE product_suppliers SET is_available=1,supplier_stock=75 WHERE supplier_id=6 AND product_id=59;
UPDATE products SET source_note=CONCAT(COALESCE(source_note,''),' ','[DEMO INVENTORY V1]',' Simulated store and supplier stock; not market availability.') WHERE product_id=59;
UPDATE product_suppliers SET is_available=1,supplier_stock=75 WHERE supplier_id=6 AND product_id=60;
UPDATE products SET source_note=CONCAT(COALESCE(source_note,''),' ','[DEMO INVENTORY V1]',' Simulated store and supplier stock; not market availability.') WHERE product_id=60;
UPDATE product_suppliers SET is_available=1,supplier_stock=87 WHERE supplier_id=6 AND product_id=61;
UPDATE products SET source_note=CONCAT(COALESCE(source_note,''),' ','[DEMO INVENTORY V1]',' Simulated store and supplier stock; not market availability.') WHERE product_id=61;
UPDATE product_suppliers SET is_available=1,supplier_stock=50 WHERE supplier_id=6 AND product_id=62;
UPDATE products SET source_note=CONCAT(COALESCE(source_note,''),' ','[DEMO INVENTORY V1]',' Simulated store and supplier stock; not market availability.') WHERE product_id=62;
UPDATE product_suppliers SET is_available=1,supplier_stock=55 WHERE supplier_id=6 AND product_id=63;
UPDATE products SET source_note=CONCAT(COALESCE(source_note,''),' ','[DEMO INVENTORY V1]',' Simulated store and supplier stock; not market availability.') WHERE product_id=63;
UPDATE product_suppliers SET is_available=1,supplier_stock=18 WHERE supplier_id=6 AND product_id=64;
UPDATE products SET source_note=CONCAT(COALESCE(source_note,''),' ','[DEMO INVENTORY V1]',' Simulated store and supplier stock; not market availability.') WHERE product_id=64;
UPDATE product_suppliers SET is_available=1,supplier_stock=17 WHERE supplier_id=6 AND product_id=65;
UPDATE products SET source_note=CONCAT(COALESCE(source_note,''),' ','[DEMO INVENTORY V1]',' Simulated store and supplier stock; not market availability.') WHERE product_id=65;
UPDATE product_suppliers SET is_available=1,supplier_stock=46 WHERE supplier_id=6 AND product_id=66;
UPDATE products SET source_note=CONCAT(COALESCE(source_note,''),' ','[DEMO INVENTORY V1]',' Simulated store and supplier stock; not market availability.') WHERE product_id=66;
UPDATE product_suppliers SET is_available=1,supplier_stock=80 WHERE supplier_id=6 AND product_id=67;
UPDATE products SET source_note=CONCAT(COALESCE(source_note,''),' ','[DEMO INVENTORY V1]',' Simulated store and supplier stock; not market availability.') WHERE product_id=67;
UPDATE product_suppliers SET is_available=1,supplier_stock=40 WHERE supplier_id=6 AND product_id=69;
UPDATE products SET source_note=CONCAT(COALESCE(source_note,''),' ','[DEMO INVENTORY V1]',' Simulated store and supplier stock; not market availability.') WHERE product_id=69;
UPDATE product_suppliers SET is_available=1,supplier_stock=48 WHERE supplier_id=6 AND product_id=70;
UPDATE products SET source_note=CONCAT(COALESCE(source_note,''),' ','[DEMO INVENTORY V1]',' Simulated store and supplier stock; not market availability.') WHERE product_id=70;
UPDATE product_suppliers SET is_available=1,supplier_stock=55 WHERE supplier_id=6 AND product_id=71;
UPDATE products SET source_note=CONCAT(COALESCE(source_note,''),' ','[DEMO INVENTORY V1]',' Simulated store and supplier stock; not market availability.') WHERE product_id=71;
UPDATE product_suppliers SET is_available=1,supplier_stock=94 WHERE supplier_id=6 AND product_id=72;
UPDATE products SET source_note=CONCAT(COALESCE(source_note,''),' ','[DEMO INVENTORY V1]',' Simulated store and supplier stock; not market availability.') WHERE product_id=72;
UPDATE product_suppliers SET is_available=1,supplier_stock=54 WHERE supplier_id=6 AND product_id=73;
UPDATE products SET source_note=CONCAT(COALESCE(source_note,''),' ','[DEMO INVENTORY V1]',' Simulated store and supplier stock; not market availability.') WHERE product_id=73;
UPDATE product_suppliers SET is_available=1,supplier_stock=62 WHERE supplier_id=6 AND product_id=74;
UPDATE products SET source_note=CONCAT(COALESCE(source_note,''),' ','[DEMO INVENTORY V1]',' Simulated store and supplier stock; not market availability.') WHERE product_id=74;
UPDATE product_suppliers SET is_available=1,supplier_stock=93 WHERE supplier_id=6 AND product_id=75;
UPDATE products SET source_note=CONCAT(COALESCE(source_note,''),' ','[DEMO INVENTORY V1]',' Simulated store and supplier stock; not market availability.') WHERE product_id=75;
UPDATE product_suppliers SET is_available=1,supplier_stock=46 WHERE supplier_id=6 AND product_id=76;
UPDATE products SET source_note=CONCAT(COALESCE(source_note,''),' ','[DEMO INVENTORY V1]',' Simulated store and supplier stock; not market availability.') WHERE product_id=76;
UPDATE product_suppliers SET is_available=1,supplier_stock=41 WHERE supplier_id=6 AND product_id=77;
UPDATE products SET source_note=CONCAT(COALESCE(source_note,''),' ','[DEMO INVENTORY V1]',' Simulated store and supplier stock; not market availability.') WHERE product_id=77;
UPDATE product_suppliers SET is_available=1,supplier_stock=30 WHERE supplier_id=6 AND product_id=78;
UPDATE products SET source_note=CONCAT(COALESCE(source_note,''),' ','[DEMO INVENTORY V1]',' Simulated store and supplier stock; not market availability.') WHERE product_id=78;
UPDATE product_suppliers SET is_available=1,supplier_stock=60 WHERE supplier_id=6 AND product_id=79;
UPDATE products SET source_note=CONCAT(COALESCE(source_note,''),' ','[DEMO INVENTORY V1]',' Simulated store and supplier stock; not market availability.') WHERE product_id=79;
UPDATE product_suppliers SET is_available=1,supplier_stock=82 WHERE supplier_id=6 AND product_id=80;
UPDATE products SET source_note=CONCAT(COALESCE(source_note,''),' ','[DEMO INVENTORY V1]',' Simulated store and supplier stock; not market availability.') WHERE product_id=80;
UPDATE product_suppliers SET is_available=1,supplier_stock=43 WHERE supplier_id=6 AND product_id=81;
UPDATE products SET source_note=CONCAT(COALESCE(source_note,''),' ','[DEMO INVENTORY V1]',' Simulated store and supplier stock; not market availability.') WHERE product_id=81;
UPDATE product_suppliers SET is_available=1,supplier_stock=49 WHERE supplier_id=6 AND product_id=82;
UPDATE products SET source_note=CONCAT(COALESCE(source_note,''),' ','[DEMO INVENTORY V1]',' Simulated store and supplier stock; not market availability.') WHERE product_id=82;
UPDATE product_suppliers SET is_available=1,supplier_stock=26 WHERE supplier_id=6 AND product_id=83;
UPDATE products SET source_note=CONCAT(COALESCE(source_note,''),' ','[DEMO INVENTORY V1]',' Simulated store and supplier stock; not market availability.') WHERE product_id=83;
UPDATE product_suppliers SET is_available=1,supplier_stock=77 WHERE supplier_id=6 AND product_id=84;
UPDATE products SET source_note=CONCAT(COALESCE(source_note,''),' ','[DEMO INVENTORY V1]',' Simulated store and supplier stock; not market availability.') WHERE product_id=84;
UPDATE product_suppliers SET is_available=1,supplier_stock=47 WHERE supplier_id=6 AND product_id=85;
UPDATE products SET source_note=CONCAT(COALESCE(source_note,''),' ','[DEMO INVENTORY V1]',' Simulated store and supplier stock; not market availability.') WHERE product_id=85;
UPDATE product_suppliers SET is_available=1,supplier_stock=55 WHERE supplier_id=6 AND product_id=86;
UPDATE products SET source_note=CONCAT(COALESCE(source_note,''),' ','[DEMO INVENTORY V1]',' Simulated store and supplier stock; not market availability.') WHERE product_id=86;
UPDATE product_suppliers SET is_available=1,supplier_stock=88 WHERE supplier_id=6 AND product_id=87;
UPDATE products SET source_note=CONCAT(COALESCE(source_note,''),' ','[DEMO INVENTORY V1]',' Simulated store and supplier stock; not market availability.') WHERE product_id=87;
UPDATE product_suppliers SET is_available=1,supplier_stock=34 WHERE supplier_id=6 AND product_id=88;
UPDATE products SET source_note=CONCAT(COALESCE(source_note,''),' ','[DEMO INVENTORY V1]',' Simulated store and supplier stock; not market availability.') WHERE product_id=88;
UPDATE product_suppliers SET is_available=1,supplier_stock=35 WHERE supplier_id=6 AND product_id=89;
UPDATE products SET source_note=CONCAT(COALESCE(source_note,''),' ','[DEMO INVENTORY V1]',' Simulated store and supplier stock; not market availability.') WHERE product_id=89;
UPDATE product_suppliers SET is_available=1,supplier_stock=105 WHERE supplier_id=6 AND product_id=90;
UPDATE products SET source_note=CONCAT(COALESCE(source_note,''),' ','[DEMO INVENTORY V1]',' Simulated store and supplier stock; not market availability.') WHERE product_id=90;
UPDATE product_suppliers SET is_available=1,supplier_stock=68 WHERE supplier_id=6 AND product_id=91;
UPDATE products SET source_note=CONCAT(COALESCE(source_note,''),' ','[DEMO INVENTORY V1]',' Simulated store and supplier stock; not market availability.') WHERE product_id=91;
UPDATE product_suppliers SET is_available=1,supplier_stock=42 WHERE supplier_id=6 AND product_id=92;
UPDATE products SET source_note=CONCAT(COALESCE(source_note,''),' ','[DEMO INVENTORY V1]',' Simulated store and supplier stock; not market availability.') WHERE product_id=92;
UPDATE product_suppliers SET is_available=1,supplier_stock=60 WHERE supplier_id=6 AND product_id=93;
UPDATE products SET source_note=CONCAT(COALESCE(source_note,''),' ','[DEMO INVENTORY V1]',' Simulated store and supplier stock; not market availability.') WHERE product_id=93;
UPDATE product_suppliers SET is_available=1,supplier_stock=74 WHERE supplier_id=6 AND product_id=94;
UPDATE products SET source_note=CONCAT(COALESCE(source_note,''),' ','[DEMO INVENTORY V1]',' Simulated store and supplier stock; not market availability.') WHERE product_id=94;
UPDATE product_suppliers SET is_available=1,supplier_stock=74 WHERE supplier_id=6 AND product_id=95;
UPDATE products SET source_note=CONCAT(COALESCE(source_note,''),' ','[DEMO INVENTORY V1]',' Simulated store and supplier stock; not market availability.') WHERE product_id=95;
UPDATE product_suppliers SET is_available=1,supplier_stock=51 WHERE supplier_id=6 AND product_id=96;
UPDATE products SET source_note=CONCAT(COALESCE(source_note,''),' ','[DEMO INVENTORY V1]',' Simulated store and supplier stock; not market availability.') WHERE product_id=96;
UPDATE product_suppliers SET is_available=1,supplier_stock=99 WHERE supplier_id=6 AND product_id=97;
UPDATE products SET source_note=CONCAT(COALESCE(source_note,''),' ','[DEMO INVENTORY V1]',' Simulated store and supplier stock; not market availability.') WHERE product_id=97;
UPDATE product_suppliers SET is_available=1,supplier_stock=43 WHERE supplier_id=6 AND product_id=98;
UPDATE products SET source_note=CONCAT(COALESCE(source_note,''),' ','[DEMO INVENTORY V1]',' Simulated store and supplier stock; not market availability.') WHERE product_id=98;
UPDATE product_suppliers SET is_available=1,supplier_stock=17 WHERE supplier_id=6 AND product_id=99;
UPDATE products SET source_note=CONCAT(COALESCE(source_note,''),' ','[DEMO INVENTORY V1]',' Simulated store and supplier stock; not market availability.') WHERE product_id=99;
UPDATE product_suppliers SET is_available=1,supplier_stock=67 WHERE supplier_id=6 AND product_id=101;
UPDATE products SET source_note=CONCAT(COALESCE(source_note,''),' ','[DEMO INVENTORY V1]',' Simulated store and supplier stock; not market availability.') WHERE product_id=101;
UPDATE product_suppliers SET is_available=1,supplier_stock=34 WHERE supplier_id=6 AND product_id=102;
UPDATE products SET source_note=CONCAT(COALESCE(source_note,''),' ','[DEMO INVENTORY V1]',' Simulated store and supplier stock; not market availability.') WHERE product_id=102;
UPDATE product_suppliers SET is_available=1,supplier_stock=30 WHERE supplier_id=6 AND product_id=103;
UPDATE products SET source_note=CONCAT(COALESCE(source_note,''),' ','[DEMO INVENTORY V1]',' Simulated store and supplier stock; not market availability.') WHERE product_id=103;
UPDATE product_suppliers SET is_available=1,supplier_stock=18 WHERE supplier_id=6 AND product_id=104;
UPDATE products SET source_note=CONCAT(COALESCE(source_note,''),' ','[DEMO INVENTORY V1]',' Simulated store and supplier stock; not market availability.') WHERE product_id=104;
UPDATE product_suppliers SET is_available=1,supplier_stock=29 WHERE supplier_id=6 AND product_id=105;
UPDATE products SET source_note=CONCAT(COALESCE(source_note,''),' ','[DEMO INVENTORY V1]',' Simulated store and supplier stock; not market availability.') WHERE product_id=105;
UPDATE product_suppliers SET is_available=1,supplier_stock=24 WHERE supplier_id=6 AND product_id=106;
UPDATE products SET source_note=CONCAT(COALESCE(source_note,''),' ','[DEMO INVENTORY V1]',' Simulated store and supplier stock; not market availability.') WHERE product_id=106;
UPDATE product_suppliers SET is_available=1,supplier_stock=29 WHERE supplier_id=6 AND product_id=107;
UPDATE products SET source_note=CONCAT(COALESCE(source_note,''),' ','[DEMO INVENTORY V1]',' Simulated store and supplier stock; not market availability.') WHERE product_id=107;
UPDATE product_suppliers SET is_available=1,supplier_stock=25 WHERE supplier_id=6 AND product_id=108;
UPDATE products SET source_note=CONCAT(COALESCE(source_note,''),' ','[DEMO INVENTORY V1]',' Simulated store and supplier stock; not market availability.') WHERE product_id=108;
UPDATE product_suppliers SET is_available=1,supplier_stock=37 WHERE supplier_id=6 AND product_id=109;
UPDATE products SET source_note=CONCAT(COALESCE(source_note,''),' ','[DEMO INVENTORY V1]',' Simulated store and supplier stock; not market availability.') WHERE product_id=109;
UPDATE product_suppliers SET is_available=1,supplier_stock=15 WHERE supplier_id=6 AND product_id=110;
UPDATE products SET source_note=CONCAT(COALESCE(source_note,''),' ','[DEMO INVENTORY V1]',' Simulated store and supplier stock; not market availability.') WHERE product_id=110;
UPDATE product_suppliers SET is_available=1,supplier_stock=17 WHERE supplier_id=6 AND product_id=111;
UPDATE products SET source_note=CONCAT(COALESCE(source_note,''),' ','[DEMO INVENTORY V1]',' Simulated store and supplier stock; not market availability.') WHERE product_id=111;
UPDATE product_suppliers SET is_available=1,supplier_stock=20 WHERE supplier_id=6 AND product_id=112;
UPDATE products SET source_note=CONCAT(COALESCE(source_note,''),' ','[DEMO INVENTORY V1]',' Simulated store and supplier stock; not market availability.') WHERE product_id=112;
UPDATE product_suppliers SET is_available=1,supplier_stock=25 WHERE supplier_id=6 AND product_id=113;
UPDATE products SET source_note=CONCAT(COALESCE(source_note,''),' ','[DEMO INVENTORY V1]',' Simulated store and supplier stock; not market availability.') WHERE product_id=113;
UPDATE product_suppliers SET is_available=1,supplier_stock=22 WHERE supplier_id=6 AND product_id=114;
UPDATE products SET source_note=CONCAT(COALESCE(source_note,''),' ','[DEMO INVENTORY V1]',' Simulated store and supplier stock; not market availability.') WHERE product_id=114;
UPDATE product_suppliers SET is_available=1,supplier_stock=31 WHERE supplier_id=6 AND product_id=115;
UPDATE products SET source_note=CONCAT(COALESCE(source_note,''),' ','[DEMO INVENTORY V1]',' Simulated store and supplier stock; not market availability.') WHERE product_id=115;
UPDATE product_suppliers SET is_available=1,supplier_stock=26 WHERE supplier_id=6 AND product_id=116;
UPDATE products SET source_note=CONCAT(COALESCE(source_note,''),' ','[DEMO INVENTORY V1]',' Simulated store and supplier stock; not market availability.') WHERE product_id=116;
UPDATE product_suppliers SET is_available=1,supplier_stock=24 WHERE supplier_id=6 AND product_id=117;
UPDATE products SET source_note=CONCAT(COALESCE(source_note,''),' ','[DEMO INVENTORY V1]',' Simulated store and supplier stock; not market availability.') WHERE product_id=117;
UPDATE product_suppliers SET is_available=1,supplier_stock=27 WHERE supplier_id=6 AND product_id=118;
UPDATE products SET source_note=CONCAT(COALESCE(source_note,''),' ','[DEMO INVENTORY V1]',' Simulated store and supplier stock; not market availability.') WHERE product_id=118;
UPDATE product_suppliers SET is_available=1,supplier_stock=30 WHERE supplier_id=6 AND product_id=119;
UPDATE products SET source_note=CONCAT(COALESCE(source_note,''),' ','[DEMO INVENTORY V1]',' Simulated store and supplier stock; not market availability.') WHERE product_id=119;
UPDATE product_suppliers SET is_available=1,supplier_stock=53 WHERE supplier_id=6 AND product_id=120;
UPDATE products SET source_note=CONCAT(COALESCE(source_note,''),' ','[DEMO INVENTORY V1]',' Simulated store and supplier stock; not market availability.') WHERE product_id=120;
UPDATE product_suppliers SET is_available=1,supplier_stock=60 WHERE supplier_id=6 AND product_id=121;
UPDATE products SET source_note=CONCAT(COALESCE(source_note,''),' ','[DEMO INVENTORY V1]',' Simulated store and supplier stock; not market availability.') WHERE product_id=121;
UPDATE product_suppliers SET is_available=1,supplier_stock=47 WHERE supplier_id=6 AND product_id=122;
UPDATE products SET source_note=CONCAT(COALESCE(source_note,''),' ','[DEMO INVENTORY V1]',' Simulated store and supplier stock; not market availability.') WHERE product_id=122;
UPDATE product_suppliers SET is_available=1,supplier_stock=29 WHERE supplier_id=6 AND product_id=123;
UPDATE products SET source_note=CONCAT(COALESCE(source_note,''),' ','[DEMO INVENTORY V1]',' Simulated store and supplier stock; not market availability.') WHERE product_id=123;
UPDATE product_suppliers SET is_available=1,supplier_stock=74 WHERE supplier_id=6 AND product_id=124;
UPDATE products SET source_note=CONCAT(COALESCE(source_note,''),' ','[DEMO INVENTORY V1]',' Simulated store and supplier stock; not market availability.') WHERE product_id=124;
UPDATE product_suppliers SET is_available=1,supplier_stock=32 WHERE supplier_id=6 AND product_id=125;
UPDATE products SET source_note=CONCAT(COALESCE(source_note,''),' ','[DEMO INVENTORY V1]',' Simulated store and supplier stock; not market availability.') WHERE product_id=125;
UPDATE product_suppliers SET is_available=1,supplier_stock=87 WHERE supplier_id=6 AND product_id=126;
UPDATE products SET source_note=CONCAT(COALESCE(source_note,''),' ','[DEMO INVENTORY V1]',' Simulated store and supplier stock; not market availability.') WHERE product_id=126;
UPDATE product_suppliers SET is_available=1,supplier_stock=39 WHERE supplier_id=6 AND product_id=127;
UPDATE products SET source_note=CONCAT(COALESCE(source_note,''),' ','[DEMO INVENTORY V1]',' Simulated store and supplier stock; not market availability.') WHERE product_id=127;
UPDATE product_suppliers SET is_available=1,supplier_stock=100 WHERE supplier_id=6 AND product_id=128;
UPDATE products SET source_note=CONCAT(COALESCE(source_note,''),' ','[DEMO INVENTORY V1]',' Simulated store and supplier stock; not market availability.') WHERE product_id=128;
UPDATE product_suppliers SET is_available=1,supplier_stock=92 WHERE supplier_id=6 AND product_id=129;
UPDATE products SET source_note=CONCAT(COALESCE(source_note,''),' ','[DEMO INVENTORY V1]',' Simulated store and supplier stock; not market availability.') WHERE product_id=129;
UPDATE product_suppliers SET is_available=1,supplier_stock=65 WHERE supplier_id=6 AND product_id=130;
UPDATE products SET source_note=CONCAT(COALESCE(source_note,''),' ','[DEMO INVENTORY V1]',' Simulated store and supplier stock; not market availability.') WHERE product_id=130;
UPDATE product_suppliers SET is_available=1,supplier_stock=21 WHERE supplier_id=6 AND product_id=131;
UPDATE products SET source_note=CONCAT(COALESCE(source_note,''),' ','[DEMO INVENTORY V1]',' Simulated store and supplier stock; not market availability.') WHERE product_id=131;
UPDATE product_suppliers SET is_available=1,supplier_stock=24 WHERE supplier_id=6 AND product_id=132;
UPDATE products SET source_note=CONCAT(COALESCE(source_note,''),' ','[DEMO INVENTORY V1]',' Simulated store and supplier stock; not market availability.') WHERE product_id=132;
UPDATE product_suppliers SET is_available=1,supplier_stock=77 WHERE supplier_id=6 AND product_id=133;
UPDATE products SET source_note=CONCAT(COALESCE(source_note,''),' ','[DEMO INVENTORY V1]',' Simulated store and supplier stock; not market availability.') WHERE product_id=133;
UPDATE product_suppliers SET is_available=1,supplier_stock=34 WHERE supplier_id=6 AND product_id=134;
UPDATE products SET source_note=CONCAT(COALESCE(source_note,''),' ','[DEMO INVENTORY V1]',' Simulated store and supplier stock; not market availability.') WHERE product_id=134;
UPDATE product_suppliers SET is_available=1,supplier_stock=50 WHERE supplier_id=6 AND product_id=135;
UPDATE products SET source_note=CONCAT(COALESCE(source_note,''),' ','[DEMO INVENTORY V1]',' Simulated store and supplier stock; not market availability.') WHERE product_id=135;
INSERT INTO supplier_orders (supplier_order_id, supplier_id, created_by_admin_id) VALUES (4, 6, 1);
INSERT INTO supplier_order_items (supplier_order_id, product_id, quantity) VALUES (4, 23, 17);
INSERT INTO supplier_order_items (supplier_order_id, product_id, quantity) VALUES (4, 24, 30);
INSERT INTO supplier_order_items (supplier_order_id, product_id, quantity) VALUES (4, 25, 29);
INSERT INTO supplier_order_items (supplier_order_id, product_id, quantity) VALUES (4, 26, 40);
INSERT INTO supplier_order_items (supplier_order_id, product_id, quantity) VALUES (4, 27, 29);
INSERT INTO supplier_order_items (supplier_order_id, product_id, quantity) VALUES (4, 28, 14);
INSERT INTO supplier_order_items (supplier_order_id, product_id, quantity) VALUES (4, 29, 22);
INSERT INTO supplier_order_items (supplier_order_id, product_id, quantity) VALUES (4, 30, 25);
INSERT INTO supplier_order_items (supplier_order_id, product_id, quantity) VALUES (4, 31, 33);
INSERT INTO supplier_order_items (supplier_order_id, product_id, quantity) VALUES (4, 32, 29);
INSERT INTO supplier_order_items (supplier_order_id, product_id, quantity) VALUES (4, 33, 12);
INSERT INTO supplier_order_items (supplier_order_id, product_id, quantity) VALUES (4, 34, 38);
INSERT INTO supplier_order_items (supplier_order_id, product_id, quantity) VALUES (4, 35, 37);
INSERT INTO supplier_order_items (supplier_order_id, product_id, quantity) VALUES (4, 36, 39);
INSERT INTO supplier_order_items (supplier_order_id, product_id, quantity) VALUES (4, 37, 32);
INSERT INTO supplier_order_items (supplier_order_id, product_id, quantity) VALUES (4, 38, 32);
INSERT INTO supplier_order_items (supplier_order_id, product_id, quantity) VALUES (4, 39, 23);
INSERT INTO supplier_order_items (supplier_order_id, product_id, quantity) VALUES (4, 40, 33);
INSERT INTO supplier_order_items (supplier_order_id, product_id, quantity) VALUES (4, 41, 3);
INSERT INTO supplier_order_items (supplier_order_id, product_id, quantity) VALUES (4, 42, 24);
INSERT INTO supplier_order_items (supplier_order_id, product_id, quantity) VALUES (4, 43, 37);
INSERT INTO supplier_order_items (supplier_order_id, product_id, quantity) VALUES (4, 44, 30);
INSERT INTO supplier_order_items (supplier_order_id, product_id, quantity) VALUES (4, 45, 21);
INSERT INTO supplier_order_items (supplier_order_id, product_id, quantity) VALUES (4, 46, 21);
INSERT INTO supplier_order_items (supplier_order_id, product_id, quantity) VALUES (4, 47, 33);
INSERT INTO supplier_order_items (supplier_order_id, product_id, quantity) VALUES (4, 48, 23);
INSERT INTO supplier_order_items (supplier_order_id, product_id, quantity) VALUES (4, 49, 35);
INSERT INTO supplier_order_items (supplier_order_id, product_id, quantity) VALUES (4, 50, 13);
INSERT INTO supplier_order_items (supplier_order_id, product_id, quantity) VALUES (4, 51, 20);
INSERT INTO supplier_order_items (supplier_order_id, product_id, quantity) VALUES (4, 52, 12);
INSERT INTO supplier_order_items (supplier_order_id, product_id, quantity) VALUES (4, 53, 36);
INSERT INTO supplier_order_items (supplier_order_id, product_id, quantity) VALUES (4, 54, 1);
INSERT INTO supplier_order_items (supplier_order_id, product_id, quantity) VALUES (4, 55, 36);
INSERT INTO supplier_order_items (supplier_order_id, product_id, quantity) VALUES (4, 56, 28);
INSERT INTO supplier_order_items (supplier_order_id, product_id, quantity) VALUES (4, 57, 1);
INSERT INTO supplier_order_items (supplier_order_id, product_id, quantity) VALUES (4, 58, 18);
INSERT INTO supplier_order_items (supplier_order_id, product_id, quantity) VALUES (4, 59, 16);
INSERT INTO supplier_order_items (supplier_order_id, product_id, quantity) VALUES (4, 60, 21);
INSERT INTO supplier_order_items (supplier_order_id, product_id, quantity) VALUES (4, 61, 37);
INSERT INTO supplier_order_items (supplier_order_id, product_id, quantity) VALUES (4, 62, 27);
INSERT INTO supplier_order_items (supplier_order_id, product_id, quantity) VALUES (4, 63, 34);
INSERT INTO supplier_order_items (supplier_order_id, product_id, quantity) VALUES (4, 64, 1);
INSERT INTO supplier_order_items (supplier_order_id, product_id, quantity) VALUES (4, 65, 2);
INSERT INTO supplier_order_items (supplier_order_id, product_id, quantity) VALUES (4, 66, 27);
INSERT INTO supplier_order_items (supplier_order_id, product_id, quantity) VALUES (4, 67, 33);
INSERT INTO supplier_order_items (supplier_order_id, product_id, quantity) VALUES (4, 69, 9);
INSERT INTO supplier_order_items (supplier_order_id, product_id, quantity) VALUES (4, 70, 7);
INSERT INTO supplier_order_items (supplier_order_id, product_id, quantity) VALUES (4, 71, 2);
INSERT INTO supplier_order_items (supplier_order_id, product_id, quantity) VALUES (4, 72, 34);
INSERT INTO supplier_order_items (supplier_order_id, product_id, quantity) VALUES (4, 73, 18);
INSERT INTO supplier_order_items (supplier_order_id, product_id, quantity) VALUES (4, 75, 30);
INSERT INTO supplier_order_items (supplier_order_id, product_id, quantity) VALUES (4, 76, 25);
INSERT INTO supplier_order_items (supplier_order_id, product_id, quantity) VALUES (4, 77, 25);
INSERT INTO supplier_order_items (supplier_order_id, product_id, quantity) VALUES (4, 78, 5);
INSERT INTO supplier_order_items (supplier_order_id, product_id, quantity) VALUES (4, 80, 13);
INSERT INTO supplier_order_items (supplier_order_id, product_id, quantity) VALUES (4, 81, 2);
INSERT INTO supplier_order_items (supplier_order_id, product_id, quantity) VALUES (4, 82, 5);
INSERT INTO supplier_order_items (supplier_order_id, product_id, quantity) VALUES (4, 83, 14);
INSERT INTO supplier_order_items (supplier_order_id, product_id, quantity) VALUES (4, 84, 17);
INSERT INTO supplier_order_items (supplier_order_id, product_id, quantity) VALUES (4, 85, 1);
INSERT INTO supplier_order_items (supplier_order_id, product_id, quantity) VALUES (4, 86, 33);
INSERT INTO supplier_order_items (supplier_order_id, product_id, quantity) VALUES (4, 87, 21);
INSERT INTO supplier_order_items (supplier_order_id, product_id, quantity) VALUES (4, 88, 18);
INSERT INTO supplier_order_items (supplier_order_id, product_id, quantity) VALUES (4, 89, 11);
INSERT INTO supplier_order_items (supplier_order_id, product_id, quantity) VALUES (4, 90, 36);
INSERT INTO supplier_order_items (supplier_order_id, product_id, quantity) VALUES (4, 91, 17);
INSERT INTO supplier_order_items (supplier_order_id, product_id, quantity) VALUES (4, 92, 11);
INSERT INTO supplier_order_items (supplier_order_id, product_id, quantity) VALUES (4, 93, 21);
INSERT INTO supplier_order_items (supplier_order_id, product_id, quantity) VALUES (4, 94, 10);
INSERT INTO supplier_order_items (supplier_order_id, product_id, quantity) VALUES (4, 95, 14);
INSERT INTO supplier_order_items (supplier_order_id, product_id, quantity) VALUES (4, 96, 16);
INSERT INTO supplier_order_items (supplier_order_id, product_id, quantity) VALUES (4, 97, 29);
INSERT INTO supplier_order_items (supplier_order_id, product_id, quantity) VALUES (4, 98, 5);
INSERT INTO supplier_order_items (supplier_order_id, product_id, quantity) VALUES (4, 101, 3);
INSERT INTO supplier_order_items (supplier_order_id, product_id, quantity) VALUES (4, 102, 10);
INSERT INTO supplier_order_items (supplier_order_id, product_id, quantity) VALUES (4, 103, 14);
INSERT INTO supplier_order_items (supplier_order_id, product_id, quantity) VALUES (4, 104, 6);
INSERT INTO supplier_order_items (supplier_order_id, product_id, quantity) VALUES (4, 105, 11);
INSERT INTO supplier_order_items (supplier_order_id, product_id, quantity) VALUES (4, 106, 13);
INSERT INTO supplier_order_items (supplier_order_id, product_id, quantity) VALUES (4, 107, 13);
INSERT INTO supplier_order_items (supplier_order_id, product_id, quantity) VALUES (4, 108, 8);
INSERT INTO supplier_order_items (supplier_order_id, product_id, quantity) VALUES (4, 109, 14);
INSERT INTO supplier_order_items (supplier_order_id, product_id, quantity) VALUES (4, 110, 6);
INSERT INTO supplier_order_items (supplier_order_id, product_id, quantity) VALUES (4, 112, 4);
INSERT INTO supplier_order_items (supplier_order_id, product_id, quantity) VALUES (4, 113, 8);
INSERT INTO supplier_order_items (supplier_order_id, product_id, quantity) VALUES (4, 114, 9);
INSERT INTO supplier_order_items (supplier_order_id, product_id, quantity) VALUES (4, 115, 9);
INSERT INTO supplier_order_items (supplier_order_id, product_id, quantity) VALUES (4, 116, 4);
INSERT INTO supplier_order_items (supplier_order_id, product_id, quantity) VALUES (4, 117, 13);
INSERT INTO supplier_order_items (supplier_order_id, product_id, quantity) VALUES (4, 118, 14);
INSERT INTO supplier_order_items (supplier_order_id, product_id, quantity) VALUES (4, 119, 12);
INSERT INTO supplier_order_items (supplier_order_id, product_id, quantity) VALUES (4, 120, 39);
INSERT INTO supplier_order_items (supplier_order_id, product_id, quantity) VALUES (4, 121, 22);
INSERT INTO supplier_order_items (supplier_order_id, product_id, quantity) VALUES (4, 122, 5);
INSERT INTO supplier_order_items (supplier_order_id, product_id, quantity) VALUES (4, 123, 19);
INSERT INTO supplier_order_items (supplier_order_id, product_id, quantity) VALUES (4, 124, 12);
INSERT INTO supplier_order_items (supplier_order_id, product_id, quantity) VALUES (4, 125, 22);
INSERT INTO supplier_order_items (supplier_order_id, product_id, quantity) VALUES (4, 126, 24);
INSERT INTO supplier_order_items (supplier_order_id, product_id, quantity) VALUES (4, 127, 24);
INSERT INTO supplier_order_items (supplier_order_id, product_id, quantity) VALUES (4, 128, 36);
INSERT INTO supplier_order_items (supplier_order_id, product_id, quantity) VALUES (4, 129, 29);
INSERT INTO supplier_order_items (supplier_order_id, product_id, quantity) VALUES (4, 130, 18);
INSERT INTO supplier_order_items (supplier_order_id, product_id, quantity) VALUES (4, 131, 11);
INSERT INTO supplier_order_items (supplier_order_id, product_id, quantity) VALUES (4, 132, 15);
INSERT INTO supplier_order_items (supplier_order_id, product_id, quantity) VALUES (4, 133, 33);
INSERT INTO supplier_order_items (supplier_order_id, product_id, quantity) VALUES (4, 134, 13);
INSERT INTO supplier_order_items (supplier_order_id, product_id, quantity) VALUES (4, 135, 28);
UPDATE supplier_orders SET approved_at=NOW(),approved_by_supplier_id=20 WHERE supplier_order_id=4;
UPDATE product_suppliers SET supplier_stock=supplier_stock-17 WHERE supplier_id=6 AND product_id=23;
UPDATE product_suppliers SET supplier_stock=supplier_stock-30 WHERE supplier_id=6 AND product_id=24;
UPDATE product_suppliers SET supplier_stock=supplier_stock-29 WHERE supplier_id=6 AND product_id=25;
UPDATE product_suppliers SET supplier_stock=supplier_stock-40 WHERE supplier_id=6 AND product_id=26;
UPDATE product_suppliers SET supplier_stock=supplier_stock-29 WHERE supplier_id=6 AND product_id=27;
UPDATE product_suppliers SET supplier_stock=supplier_stock-14 WHERE supplier_id=6 AND product_id=28;
UPDATE product_suppliers SET supplier_stock=supplier_stock-22 WHERE supplier_id=6 AND product_id=29;
UPDATE product_suppliers SET supplier_stock=supplier_stock-25 WHERE supplier_id=6 AND product_id=30;
UPDATE product_suppliers SET supplier_stock=supplier_stock-33 WHERE supplier_id=6 AND product_id=31;
UPDATE product_suppliers SET supplier_stock=supplier_stock-29 WHERE supplier_id=6 AND product_id=32;
UPDATE product_suppliers SET supplier_stock=supplier_stock-12 WHERE supplier_id=6 AND product_id=33;
UPDATE product_suppliers SET supplier_stock=supplier_stock-38 WHERE supplier_id=6 AND product_id=34;
UPDATE product_suppliers SET supplier_stock=supplier_stock-37 WHERE supplier_id=6 AND product_id=35;
UPDATE product_suppliers SET supplier_stock=supplier_stock-39 WHERE supplier_id=6 AND product_id=36;
UPDATE product_suppliers SET supplier_stock=supplier_stock-32 WHERE supplier_id=6 AND product_id=37;
UPDATE product_suppliers SET supplier_stock=supplier_stock-32 WHERE supplier_id=6 AND product_id=38;
UPDATE product_suppliers SET supplier_stock=supplier_stock-23 WHERE supplier_id=6 AND product_id=39;
UPDATE product_suppliers SET supplier_stock=supplier_stock-33 WHERE supplier_id=6 AND product_id=40;
UPDATE product_suppliers SET supplier_stock=supplier_stock-3 WHERE supplier_id=6 AND product_id=41;
UPDATE product_suppliers SET supplier_stock=supplier_stock-24 WHERE supplier_id=6 AND product_id=42;
UPDATE product_suppliers SET supplier_stock=supplier_stock-37 WHERE supplier_id=6 AND product_id=43;
UPDATE product_suppliers SET supplier_stock=supplier_stock-30 WHERE supplier_id=6 AND product_id=44;
UPDATE product_suppliers SET supplier_stock=supplier_stock-21 WHERE supplier_id=6 AND product_id=45;
UPDATE product_suppliers SET supplier_stock=supplier_stock-21 WHERE supplier_id=6 AND product_id=46;
UPDATE product_suppliers SET supplier_stock=supplier_stock-33 WHERE supplier_id=6 AND product_id=47;
UPDATE product_suppliers SET supplier_stock=supplier_stock-23 WHERE supplier_id=6 AND product_id=48;
UPDATE product_suppliers SET supplier_stock=supplier_stock-35 WHERE supplier_id=6 AND product_id=49;
UPDATE product_suppliers SET supplier_stock=supplier_stock-13 WHERE supplier_id=6 AND product_id=50;
UPDATE product_suppliers SET supplier_stock=supplier_stock-20 WHERE supplier_id=6 AND product_id=51;
UPDATE product_suppliers SET supplier_stock=supplier_stock-12 WHERE supplier_id=6 AND product_id=52;
UPDATE product_suppliers SET supplier_stock=supplier_stock-36 WHERE supplier_id=6 AND product_id=53;
UPDATE product_suppliers SET supplier_stock=supplier_stock-1 WHERE supplier_id=6 AND product_id=54;
UPDATE product_suppliers SET supplier_stock=supplier_stock-36 WHERE supplier_id=6 AND product_id=55;
UPDATE product_suppliers SET supplier_stock=supplier_stock-28 WHERE supplier_id=6 AND product_id=56;
UPDATE product_suppliers SET supplier_stock=supplier_stock-1 WHERE supplier_id=6 AND product_id=57;
UPDATE product_suppliers SET supplier_stock=supplier_stock-18 WHERE supplier_id=6 AND product_id=58;
UPDATE product_suppliers SET supplier_stock=supplier_stock-16 WHERE supplier_id=6 AND product_id=59;
UPDATE product_suppliers SET supplier_stock=supplier_stock-21 WHERE supplier_id=6 AND product_id=60;
UPDATE product_suppliers SET supplier_stock=supplier_stock-37 WHERE supplier_id=6 AND product_id=61;
UPDATE product_suppliers SET supplier_stock=supplier_stock-27 WHERE supplier_id=6 AND product_id=62;
UPDATE product_suppliers SET supplier_stock=supplier_stock-34 WHERE supplier_id=6 AND product_id=63;
UPDATE product_suppliers SET supplier_stock=supplier_stock-1 WHERE supplier_id=6 AND product_id=64;
UPDATE product_suppliers SET supplier_stock=supplier_stock-2 WHERE supplier_id=6 AND product_id=65;
UPDATE product_suppliers SET supplier_stock=supplier_stock-27 WHERE supplier_id=6 AND product_id=66;
UPDATE product_suppliers SET supplier_stock=supplier_stock-33 WHERE supplier_id=6 AND product_id=67;
UPDATE product_suppliers SET supplier_stock=supplier_stock-9 WHERE supplier_id=6 AND product_id=69;
UPDATE product_suppliers SET supplier_stock=supplier_stock-7 WHERE supplier_id=6 AND product_id=70;
UPDATE product_suppliers SET supplier_stock=supplier_stock-2 WHERE supplier_id=6 AND product_id=71;
UPDATE product_suppliers SET supplier_stock=supplier_stock-34 WHERE supplier_id=6 AND product_id=72;
UPDATE product_suppliers SET supplier_stock=supplier_stock-18 WHERE supplier_id=6 AND product_id=73;
UPDATE product_suppliers SET supplier_stock=supplier_stock-30 WHERE supplier_id=6 AND product_id=75;
UPDATE product_suppliers SET supplier_stock=supplier_stock-25 WHERE supplier_id=6 AND product_id=76;
UPDATE product_suppliers SET supplier_stock=supplier_stock-25 WHERE supplier_id=6 AND product_id=77;
UPDATE product_suppliers SET supplier_stock=supplier_stock-5 WHERE supplier_id=6 AND product_id=78;
UPDATE product_suppliers SET supplier_stock=supplier_stock-13 WHERE supplier_id=6 AND product_id=80;
UPDATE product_suppliers SET supplier_stock=supplier_stock-2 WHERE supplier_id=6 AND product_id=81;
UPDATE product_suppliers SET supplier_stock=supplier_stock-5 WHERE supplier_id=6 AND product_id=82;
UPDATE product_suppliers SET supplier_stock=supplier_stock-14 WHERE supplier_id=6 AND product_id=83;
UPDATE product_suppliers SET supplier_stock=supplier_stock-17 WHERE supplier_id=6 AND product_id=84;
UPDATE product_suppliers SET supplier_stock=supplier_stock-1 WHERE supplier_id=6 AND product_id=85;
UPDATE product_suppliers SET supplier_stock=supplier_stock-33 WHERE supplier_id=6 AND product_id=86;
UPDATE product_suppliers SET supplier_stock=supplier_stock-21 WHERE supplier_id=6 AND product_id=87;
UPDATE product_suppliers SET supplier_stock=supplier_stock-18 WHERE supplier_id=6 AND product_id=88;
UPDATE product_suppliers SET supplier_stock=supplier_stock-11 WHERE supplier_id=6 AND product_id=89;
UPDATE product_suppliers SET supplier_stock=supplier_stock-36 WHERE supplier_id=6 AND product_id=90;
UPDATE product_suppliers SET supplier_stock=supplier_stock-17 WHERE supplier_id=6 AND product_id=91;
UPDATE product_suppliers SET supplier_stock=supplier_stock-11 WHERE supplier_id=6 AND product_id=92;
UPDATE product_suppliers SET supplier_stock=supplier_stock-21 WHERE supplier_id=6 AND product_id=93;
UPDATE product_suppliers SET supplier_stock=supplier_stock-10 WHERE supplier_id=6 AND product_id=94;
UPDATE product_suppliers SET supplier_stock=supplier_stock-14 WHERE supplier_id=6 AND product_id=95;
UPDATE product_suppliers SET supplier_stock=supplier_stock-16 WHERE supplier_id=6 AND product_id=96;
UPDATE product_suppliers SET supplier_stock=supplier_stock-29 WHERE supplier_id=6 AND product_id=97;
UPDATE product_suppliers SET supplier_stock=supplier_stock-5 WHERE supplier_id=6 AND product_id=98;
UPDATE product_suppliers SET supplier_stock=supplier_stock-3 WHERE supplier_id=6 AND product_id=101;
UPDATE product_suppliers SET supplier_stock=supplier_stock-10 WHERE supplier_id=6 AND product_id=102;
UPDATE product_suppliers SET supplier_stock=supplier_stock-14 WHERE supplier_id=6 AND product_id=103;
UPDATE product_suppliers SET supplier_stock=supplier_stock-6 WHERE supplier_id=6 AND product_id=104;
UPDATE product_suppliers SET supplier_stock=supplier_stock-11 WHERE supplier_id=6 AND product_id=105;
UPDATE product_suppliers SET supplier_stock=supplier_stock-13 WHERE supplier_id=6 AND product_id=106;
UPDATE product_suppliers SET supplier_stock=supplier_stock-13 WHERE supplier_id=6 AND product_id=107;
UPDATE product_suppliers SET supplier_stock=supplier_stock-8 WHERE supplier_id=6 AND product_id=108;
UPDATE product_suppliers SET supplier_stock=supplier_stock-14 WHERE supplier_id=6 AND product_id=109;
UPDATE product_suppliers SET supplier_stock=supplier_stock-6 WHERE supplier_id=6 AND product_id=110;
UPDATE product_suppliers SET supplier_stock=supplier_stock-4 WHERE supplier_id=6 AND product_id=112;
UPDATE product_suppliers SET supplier_stock=supplier_stock-8 WHERE supplier_id=6 AND product_id=113;
UPDATE product_suppliers SET supplier_stock=supplier_stock-9 WHERE supplier_id=6 AND product_id=114;
UPDATE product_suppliers SET supplier_stock=supplier_stock-9 WHERE supplier_id=6 AND product_id=115;
UPDATE product_suppliers SET supplier_stock=supplier_stock-4 WHERE supplier_id=6 AND product_id=116;
UPDATE product_suppliers SET supplier_stock=supplier_stock-13 WHERE supplier_id=6 AND product_id=117;
UPDATE product_suppliers SET supplier_stock=supplier_stock-14 WHERE supplier_id=6 AND product_id=118;
UPDATE product_suppliers SET supplier_stock=supplier_stock-12 WHERE supplier_id=6 AND product_id=119;
UPDATE product_suppliers SET supplier_stock=supplier_stock-39 WHERE supplier_id=6 AND product_id=120;
UPDATE product_suppliers SET supplier_stock=supplier_stock-22 WHERE supplier_id=6 AND product_id=121;
UPDATE product_suppliers SET supplier_stock=supplier_stock-5 WHERE supplier_id=6 AND product_id=122;
UPDATE product_suppliers SET supplier_stock=supplier_stock-19 WHERE supplier_id=6 AND product_id=123;
UPDATE product_suppliers SET supplier_stock=supplier_stock-12 WHERE supplier_id=6 AND product_id=124;
UPDATE product_suppliers SET supplier_stock=supplier_stock-22 WHERE supplier_id=6 AND product_id=125;
UPDATE product_suppliers SET supplier_stock=supplier_stock-24 WHERE supplier_id=6 AND product_id=126;
UPDATE product_suppliers SET supplier_stock=supplier_stock-24 WHERE supplier_id=6 AND product_id=127;
UPDATE product_suppliers SET supplier_stock=supplier_stock-36 WHERE supplier_id=6 AND product_id=128;
UPDATE product_suppliers SET supplier_stock=supplier_stock-29 WHERE supplier_id=6 AND product_id=129;
UPDATE product_suppliers SET supplier_stock=supplier_stock-18 WHERE supplier_id=6 AND product_id=130;
UPDATE product_suppliers SET supplier_stock=supplier_stock-11 WHERE supplier_id=6 AND product_id=131;
UPDATE product_suppliers SET supplier_stock=supplier_stock-15 WHERE supplier_id=6 AND product_id=132;
UPDATE product_suppliers SET supplier_stock=supplier_stock-33 WHERE supplier_id=6 AND product_id=133;
UPDATE product_suppliers SET supplier_stock=supplier_stock-13 WHERE supplier_id=6 AND product_id=134;
UPDATE product_suppliers SET supplier_stock=supplier_stock-28 WHERE supplier_id=6 AND product_id=135;
UPDATE supplier_orders SET received_date=NOW(),received_by_admin_id=1 WHERE supplier_order_id=4;

COMMIT;
