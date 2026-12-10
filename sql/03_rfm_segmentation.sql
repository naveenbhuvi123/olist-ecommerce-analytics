WITH cust_beh as (
				SELECT c.customer_unique_id AS uniq_cust_id,
					CAST(julianday('2018-09-01') - julianday(MAX(o.order_purchase_timestamp)) as INT) AS recency_days,
					COUNT(DISTINCT o.order_id) as frequency,
					ROUND(SUM(op.payment_value),2) as monetary

				FROM orders o JOIN customers c on o.customer_id = c.customer_id 
						JOIN order_payments op ON o.order_id = op.order_id

				WHERE o.order_status = "delivered"
				GROUP BY c.customer_unique_id
), each_cus as (
				SELECT *,
				CASE WHEN recency_days <= 180 
						 AND  frequency >= 2 
						 AND monetary >= 300 THEN "Champions"
					 WHEN frequency >= 2 THEN "Loyal Repeat"
					 WHEN frequency = 1 
						AND  recency_days <= 120 
						AND monetary >=200 THEN "Recent High-Value (1x)"
					WHEN frequency = 1 
						 AND recency_days <= 120 THEN "RECENT Standard (1x)"
					ELSE "At Risk /Churned (1x)"
					END as customer_type
				FROM
					cust_beh
)

SELECT  customer_type,
		count(*) as customer_count,
		ROUND(100.0 * COUNT(*)/ SUM(COUNT(*)) OVER(),2) AS pct_customers,
		ROUND(SUM(monetary),2) as total_revenue,
		ROUND(100.0 * SUM(monetary)/sum(sum(monetary)) Over (),2) as pct_revenue
		
 from each_cus
 GROUP BY customer_type
ORDER BY total_revenue DESC