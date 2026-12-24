-- Sales overview: headline KPIs, monthly trend, YoY, when people buy
-- Revenue = item price of delivered orders. Freight is shown separately.
USE olist;

-- Q04: Headline KPIs (delivered orders)
SELECT COUNT(DISTINCT o.order_id)                              AS orders,
       COUNT(DISTINCT c.customer_unique_id)                    AS customers,
       ROUND(SUM(i.price), 0)                                  AS revenue_brl,
       ROUND(SUM(i.freight_value), 0)                          AS freight_brl,
       ROUND(SUM(i.price) / COUNT(DISTINCT o.order_id), 2)     AS avg_order_value_brl,
       ROUND(COUNT(*) / COUNT(DISTINCT o.order_id), 2)         AS items_per_order
FROM orders o
JOIN customers c   ON c.customer_id = o.customer_id
JOIN order_items i ON i.order_id = o.order_id
WHERE o.order_status = 'delivered';

-- Q05: Monthly revenue and month-over-month growth (Jan 2017 – Aug 2018, full months only)
WITH monthly AS (
    SELECT DATE_FORMAT(o.order_purchase_timestamp, '%Y-%m') AS month,
           COUNT(DISTINCT o.order_id)                       AS orders,
           SUM(i.price)                                     AS revenue
    FROM orders o
    JOIN order_items i ON i.order_id = o.order_id
    WHERE o.order_status = 'delivered'
      AND o.order_purchase_timestamp >= '2017-01-01' AND o.order_purchase_timestamp < '2018-09-01'
    GROUP BY month
)
SELECT month, orders, ROUND(revenue, 0) AS revenue_brl,
       ROUND(100 * (revenue / LAG(revenue) OVER (ORDER BY month) - 1), 1) AS mom_growth_pct,
       ROUND(SUM(revenue) OVER (ORDER BY month), 0)                     AS running_revenue_brl
FROM monthly
ORDER BY month;

-- Q06: Year over year, same months (Jan–Aug 2017 vs Jan–Aug 2018)
SELECT YEAR(o.order_purchase_timestamp)              AS yr,
       COUNT(DISTINCT o.order_id)                    AS orders,
       ROUND(SUM(i.price), 0)                        AS revenue_brl,
       ROUND(SUM(i.price) / COUNT(DISTINCT o.order_id), 2) AS aov_brl
FROM orders o
JOIN order_items i ON i.order_id = o.order_id
WHERE o.order_status = 'delivered'
  AND MONTH(o.order_purchase_timestamp) BETWEEN 1 AND 8
  AND YEAR(o.order_purchase_timestamp) IN (2017, 2018)
GROUP BY yr
ORDER BY yr;

-- Q07: When do customers buy? Orders by weekday and part of day
SELECT DAYNAME(order_purchase_timestamp) AS weekday,
       SUM(HOUR(order_purchase_timestamp) BETWEEN 0 AND 5)   AS night_0_6,
       SUM(HOUR(order_purchase_timestamp) BETWEEN 6 AND 11)  AS morning_6_12,
       SUM(HOUR(order_purchase_timestamp) BETWEEN 12 AND 17) AS afternoon_12_18,
       SUM(HOUR(order_purchase_timestamp) BETWEEN 18 AND 23) AS evening_18_24,
       COUNT(*) AS total
FROM orders
GROUP BY weekday, DAYOFWEEK(order_purchase_timestamp)
ORDER BY DAYOFWEEK(order_purchase_timestamp);
