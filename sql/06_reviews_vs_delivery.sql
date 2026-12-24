-- Reviews: does a late delivery hurt the review score?
USE olist;

-- Q13: Average review score and % of 1-star reviews by delivery delay
WITH delivered AS (
    SELECT o.order_id,
           DATEDIFF(o.order_delivered_customer_date, o.order_estimated_delivery_date) AS days_vs_promise
    FROM orders o
    WHERE o.order_status = 'delivered' AND o.order_delivered_customer_date IS NOT NULL
),
scored AS (
    SELECT d.days_vs_promise, r.review_score
    FROM delivered d JOIN order_reviews r ON r.order_id = d.order_id
)
SELECT CASE WHEN days_vs_promise <= -7 THEN '1. 7+ days early'
            WHEN days_vs_promise <= 0  THEN '2. 0–6 days early'
            WHEN days_vs_promise <= 3  THEN '3. 1–3 days late'
            WHEN days_vs_promise <= 7  THEN '4. 4–7 days late'
            ELSE                            '5. 8+ days late' END AS delivery_bucket,
       COUNT(*)                                     AS reviews,
       ROUND(AVG(review_score), 2)                  AS avg_score,
       ROUND(100 * AVG(review_score = 1), 1)        AS one_star_pct,
       ROUND(100 * AVG(review_score = 5), 1)        AS five_star_pct
FROM scored
GROUP BY delivery_bucket
ORDER BY delivery_bucket;

-- Q14: On time vs late, side by side
SELECT IF(o.order_delivered_customer_date > o.order_estimated_delivery_date, 'Late', 'On time') AS delivery,
       COUNT(*) AS reviews,
       ROUND(AVG(r.review_score), 2) AS avg_score,
       ROUND(100 * AVG(r.review_score <= 2), 1) AS bad_review_pct
FROM orders o JOIN order_reviews r ON r.order_id = o.order_id
WHERE o.order_status = 'delivered' AND o.order_delivered_customer_date IS NOT NULL
GROUP BY delivery;
