-- name: customer_status
SELECT * FROM retention_customer_status ORDER BY customer_id;

-- name: summary
SELECT COUNT(*) AS customers,
       SUM(CASE WHEN observed_orders >= 2 THEN 1 ELSE 0 END) AS lifetime_observed_repeat_customers,
       SUM(eligible_90_day) AS eligible_customers,
       SUM(CASE WHEN eligible_90_day = 1 THEN repeated_within_90_days ELSE 0 END) AS eligible_repeat_customers,
       MIN(observation_start) AS observation_start,
       MAX(observation_cutoff) AS observation_cutoff
FROM retention_customer_status;

-- name: segment_rates
SELECT segment, COUNT(*) AS observed_customers, SUM(eligible_90_day) AS eligible_customers,
       SUM(CASE WHEN eligible_90_day = 1 THEN repeated_within_90_days ELSE 0 END) AS repeat_customers
FROM retention_customer_status GROUP BY segment ORDER BY segment;

-- name: cohort_rates
SELECT cohort_month, COUNT(*) AS cohort_size, SUM(eligible_90_day) AS eligible_customers,
       SUM(CASE WHEN eligible_90_day = 1 THEN repeated_within_90_days ELSE 0 END) AS repeat_customers
FROM retention_customer_status GROUP BY cohort_month ORDER BY cohort_month;

-- name: cohort_cells
SELECT * FROM retention_cohort_cells ORDER BY cohort_month, month_number;

-- name: weighted_monthly_retention
SELECT month_number, COUNT(*) AS observable_cohorts, SUM(cohort_size) AS eligible_customers,
       SUM(active_customers) AS active_customers,
       100.0 * SUM(active_customers) / SUM(cohort_size) AS retention_pct
FROM retention_cohort_cells WHERE fully_observed_month = 1
GROUP BY month_number ORDER BY month_number;

-- name: comparable_period_repeat
WITH periods(period, start_date, end_date) AS (
    VALUES ('Jan-Nov 2016', '2016-01-01', '2016-12-01'),
           ('Jan-Nov 2017', '2017-01-01', '2017-12-01')
), customer_orders AS (
    SELECT period, start_date, purchase.customer_id, COUNT(*) AS period_orders,
           MIN(customer.first_order_date) AS first_order_date
    FROM periods JOIN orders AS purchase
      ON purchase.order_date >= start_date AND purchase.order_date < end_date
    JOIN retention_customer_status AS customer USING (customer_id)
    GROUP BY period, start_date, purchase.customer_id
)
SELECT period, COUNT(*) AS purchasing_customers,
       SUM(CASE WHEN period_orders >= 2 THEN 1 ELSE 0 END) AS period_repeat_customers,
       SUM(CASE WHEN first_order_date < start_date THEN 1 ELSE 0 END) AS customers_observed_before_period,
       SUM(CASE WHEN first_order_date >= start_date THEN 1 ELSE 0 END) AS first_observed_in_period
FROM customer_orders GROUP BY period ORDER BY period;
