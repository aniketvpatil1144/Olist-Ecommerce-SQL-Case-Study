-- Olist Brazilian E-commerce · MySQL 8 schema
-- 8 tables, ~550k rows. Run: mysql -u root -p < sql/00_create_schema.sql
DROP DATABASE IF EXISTS olist;
CREATE DATABASE olist CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci;
USE olist;

CREATE TABLE customers (
  customer_id              CHAR(32) PRIMARY KEY,      -- one per order
  customer_unique_id       CHAR(32) NOT NULL,         -- the real person
  customer_zip_code_prefix CHAR(5),
  customer_city            VARCHAR(64),
  customer_state           CHAR(2),
  INDEX ix_cust_unique (customer_unique_id)
);

CREATE TABLE sellers (
  seller_id              CHAR(32) PRIMARY KEY,
  seller_zip_code_prefix CHAR(5),
  seller_city            VARCHAR(64),
  seller_state           CHAR(2)
);

CREATE TABLE category_translation (
  product_category_name         VARCHAR(64) PRIMARY KEY,
  product_category_name_english VARCHAR(64)
);

CREATE TABLE products (
  product_id                 CHAR(32) PRIMARY KEY,
  product_category_name      VARCHAR(64),
  product_name_lenght        INT,
  product_description_lenght INT,
  product_photos_qty         INT,
  product_weight_g           INT,
  product_length_cm          INT,
  product_height_cm          INT,
  product_width_cm           INT
);

CREATE TABLE orders (
  order_id                      CHAR(32) PRIMARY KEY,
  customer_id                   CHAR(32) NOT NULL,
  order_status                  VARCHAR(16),
  order_purchase_timestamp      DATETIME,
  order_approved_at             DATETIME,
  order_delivered_carrier_date  DATETIME,
  order_delivered_customer_date DATETIME,
  order_estimated_delivery_date DATETIME,
  INDEX ix_orders_customer (customer_id),
  INDEX ix_orders_purchase (order_purchase_timestamp)
);

CREATE TABLE order_items (
  order_id            CHAR(32),
  order_item_id       INT,
  product_id          CHAR(32),
  seller_id           CHAR(32),
  shipping_limit_date DATETIME,
  price               DECIMAL(10,2),
  freight_value       DECIMAL(10,2),
  PRIMARY KEY (order_id, order_item_id),
  INDEX ix_items_product (product_id),
  INDEX ix_items_seller (seller_id)
);

CREATE TABLE order_payments (
  order_id             CHAR(32),
  payment_sequential   INT,
  payment_type         VARCHAR(16),
  payment_installments INT,
  payment_value        DECIMAL(10,2),
  PRIMARY KEY (order_id, payment_sequential)
);

CREATE TABLE order_reviews (
  review_id               CHAR(32),
  order_id                CHAR(32),
  review_score            TINYINT,
  review_comment_title    VARCHAR(255),
  review_comment_message  TEXT,
  review_creation_date    DATETIME,
  review_answer_timestamp DATETIME,
  INDEX ix_reviews_order (order_id)
);
