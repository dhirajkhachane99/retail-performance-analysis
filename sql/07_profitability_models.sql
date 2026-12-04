-- Session-local models use the published database as a read-only input.
CREATE TEMP VIEW profit_lines AS
SELECT *, CASE WHEN discount_scaled = 0 THEN '0%'
               WHEN discount_scaled <= 2000 THEN '>0-20%'
               WHEN discount_scaled <= 4000 THEN '>20-40%'
               ELSE '>40%' END AS discount_band
FROM clean_order_lines;

-- Compare eligible customers over identical 90-day elapsed follow-up windows.
CREATE TEMP VIEW customer_90_day_profit AS
SELECT customer.customer_id, customer.repeated_within_90_days,
       COUNT(*) AS orders, SUM(purchase.sales_scaled) AS sales_scaled,
       SUM(purchase.profit_scaled) AS profit_scaled
FROM retention_customer_status AS customer
JOIN orders AS purchase ON purchase.customer_id = customer.customer_id
 AND purchase.order_date >= customer.first_order_date
 AND purchase.order_date <= DATE(customer.first_order_date, '+90 days')
WHERE customer.eligible_90_day = 1
GROUP BY customer.customer_id, customer.repeated_within_90_days;
