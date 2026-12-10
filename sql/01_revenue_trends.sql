WITH monthly_revenue as(
				SELECT strftime("%Y-%m",o.order_purchase_timestamp)AS month,
			          count(DISTINCT O.order_id) as total_orders,
			          ROUND(sum(op.payment_value),2) as total_revenue
            	FROM orders o JOIN order_payments op on
					 o.order_id = op.order_id
				WHERE o.order_status = "delivered"
				GROUP BY strftime("%Y-%m",o.order_purchase_timestamp)
				
),
with_prev_mon as (
			SELECT	month,
			total_orders,
			total_revenue,
			lag(total_revenue,1
			)OVER(ORDER BY month) as prev_mon_rev
			FROM monthly_revenue
			)
select month,
	   total_orders,
	   total_revenue,
	   prev_mon_rev,
	   ROUND(100.00 * (total_revenue-prev_mon_rev)/nullif(prev_mon_rev,0),2) as month_growth_ptp
	   from with_prev_mon
GROUP BY month
	   
	   
	   
	   
	   