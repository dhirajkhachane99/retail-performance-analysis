-- Run 05_retention_models.sql and 07_profitability_models.sql in this session first.

-- name: overview
SELECT COUNT(*) AS lines, COUNT(DISTINCT order_id) AS orders,
       SUM(sales_scaled) AS sales_scaled, SUM(profit_scaled) AS profit_scaled,
       SUM(CASE WHEN profit_scaled < 0 THEN 1 ELSE 0 END) AS loss_lines,
       SUM(CASE WHEN profit_scaled < 0 THEN sales_scaled ELSE 0 END) AS loss_line_sales_scaled,
       SUM(CASE WHEN profit_scaled < 0 THEN -profit_scaled ELSE 0 END) AS negative_profit_magnitude_scaled,
       SUM(CASE WHEN profit_scaled > 0 THEN profit_scaled ELSE 0 END) AS positive_profit_scaled,
       (SELECT COUNT(*) FROM orders WHERE profit_scaled < 0) AS net_loss_orders
FROM profit_lines;

-- name: dimension_profit
WITH dimensions AS (
    SELECT 'category' AS dimension, category AS member, * FROM profit_lines
    UNION ALL SELECT 'sub_category', sub_category, * FROM profit_lines
    UNION ALL SELECT 'region', region, * FROM profit_lines
    UNION ALL SELECT 'segment', segment, * FROM profit_lines
    UNION ALL SELECT 'state', state, * FROM profit_lines
)
SELECT dimension, member, COUNT(*) AS lines, COUNT(DISTINCT order_id) AS orders,
       SUM(sales_scaled) AS sales_scaled, SUM(profit_scaled) AS profit_scaled,
       SUM(CASE WHEN profit_scaled < 0 THEN 1 ELSE 0 END) AS loss_lines,
       SUM(CASE WHEN profit_scaled < 0 THEN sales_scaled ELSE 0 END) AS loss_line_sales_scaled,
       SUM(CASE WHEN profit_scaled < 0 THEN -profit_scaled ELSE 0 END) AS negative_profit_magnitude_scaled
FROM dimensions GROUP BY dimension, member ORDER BY dimension, profit_scaled DESC;

-- name: discount_profit
WITH scopes AS (
    SELECT 'all' AS scope, 'All products' AS member, * FROM profit_lines
    UNION ALL SELECT 'sub_category', sub_category, * FROM profit_lines
)
SELECT scope, member, discount_band, COUNT(*) AS lines, COUNT(DISTINCT order_id) AS orders,
       SUM(sales_scaled) AS sales_scaled, SUM(profit_scaled) AS profit_scaled,
       SUM(discount_scaled) AS discount_scaled_sum,
       SUM(CASE WHEN profit_scaled < 0 THEN 1 ELSE 0 END) AS loss_lines,
       SUM(CASE WHEN profit_scaled < 0 THEN -profit_scaled ELSE 0 END) AS negative_profit_magnitude_scaled
FROM scopes GROUP BY scope, member, discount_band ORDER BY scope, member, discount_band;

-- name: comparable_profit
WITH periods(period, start_date, end_date) AS (
    VALUES ('Jan-Nov 2016', '2016-01-01', '2016-12-01'),
           ('Jan-Nov 2017', '2017-01-01', '2017-12-01')
), scoped AS (
    SELECT period, line.* FROM periods JOIN profit_lines AS line
    ON line.order_date >= start_date AND line.order_date < end_date
), groups AS (
    SELECT period, 'all' AS dimension, 'All products' AS member, * FROM scoped
    UNION ALL SELECT period, 'category', category, * FROM scoped
)
SELECT period, dimension, member, COUNT(*) AS lines,
       SUM(sales_scaled) AS sales_scaled, SUM(profit_scaled) AS profit_scaled,
       SUM(CASE WHEN profit_scaled < 0 THEN -profit_scaled ELSE 0 END) AS negative_profit_magnitude_scaled
FROM groups GROUP BY period, dimension, member ORDER BY dimension, member, period;

-- name: repeat_90_day_profit
SELECT repeated_within_90_days, COUNT(*) AS customers, SUM(orders) AS orders,
       SUM(sales_scaled) AS sales_scaled, SUM(profit_scaled) AS profit_scaled
FROM customer_90_day_profit GROUP BY repeated_within_90_days ORDER BY repeated_within_90_days;

-- name: largest_loss_lines
SELECT row_id, order_id, product_id, sub_category, state, discount_band,
       sales_scaled, profit_scaled
FROM profit_lines WHERE profit_scaled < 0 ORDER BY profit_scaled, row_id LIMIT 10;
