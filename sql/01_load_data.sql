-- Load the CSVs (run from the repo folder after unzipping data/olist_data.zip into data/)
-- Needs: mysql --local-infile=1 -u root -p olist < sql/01_load_data.sql
USE olist;
SET GLOBAL local_infile = 1;

LOAD DATA LOCAL INFILE 'data/olist_customers_dataset.csv' INTO TABLE customers
FIELDS TERMINATED BY ',' OPTIONALLY ENCLOSED BY '"' ESCAPED BY '' LINES TERMINATED BY '\n' IGNORE 1 LINES;

LOAD DATA LOCAL INFILE 'data/olist_sellers_dataset.csv' INTO TABLE sellers
FIELDS TERMINATED BY ',' OPTIONALLY ENCLOSED BY '"' ESCAPED BY '' LINES TERMINATED BY '\n' IGNORE 1 LINES;

LOAD DATA LOCAL INFILE 'data/product_category_name_translation.csv' INTO TABLE category_translation
FIELDS TERMINATED BY ',' OPTIONALLY ENCLOSED BY '"' ESCAPED BY '' LINES TERMINATED BY '\n' IGNORE 1 LINES
(product_category_name, @en)
SET product_category_name_english = TRIM(TRAILING '\r' FROM @en);   -- this file has Windows line endings

LOAD DATA LOCAL INFILE 'data/olist_products_dataset.csv' INTO TABLE products
FIELDS TERMINATED BY ',' OPTIONALLY ENCLOSED BY '"' ESCAPED BY '' LINES TERMINATED BY '\n' IGNORE 1 LINES
(product_id, @cat, @nl, @dl, @ph, @w, @l, @h, @wd)
SET product_category_name      = NULLIF(@cat, ''),
    product_name_lenght        = NULLIF(@nl, ''),
    product_description_lenght = NULLIF(@dl, ''),
    product_photos_qty         = NULLIF(@ph, ''),
    product_weight_g           = NULLIF(@w, ''),
    product_length_cm          = NULLIF(@l, ''),
    product_height_cm          = NULLIF(@h, ''),
    product_width_cm           = NULLIF(TRIM(TRAILING '\r' FROM @wd), '');

LOAD DATA LOCAL INFILE 'data/olist_orders_dataset.csv' INTO TABLE orders
FIELDS TERMINATED BY ',' OPTIONALLY ENCLOSED BY '"' ESCAPED BY '' LINES TERMINATED BY '\n' IGNORE 1 LINES
(order_id, customer_id, order_status, @p, @a, @c, @d, @e)
SET order_purchase_timestamp      = NULLIF(@p, ''),
    order_approved_at             = NULLIF(@a, ''),
    order_delivered_carrier_date  = NULLIF(@c, ''),
    order_delivered_customer_date = NULLIF(@d, ''),
    order_estimated_delivery_date = NULLIF(TRIM(TRAILING '\r' FROM @e), '');

LOAD DATA LOCAL INFILE 'data/olist_order_items_dataset.csv' INTO TABLE order_items
FIELDS TERMINATED BY ',' OPTIONALLY ENCLOSED BY '"' ESCAPED BY '' LINES TERMINATED BY '\n' IGNORE 1 LINES;

LOAD DATA LOCAL INFILE 'data/olist_order_payments_dataset.csv' INTO TABLE order_payments
FIELDS TERMINATED BY ',' OPTIONALLY ENCLOSED BY '"' ESCAPED BY '' LINES TERMINATED BY '\n' IGNORE 1 LINES;

LOAD DATA LOCAL INFILE 'data/olist_order_reviews_dataset.csv' INTO TABLE order_reviews
FIELDS TERMINATED BY ',' OPTIONALLY ENCLOSED BY '"' ESCAPED BY '' LINES TERMINATED BY '\n' IGNORE 1 LINES
(review_id, order_id, review_score, @t, @m, @c, @a)
SET review_comment_title    = NULLIF(@t, ''),
    review_comment_message  = NULLIF(@m, ''),
    review_creation_date    = NULLIF(@c, ''),
    review_answer_timestamp = NULLIF(TRIM(TRAILING '\r' FROM @a), '');

-- Row counts – should be 99441 / 3095 / 71 / 32951 / 99441 / 112650 / 103886 / 99224
SELECT 'customers' t, COUNT(*) n FROM customers UNION ALL SELECT 'sellers', COUNT(*) FROM sellers
UNION ALL SELECT 'category_translation', COUNT(*) FROM category_translation UNION ALL SELECT 'products', COUNT(*) FROM products
UNION ALL SELECT 'orders', COUNT(*) FROM orders UNION ALL SELECT 'order_items', COUNT(*) FROM order_items
UNION ALL SELECT 'order_payments', COUNT(*) FROM order_payments UNION ALL SELECT 'order_reviews', COUNT(*) FROM order_reviews;
