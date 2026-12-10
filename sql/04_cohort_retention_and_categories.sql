WITH customer_orders AS (
    SELECT DISTINCT
        c.customer_unique_id,
        strftime('%Y-%m-01', o.order_purchase_timestamp) AS purc_mon
    FROM orders o
    JOIN customers c
        ON o.customer_id = c.customer_id
    WHERE o.order_status = 'delivered'
),
first_purchase AS (
    SELECT
        customer_unique_id,
        MIN(purc_mon) AS cohort_month
    FROM customer_orders
    GROUP BY customer_unique_id
),
cohort_activity AS (
    SELECT
        co.customer_unique_id,
        fp.cohort_month,
        (
            (CAST(strftime('%Y', co.purc_mon) AS INTEGER) * 12 + CAST(strftime('%m', co.purc_mon) AS INTEGER))
            -
            (CAST(strftime('%Y', fp.cohort_month) AS INTEGER) * 12 + CAST(strftime('%m', fp.cohort_month) AS INTEGER))
        ) AS month_number
    FROM customer_orders co
    JOIN first_purchase fp
        ON co.customer_unique_id = fp.customer_unique_id
),
cohort_counts AS (
				SELECT cohort_month,
					   month_number,
					   COUNT(DISTINCT customer_unique_id) as active_customers
			  FROM cohort_activity
			  GROUP BY cohort_month, month_number
)

select cohort_month,
		month_number,
		active_customers,
		MAX(CASE WHEN month_number = 0 THEN active_customers END) 
				OVER (PARTITION BY cohort_month) AS cohort_size,
		ROUND( active_customers * 100.0
				/ MAX(CASE WHEN month_number = 0 THEN active_customers END) OVER (PARTITION BY cohort_month),2)
				as retention_pct
 from cohort_counts
 ORDER BY cohort_month, month_number;
 
 
 WITH order_category_metrics AS (
						SELECT o.order_id,
			coalesce(t.product_category_name_english, p.product_category_name, 'unknown') as category_name,
			AVG(r.review_score) as order_review_score,
			MAX(CASE WHEN o.order_delivered_customer_date > o.order_estimated_delivery_date THEN 1 ELSE 0 END) AS is_late

		FROM orders o
			JOIN order_items oi 
				 ON o.order_id = oi.order_id
			JOIN products p 
				 ON oi.product_id = p.product_id
			LEFT JOIN product_category_name_translation t
					ON p.product_category_name = t.product_category_name
			JOIN order_reviews r 
					ON o.order_id = r.order_id 
		WHERE o.order_status = 'delivered'  AND o.order_delivered_customer_date IS NOT NULL
		GROUP BY o.order_id,
				 coalesce(t.product_category_name_english, p.product_category_name, 'unknown')
)
SELECT category_name,
		COUNT(*) AS total_orders,
		ROUND(AVG(order_review_score),2) as avg_review_score,
		SUM(is_late) as late_orders,
		ROUND(SUM(is_late) * 100.0/COUNT(*),2) AS late_rate_pct
FROM order_category_metrics
GROUP BY category_name
HAVING COUNT(*) >= 100
ORDER BY avg_review_score ASC;
		