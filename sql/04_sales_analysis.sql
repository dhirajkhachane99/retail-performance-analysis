-- The retail analysis notebook executes these named queries with ISO-date parameters.
-- Date ranges use inclusive starts and exclusive ends.

-- name: overview
SELECT COUNT(*) AS orders, COUNT(DISTINCT customer_id) AS customers,
       SUM(sales_scaled) AS sales_scaled, SUM(profit_scaled) AS profit_scaled,
       SUM(quantity) AS quantity
FROM orders;

-- name: monthly
WITH monthly AS (
    SELECT DATE(order_date, 'start of month') AS month,
           COUNT(*) AS orders, SUM(sales_scaled) AS sales_scaled,
           SUM(profit_scaled) AS profit_scaled, SUM(quantity) AS quantity
    FROM orders GROUP BY 1
), coverage AS (
    SELECT MIN(order_date) AS first_date, MAX(order_date) AS last_date FROM orders
), flagged AS (
    SELECT monthly.*,
           CASE WHEN month >= first_date
                 AND DATE(month, '+1 month', '-1 day') <= last_date
                THEN 1 ELSE 0 END AS within_observed_bounds
    FROM monthly CROSS JOIN coverage
)
SELECT *, LAG(sales_scaled, 12) OVER (ORDER BY month) AS prior_year_sales_scaled,
          LAG(within_observed_bounds, 12) OVER (ORDER BY month) AS prior_year_within_bounds
FROM flagged ORDER BY month;

-- name: annual_recorded
SELECT SUBSTR(order_date, 1, 4) AS year, COUNT(*) AS orders,
       SUM(sales_scaled) AS sales_scaled, SUM(profit_scaled) AS profit_scaled
FROM orders GROUP BY 1 ORDER BY 1;

-- name: comparable_periods
WITH labeled AS (
    SELECT *, CASE WHEN order_date >= :baseline_start AND order_date < :baseline_end
                   THEN 'baseline' ELSE 'current' END AS period
    FROM orders
    WHERE (order_date >= :baseline_start AND order_date < :baseline_end)
       OR (order_date >= :current_start AND order_date < :current_end)
), ranked AS (
    SELECT *, ROW_NUMBER() OVER (PARTITION BY period ORDER BY sales_scaled DESC, order_id) AS sales_rank
    FROM labeled
)
SELECT period, COUNT(*) AS orders, COUNT(DISTINCT customer_id) AS customers,
       SUM(sales_scaled) AS sales_scaled, SUM(profit_scaled) AS profit_scaled,
       SUM(quantity) AS quantity,
       SUM(CASE WHEN sales_rank <= 5 THEN sales_scaled ELSE 0 END) AS top_five_order_sales_scaled
FROM ranked GROUP BY period ORDER BY period;

-- name: dimension_totals
WITH dimensions AS (
    SELECT 'category' AS dimension, category AS member, * FROM clean_order_lines
    UNION ALL SELECT 'region', region, * FROM clean_order_lines
    UNION ALL SELECT 'segment', segment, * FROM clean_order_lines
    UNION ALL SELECT 'sub_category', sub_category, * FROM clean_order_lines
)
SELECT dimension, member, COUNT(DISTINCT order_id) AS orders,
       SUM(sales_scaled) AS sales_scaled, SUM(profit_scaled) AS profit_scaled,
       SUM(quantity) AS quantity
FROM dimensions GROUP BY dimension, member
ORDER BY dimension, sales_scaled DESC;

-- name: dimension_growth
WITH dimensions AS (
    SELECT 'category' AS dimension, category AS member, * FROM clean_order_lines
    UNION ALL SELECT 'region', region, * FROM clean_order_lines
    UNION ALL SELECT 'segment', segment, * FROM clean_order_lines
    UNION ALL SELECT 'sub_category', sub_category, * FROM clean_order_lines
), compared AS (
    SELECT dimension, member,
        SUM(CASE WHEN order_date >= :baseline_start AND order_date < :baseline_end
                 THEN sales_scaled ELSE 0 END) AS baseline_sales_scaled,
        SUM(CASE WHEN order_date >= :current_start AND order_date < :current_end
                 THEN sales_scaled ELSE 0 END) AS current_sales_scaled
    FROM dimensions GROUP BY dimension, member
)
SELECT *, current_sales_scaled - baseline_sales_scaled AS sales_change_scaled
FROM compared ORDER BY dimension, sales_change_scaled DESC;
