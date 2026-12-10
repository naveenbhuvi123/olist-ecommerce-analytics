WITH order_delivered as (
				SELECT *,
					  CASE WHEN order_delivered_customer_date > order_estimated_delivery_date THEN "Late"
					  ELSE "ON Time"
					  END as delivery_status
				FROM orders 
				WHERE order_status = "delivered"
					AND order_delivered_customer_date IS NOT NULL
				
				)
select 
count (distinct od.order_id) as total_order,
		ROUND(avg(o_r.review_score),2) AS avg_review_score,
		ROUND(100.00 * SUM(CASE WHEN o_r.review_score =1 THEN 1 ELSE 0 END)/count(*),2) as pct_star,
		od.delivery_status
FROM order_delivered od join 
	order_reviews o_r on od.order_id = o_r.order_id
GROUP BY od.delivery_status

