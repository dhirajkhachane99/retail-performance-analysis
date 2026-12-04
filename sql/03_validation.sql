-- Run these queries in SQLite after the build. Amounts here retain scale 10000.
SELECT 'raw' AS layer, COUNT(*) AS row_count FROM raw_orders
UNION ALL
SELECT 'clean', COUNT(*) FROM clean_order_lines;

SELECT COUNT(DISTINCT order_id) AS orders,
       COUNT(DISTINCT customer_id) AS customers,
       SUM(sales_scaled) AS sales_scaled,
       SUM(profit_scaled) AS profit_scaled,
       SUM(quantity) AS units
FROM clean_order_lines;

SELECT COUNT(*) AS orders, SUM(sales_scaled) AS sales_scaled,
       SUM(profit_scaled) AS profit_scaled, SUM(quantity) AS units
FROM orders;

SELECT row_id, order_id, business_record_count
FROM clean_order_lines WHERE duplicate_review_flag = 1;

SELECT product_id, name_variant_count
FROM dim_products WHERE name_variant_count > 1;

-- Ratios use a floating-point conversion only at presentation time.
SELECT SUM(sales_scaled) / 10000.0 AS recorded_sales,
       SUM(profit_scaled) / 10000.0 AS recorded_profit,
       100.0 * SUM(profit_scaled) / NULLIF(SUM(sales_scaled), 0) AS profit_margin_pct
FROM clean_order_lines;
