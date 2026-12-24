-- Payments and freight
USE olist;

-- Q19: Payment methods – share of orders and value, and instalments
SELECT payment_type,
       COUNT(DISTINCT order_id)                                   AS orders,
       ROUND(100 * SUM(payment_value) / SUM(SUM(payment_value)) OVER (), 1) AS value_share_pct,
       ROUND(AVG(payment_value), 1)                               AS avg_payment_brl,
       ROUND(AVG(payment_installments), 1)                        AS avg_installments
FROM order_payments
WHERE payment_type <> 'not_defined'
GROUP BY payment_type
ORDER BY orders DESC;

-- Q20: Do bigger baskets use more instalments? (credit card)
SELECT CASE WHEN payment_value < 50 THEN '1. < 50'
            WHEN payment_value < 100 THEN '2. 50–100'
            WHEN payment_value < 200 THEN '3. 100–200'
            WHEN payment_value < 500 THEN '4. 200–500'
            ELSE '5. 500+' END                AS payment_band_brl,
       COUNT(*)                               AS payments,
       ROUND(AVG(payment_installments), 1)    AS avg_installments,
       ROUND(100 * AVG(payment_installments >= 6), 1) AS six_plus_installments_pct
FROM order_payments
WHERE payment_type = 'credit_card'
GROUP BY payment_band_brl
ORDER BY payment_band_brl;

-- Q21: Freight as % of item price by customer state (top 10 most expensive)
SELECT c.customer_state AS state,
       COUNT(DISTINCT o.order_id) AS orders,
       ROUND(AVG(i.freight_value), 1) AS avg_freight_brl,
       ROUND(100 * SUM(i.freight_value) / SUM(i.price), 1) AS freight_pct_of_price
FROM orders o
JOIN customers c   ON c.customer_id = o.customer_id
JOIN order_items i ON i.order_id = o.order_id
WHERE o.order_status = 'delivered'
GROUP BY c.customer_state
ORDER BY freight_pct_of_price DESC
LIMIT 10;
