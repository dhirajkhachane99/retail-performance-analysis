-- Count raw matches across every field except Row ID, preserving all records.
CREATE VIEW raw_duplicate_flags AS
SELECT CAST(row_id AS INTEGER) AS row_id,
       COUNT(*) OVER (
           PARTITION BY order_id, order_date, ship_date, ship_mode,
                        customer_id, customer_name, segment, country, city,
                        state, postal_code, region, product_id, category,
                        sub_category, product_name, sales, quantity, discount, profit
       ) AS business_record_count
FROM raw_orders;

CREATE VIEW clean_order_lines AS
SELECT line.*,
       TRIM(REPLACE(line.product_name, CHAR(160), ' ')) AS product_name_clean,
       DATE(line.order_date, 'start of month') AS order_month,
       CAST(JULIANDAY(line.ship_date) - JULIANDAY(line.order_date) AS INTEGER) AS shipping_days,
       flags.business_record_count,
       CASE WHEN flags.business_record_count > 1 THEN 1 ELSE 0 END AS duplicate_review_flag,
       CASE WHEN line.profit_scaled < 0 THEN 1 ELSE 0 END AS loss_flag
FROM typed_order_lines AS line
JOIN raw_duplicate_flags AS flags ON flags.row_id = line.row_id;

-- Header consistency is validated before publishing the database.
CREATE VIEW orders AS
SELECT order_id,
       MIN(customer_id) AS customer_id,
       MIN(order_date) AS order_date,
       MIN(ship_date) AS ship_date,
       MIN(ship_mode) AS ship_mode,
       COUNT(*) AS line_count,
       SUM(quantity) AS quantity,
       SUM(sales_scaled) AS sales_scaled,
       SUM(profit_scaled) AS profit_scaled
FROM clean_order_lines
GROUP BY order_id;

CREATE VIEW dim_customers AS
SELECT customer_id,
       MIN(customer_name) AS customer_name,
       MIN(segment) AS segment,
       MIN(order_date) AS first_observed_order_date,
       DATE(MIN(order_date), 'start of month') AS cohort_month
FROM clean_order_lines
GROUP BY customer_id;

-- Conflicting names stay on fact rows. Unique product IDs remain safe join keys.
CREATE VIEW dim_products AS
SELECT product_id,
       MIN(category) AS category,
       MIN(sub_category) AS sub_category,
       COUNT(DISTINCT product_name_clean) AS name_variant_count,
       CASE WHEN COUNT(DISTINCT product_name_clean) = 1
            THEN MIN(product_name_clean) END AS product_name
FROM clean_order_lines
GROUP BY product_id;

CREATE VIEW product_name_conflicts AS
SELECT line.product_id, line.product_name_clean, COUNT(*) AS line_count
FROM clean_order_lines AS line
JOIN dim_products AS product ON product.product_id = line.product_id
WHERE product.name_variant_count > 1
GROUP BY line.product_id, line.product_name_clean;
