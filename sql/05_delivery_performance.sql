-- Delivery: how fast, how often late, and where
USE olist;

-- Q11: Delivery time and late-delivery rate by month (delivered orders with a delivery date)
SELECT DATE_FORMAT(order_purchase_timestamp, '%Y-%m')                                   AS month,
       COUNT(*)                                                                         AS orders,
       ROUND(AVG(DATEDIFF(order_delivered_customer_date, order_purchase_timestamp)), 1) AS avg_days_to_deliver,
       ROUND(AVG(DATEDIFF(order_estimated_delivery_date, order_purchase_timestamp)), 1) AS avg_days_promised,
       ROUND(100 * AVG(order_delivered_customer_date > order_estimated_delivery_date), 1) AS late_pct
FROM orders
WHERE order_status = 'delivered' AND order_delivered_customer_date IS NOT NULL
  AND order_purchase_timestamp >= '2017-01-01' AND order_purchase_timestamp < '2018-09-01'
GROUP BY month
ORDER BY month;

-- Q12: States ranked by late-delivery rate (min. 500 delivered orders)
SELECT c.customer_state AS state,
       COUNT(*) AS orders,
       ROUND(AVG(DATEDIFF(o.order_delivered_customer_date, o.order_purchase_timestamp)), 1) AS avg_days_to_deliver,
       ROUND(100 * AVG(o.order_delivered_customer_date > o.order_estimated_delivery_date), 1) AS late_pct,
       RANK() OVER (ORDER BY AVG(o.order_delivered_customer_date > o.order_estimated_delivery_date) DESC) AS late_rank
FROM orders o
JOIN customers c ON c.customer_id = o.customer_id
WHERE o.order_status = 'delivered' AND o.order_delivered_customer_date IS NOT NULL
GROUP BY c.customer_state
HAVING COUNT(*) >= 500
ORDER BY late_pct DESC;
