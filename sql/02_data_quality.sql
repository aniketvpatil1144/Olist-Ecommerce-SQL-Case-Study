-- Data-quality checks before any analysis
USE olist;

-- Q01: Date range and order status mix
SELECT MIN(order_purchase_timestamp) AS first_order,
       MAX(order_purchase_timestamp) AS last_order,
       COUNT(*)                      AS orders,
       SUM(order_status = 'delivered')                         AS delivered,
       SUM(order_status IN ('canceled', 'unavailable'))        AS canceled_or_unavailable
FROM orders;

-- Q02: Missing values that matter
SELECT SUM(order_status = 'delivered' AND order_delivered_customer_date IS NULL) AS delivered_without_date,
       SUM(order_approved_at IS NULL)                                           AS not_approved,
       (SELECT COUNT(*) FROM products WHERE product_category_name IS NULL)      AS products_without_category,
       (SELECT COUNT(*) FROM order_reviews WHERE review_comment_message IS NULL) AS reviews_without_text
FROM orders;

-- Q03: Orphans and duplicates (orphans and zero prices should be 0 – repeated review_ids are a known quirk – one review can cover several orders)
SELECT (SELECT COUNT(*) FROM order_items i LEFT JOIN orders o USING (order_id) WHERE o.order_id IS NULL)       AS items_without_order,
       (SELECT COUNT(*) FROM orders o LEFT JOIN customers c USING (customer_id) WHERE c.customer_id IS NULL)   AS orders_without_customer,
       (SELECT COUNT(*) - COUNT(DISTINCT review_id) FROM order_reviews)                                       AS duplicate_review_ids,
       (SELECT COUNT(*) FROM order_items WHERE price <= 0)                                                    AS zero_price_items;
