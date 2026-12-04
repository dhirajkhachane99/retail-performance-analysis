# Phase 2 SQL cleaning and modeling

## Completed outcome

Built `data/retail_analysis.sqlite` from the supplied CSV with raw, typed, clean, and order-level layers. The build passed 23 checks. All 9,994 source rows remain. Source-recorded sales total 2297200.8603, profit totals 286397.0217, and quantity totals 37,873 across 5,009 orders.

Phase 1 review covered the project brief, data dictionary, quality assessment, profile JSON, profiling script, and README. The source issues and existing KPI definitions carry forward into this phase.

## Step 1 — Ingest the source

Run the SQLite section in [Data preparation](../../notebooks/01_data_preparation.ipynb). The notebook uses Python's built-in SQLite library for the database build.

The notebook verifies the column order and row width, reads Windows-1252 text, and inserts every source value as text into `raw_orders`. The source CSV remains the audit reference. Its SHA-256 hash is saved in `build_metadata` and `validation.json`.

Read `sql/01_schema.sql` alongside the ingestion code in the notebook. Python handles source parsing and exact numeric conversion. SQL defines tables, constraints, cleaning views, grouping, and dimensions.

## Step 2 — Type values without losing source precision

`typed_order_lines` stores ISO dates, integer quantities, text postal codes, and scaled monetary values. Sales, Profit, and Discount use scale 10,000. For example, source Sales of 261.96 becomes `sales_scaled = 2619600`. Source Profit of 41.9136 becomes `profit_scaled = 419136`.

The source has up to four decimal places in Sales and Profit. Integer storage preserves those values and exact additive totals in SQLite. Python Decimal verifies the conversion. Conversion fails if new values require greater precision or exceed the supported integer range. For reporting, divide monetary measures by 10000.0. Profit-margin ratios can use the scaled amounts directly because their scales cancel.

Discount is a fraction. A source discount of 0.2 becomes 2000 and displays as 20%. Summing discount fractions has no business interpretation. Sales is retained as supplied, pending confirmation of its financial definition.

## Step 3 — Clean labels and flag review items

`sql/02_models.sql` defines `clean_order_lines`. It retains typed source columns and adds these fields.

| Field | Purpose |
| --- | --- |
| product_name_clean | Replaces nonbreaking spaces with ordinary spaces and trims outer spaces |
| order_month | First day of the order's calendar month |
| shipping_days | Calendar-day difference from order to shipment |
| business_record_count | Count of raw business records matching across every field except Row ID |
| duplicate_review_flag | Identifies rows in a repeated raw business-record group |
| loss_flag | Identifies negative recorded Profit |

Normalization changes 241 product-name values. Phase 1 found 16 rows with outer whitespace and 225 containing nonbreaking spaces. The original name remains available for comparison.

Rows 3406 and 3407 are both flagged. They remain in every reconciliation total. Both lines could represent valid repeated activity, and the file provides insufficient evidence to delete either. All 1,871 negative-profit rows are also retained.

## Step 4 — Model safe analytical grains

| Object | Grain | Key | Intended use |
| --- | --- | --- | --- |
| raw_orders | Recorded source line | Source Row ID, validated on ingestion | Audit reference |
| typed_order_lines | Recorded typed line | row_id | Typed source data |
| clean_order_lines | Recorded clean line | row_id | Sales, product, and regional analysis |
| orders | Order | order_id | Order counts, AOV, repeat purchasing |
| dim_customers | Customer | customer_id | Segment and first observed purchase |
| dim_products | Product ID | product_id | Category grouping and safe product joins |
| product_name_conflicts | Product ID and normalized name | Composite pair | Review ambiguous source labels |

`dim_products` has 1,862 rows. After normalization, 32 product IDs still have multiple names. For these IDs, its product_name is NULL and name_variant_count records the ambiguity. Line-level names remain available. Categories and sub-categories are consistent within each product ID.

The customer dimension has 793 rows. It includes full-history first_observed_order_date and cohort_month. Order-level attributes are checked for consistency before the grouped `orders` view is accepted.

Geography stays on order lines because customers can purchase across locations. Joining the customer and product dimensions to the fact retains all lines and sales. Join dimensions to either fact as needed. Joining orders to lines creates one row per line, so summing order totals on that result would inflate them.

## Step 5 — Validate and rerun safely

The notebook constructs a temporary database, runs validations, closes it, and replaces the published database only after success. Rebuilding regenerates the derived database. A failed build preserves the previous published database. Close other tools that hold a write lock before rebuilding.

The saved receipt is `docs/phase_02/validation.json`. It checks raw and clean row preservation, unique analytical grains, exact Decimal-to-integer sales and profit totals, quantity totals, every typed field against the source, raw text preservation, header and dimension consistency, normalized whitespace, loss-row preservation, join cardinality, joined sales, and SQLite integrity.

`sql/03_validation.sql` contains queries to inspect the results manually in a SQLite client.

## Practice queries

Use a SQLite client to open `data/retail_analysis.sqlite`. Run these queries to understand the model.

```sql
SELECT row_id, order_id, product_name, product_name_clean,
       sales_scaled / 10000.0 AS sales,
       profit_scaled / 10000.0 AS profit,
       shipping_days
FROM clean_order_lines
ORDER BY row_id
LIMIT 10;

SELECT row_id, order_id, business_record_count
FROM clean_order_lines
WHERE duplicate_review_flag = 1;

SELECT product_id, name_variant_count
FROM dim_products
WHERE name_variant_count > 1;

SELECT COUNT(*) AS orders,
       SUM(sales_scaled) / 10000.0 AS sales,
       SUM(sales_scaled) / 10000.0 / COUNT(*) AS average_order_value
FROM orders;
```

## Open assumptions and Phase 3 handoff

Currency, Profit accounting scope, sales adjustment treatment, and source completeness remain unverified. Data-quality choices preserve the source amounts and expose ambiguity. The dashboard and business recommendations are scheduled for later phases.

Phase 3 will use `clean_order_lines` and `orders` for sales trends, category and regional contributions, and AOV. It will document period coverage before making comparisons. The conservative first and last observed date boundaries are January 3, 2014 and December 30, 2017.
