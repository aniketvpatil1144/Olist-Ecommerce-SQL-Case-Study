-- Products: which categories drive revenue (Pareto) and which disappoint
USE olist;

-- Q15: Top 15 categories by revenue with share and cumulative share
WITH cat AS (
    SELECT COALESCE(t.product_category_name_english, p.product_category_name, 'unknown') AS category,
           COUNT(DISTINCT i.order_id) AS orders,
           SUM(i.price)               AS revenue
    FROM order_items i
    JOIN orders o   ON o.order_id = i.order_id AND o.order_status = 'delivered'
    JOIN products p ON p.product_id = i.product_id
    LEFT JOIN category_translation t ON t.product_category_name = p.product_category_name
    GROUP BY category
)
SELECT category, orders, ROUND(revenue, 0) AS revenue_brl,
       ROUND(100 * revenue / SUM(revenue) OVER (), 1)                     AS share_pct,
       ROUND(100 * SUM(revenue) OVER (ORDER BY revenue DESC) / SUM(revenue) OVER (), 1) AS cumulative_pct,
       ROUND(revenue / orders, 1)                                         AS revenue_per_order
FROM cat
ORDER BY revenue DESC
LIMIT 15;

-- Q16: Categories with the worst reviews (min. 500 reviewed orders)
SELECT COALESCE(t.product_category_name_english, p.product_category_name) AS category,
       COUNT(DISTINCT r.order_id)                AS reviewed_orders,
       ROUND(AVG(r.review_score), 2)             AS avg_score,
       ROUND(100 * AVG(r.review_score <= 2), 1)  AS bad_review_pct
FROM order_items i
JOIN products p      ON p.product_id = i.product_id
JOIN order_reviews r ON r.order_id = i.order_id
LEFT JOIN category_translation t ON t.product_category_name = p.product_category_name
WHERE p.product_category_name IS NOT NULL
GROUP BY category
HAVING COUNT(DISTINCT r.order_id) >= 500
ORDER BY avg_score
LIMIT 10;
