-- Sellers: concentration and who causes late deliveries
USE olist;

-- Q17: Revenue concentration – what share do the top 1%, 10% and 20% of sellers bring?
WITH s AS (
    SELECT i.seller_id, SUM(i.price) AS revenue
    FROM order_items i JOIN orders o ON o.order_id = i.order_id AND o.order_status = 'delivered'
    GROUP BY i.seller_id
),
ranked AS (
    SELECT revenue, PERCENT_RANK() OVER (ORDER BY revenue DESC) AS pr FROM s
)
SELECT COUNT(*) AS sellers,
       ROUND(100 * SUM(CASE WHEN pr < 0.01 THEN revenue END) / SUM(revenue), 1) AS top_1pct_share,
       ROUND(100 * SUM(CASE WHEN pr < 0.10 THEN revenue END) / SUM(revenue), 1) AS top_10pct_share,
       ROUND(100 * SUM(CASE WHEN pr < 0.20 THEN revenue END) / SUM(revenue), 1) AS top_20pct_share
FROM ranked;

-- Q18: Sellers with the highest late-delivery rate (min. 100 delivered orders)
SELECT i.seller_id,
       MIN(s.seller_state)                         AS seller_state,
       COUNT(DISTINCT o.order_id)                  AS orders,
       ROUND(100 * AVG(o.order_delivered_customer_date > o.order_estimated_delivery_date), 1) AS late_pct,
       ROUND(AVG(r.review_score), 2)               AS avg_review
FROM order_items i
JOIN orders o  ON o.order_id = i.order_id
JOIN sellers s ON s.seller_id = i.seller_id
LEFT JOIN order_reviews r ON r.order_id = o.order_id
WHERE o.order_status = 'delivered' AND o.order_delivered_customer_date IS NOT NULL
GROUP BY i.seller_id
HAVING COUNT(DISTINCT o.order_id) >= 100
ORDER BY late_pct DESC
LIMIT 10;
