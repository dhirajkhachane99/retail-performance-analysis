-- Session-local models. Run this script before 06_retention_analysis.sql.
-- The published Phase 2 database remains unchanged.
CREATE TEMP VIEW retention_customer_status AS
WITH ranked AS (
    SELECT customer_id, order_id, order_date,
           ROW_NUMBER() OVER (PARTITION BY customer_id ORDER BY order_date, order_id) AS purchase_rank
    FROM orders
), customer_dates AS (
    SELECT customer_id, MIN(order_date) AS first_order_date,
           MAX(CASE WHEN purchase_rank = 2 THEN order_date END) AS second_order_date,
           COUNT(*) AS observed_orders
    FROM ranked GROUP BY customer_id
), bounds AS (
    SELECT MIN(order_date) AS observation_start, MAX(order_date) AS observation_cutoff FROM orders
)
SELECT customer_dates.*, customer.segment,
       DATE(first_order_date, 'start of month') AS cohort_month,
       observation_start, observation_cutoff,
       CAST(JULIANDAY(second_order_date) - JULIANDAY(first_order_date) AS INTEGER) AS days_to_second_order,
       CASE WHEN DATE(first_order_date, '+90 days') <= observation_cutoff THEN 1 ELSE 0 END AS eligible_90_day,
       CASE WHEN second_order_date <= DATE(first_order_date, '+90 days') THEN 1 ELSE 0 END AS repeated_within_90_days
FROM customer_dates
JOIN dim_customers AS customer USING (customer_id)
CROSS JOIN bounds;

CREATE TEMP VIEW retention_cohort_cells AS
WITH RECURSIVE ages(month_number) AS (
    SELECT 0
    UNION ALL
    SELECT month_number + 1 FROM ages
    WHERE month_number < (
        SELECT (CAST(STRFTIME('%Y', MAX(order_date)) AS INTEGER) - CAST(STRFTIME('%Y', MIN(order_date)) AS INTEGER)) * 12
               + CAST(STRFTIME('%m', MAX(order_date)) AS INTEGER) - CAST(STRFTIME('%m', MIN(order_date)) AS INTEGER)
        FROM orders
    )
), cohorts AS (
    SELECT cohort_month, COUNT(*) AS cohort_size,
           MIN(observation_start) AS observation_start, MIN(observation_cutoff) AS observation_cutoff
    FROM retention_customer_status GROUP BY cohort_month
), activity AS (
    SELECT customer.cohort_month, DATE(purchase.order_date, 'start of month') AS activity_month,
           COUNT(DISTINCT purchase.customer_id) AS observed_active_customers
    FROM orders AS purchase
    JOIN retention_customer_status AS customer USING (customer_id)
    GROUP BY 1, 2
), grid AS (
    SELECT cohorts.*, ages.month_number,
           DATE(cohort_month, '+' || ages.month_number || ' months') AS activity_month
    FROM cohorts CROSS JOIN ages
), flagged AS (
    SELECT grid.*, COALESCE(activity.observed_active_customers, 0) AS observed_active_customers,
           CASE WHEN grid.activity_month >= observation_start
                 AND DATE(grid.activity_month, '+1 month', '-1 day') <= observation_cutoff
                THEN 1 ELSE 0 END AS fully_observed_month
    FROM grid LEFT JOIN activity USING (cohort_month, activity_month)
)
SELECT *,
       CASE WHEN fully_observed_month = 1 THEN observed_active_customers END AS active_customers,
       CASE WHEN fully_observed_month = 1 THEN 100.0 * observed_active_customers / cohort_size END AS retention_pct
FROM flagged;
