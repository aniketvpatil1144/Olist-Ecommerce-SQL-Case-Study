-- Customers: repeat purchases and monthly cohort retention
-- customer_id is created per order; customer_unique_id is the real person.
USE olist;

-- Q08: How many customers come back?
WITH per_customer AS (
    SELECT c.customer_unique_id, COUNT(DISTINCT o.order_id) AS orders
    FROM orders o JOIN customers c ON c.customer_id = o.customer_id
    WHERE o.order_status = 'delivered'
    GROUP BY c.customer_unique_id
)
SELECT COUNT(*)                                   AS customers,
       SUM(orders >= 2)                           AS repeat_customers,
       ROUND(100 * SUM(orders >= 2) / COUNT(*), 2) AS repeat_rate_pct,
       MAX(orders)                                AS max_orders_one_customer
FROM per_customer;

-- Q09: Monthly cohort retention – % of each first-purchase cohort that buys again in month 1, 2, 3, 6
WITH firsts AS (
    SELECT c.customer_unique_id,
           MIN(DATE_FORMAT(o.order_purchase_timestamp, '%Y-%m-01')) AS cohort
    FROM orders o JOIN customers c ON c.customer_id = o.customer_id
    WHERE o.order_status = 'delivered'
    GROUP BY c.customer_unique_id
),
activity AS (
    SELECT DISTINCT f.customer_unique_id, f.cohort,
           TIMESTAMPDIFF(MONTH, f.cohort, DATE_FORMAT(o.order_purchase_timestamp, '%Y-%m-01')) AS month_n
    FROM firsts f
    JOIN customers c ON c.customer_unique_id = f.customer_unique_id
    JOIN orders o    ON o.customer_id = c.customer_id AND o.order_status = 'delivered'
)
SELECT DATE_FORMAT(cohort, '%Y-%m')                                        AS cohort,
       COUNT(DISTINCT CASE WHEN month_n = 0 THEN customer_unique_id END) AS cohort_size,
       ROUND(100 * COUNT(DISTINCT CASE WHEN month_n = 1 THEN customer_unique_id END)
             / COUNT(DISTINCT CASE WHEN month_n = 0 THEN customer_unique_id END), 2) AS m1_pct,
       ROUND(100 * COUNT(DISTINCT CASE WHEN month_n = 2 THEN customer_unique_id END)
             / COUNT(DISTINCT CASE WHEN month_n = 0 THEN customer_unique_id END), 2) AS m2_pct,
       ROUND(100 * COUNT(DISTINCT CASE WHEN month_n = 3 THEN customer_unique_id END)
             / COUNT(DISTINCT CASE WHEN month_n = 0 THEN customer_unique_id END), 2) AS m3_pct,
       ROUND(100 * COUNT(DISTINCT CASE WHEN month_n = 6 THEN customer_unique_id END)
             / COUNT(DISTINCT CASE WHEN month_n = 0 THEN customer_unique_id END), 2) AS m6_pct
FROM activity
WHERE cohort BETWEEN '2017-01-01' AND '2018-02-01'
GROUP BY cohort
ORDER BY cohort;

-- Q10: Top 10 states by customers and revenue, with revenue per customer
SELECT c.customer_state                                         AS state,
       COUNT(DISTINCT c.customer_unique_id)                     AS customers,
       ROUND(SUM(i.price), 0)                                   AS revenue_brl,
       ROUND(100 * SUM(i.price) / SUM(SUM(i.price)) OVER (), 1) AS revenue_share_pct,
       ROUND(SUM(i.price) / COUNT(DISTINCT c.customer_unique_id), 1) AS revenue_per_customer
FROM orders o
JOIN customers c   ON c.customer_id = o.customer_id
JOIN order_items i ON i.order_id = o.order_id
WHERE o.order_status = 'delivered'
GROUP BY c.customer_state
ORDER BY revenue_brl DESC
LIMIT 10;
