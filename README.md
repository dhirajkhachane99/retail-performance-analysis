# Retail Sales, Customer Retention & Profitability Analysis

A portfolio project using the supplied Sample Superstore CSV to support retail decisions about sales, repeat purchasing, and profitability.

[View the three Power BI report pages](#power-bi-screenshots)

## Project progress

| Phase | Work | Status |
| --- | --- | --- |
| 1 | Business understanding and dataset assessment | Complete |
| 2 | SQL ingestion, cleaning, and modeling | Complete |
| 3 | Sales performance analysis | Complete |
| 4 | Customer retention analysis | Complete |
| 5 | Profitability analysis | Complete |
| 6 | Power BI dashboard and validation | Complete |
| 7 | Findings and recommendations | Complete |

## Reproduce in Jupyter

1. Download the Sample Superstore CSV from the Kaggle listing for your copy and place it at `Datasets/Sample - Superstore.csv`.
2. Install the notebook dependencies with `python -m pip install jupyterlab matplotlib numpy` and start JupyterLab from the project folder.
3. Run all cells in [01 Data preparation](notebooks/01_data_preparation.ipynb), [02 Retail analysis](notebooks/02_retail_analysis.ipynb), and [03 Power BI build and reconciliation](notebooks/03_power_bi.ipynb), in that order. Close the report in Desktop before rebuilding it.

The saved notebooks display aggregate summaries and charts. Git ignores the source CSV, derived database, detailed receipts that can expose record identifiers, and Power BI bundle with embedded source data. Local runs recreate these artifacts.

## Phase 1 deliverables

- [Project brief](docs/phase_01/project_brief.md)
- [Data dictionary](docs/phase_01/data_dictionary.md)
- [Data quality assessment](docs/phase_01/data_quality.md)
- [Data preparation notebook](notebooks/01_data_preparation.ipynb)

The profiling section uses Python's standard library and writes the detailed profile locally to `docs/phase_01/profile.json`.

## Dataset snapshot

The supplied CSV has 9,994 rows, 21 columns, 5,009 distinct orders, 793 customers, and 1,862 product IDs. Observed order dates run from January 3, 2014 through December 30, 2017. These bounds describe recorded activity. They do not prove complete source coverage on every date.

The analytical unit is a recorded order line identified by Row ID. There are 2,471 orders spanning multiple rows. The file covers United States retail activity across Furniture, Office Supplies, and Technology. Its original publisher, currency, financial definitions, and extraction completeness are unverified from the supplied file.

## Phase 2 deliverables

- [Step-by-step SQL walkthrough](docs/phase_02/walkthrough.md)
- [Data preparation notebook](notebooks/01_data_preparation.ipynb)
- [Schema](sql/01_schema.sql), [models](sql/02_models.sql), and [inspection queries](sql/03_validation.sql)

The preparation notebook builds `data/retail_analysis.sqlite` and records the detailed checks locally in `docs/phase_02/validation.json`. All 23 validation checks passed. Monetary values use integer scale 10,000. Consult the walkthrough before querying those fields.

## Phase 3 deliverables

- [Sales findings, charts, and method](docs/phase_03/sales_analysis.md)
- [Sales analysis SQL](sql/04_sales_analysis.sql)
- [Retail analysis notebook](notebooks/02_retail_analysis.ipynb)
- [Exact query results](docs/phase_03/results.json) and [source reconciliation](docs/phase_03/validation.json)

The sales section reproduces the findings and charts. All 245 source reconciliation checks passed, and the order-volume/AOV decomposition reconciled. January–November 2017 recorded sales increased 26.78% over the same months of 2016. Orders rose 28.45% while AOV fell 1.30%. Source completeness within the compared date bounds is assumed.

## Phase 4 deliverables

- [Retention findings and cohort heatmap](docs/phase_04/retention_analysis.md)
- [Retention models](sql/05_retention_models.sql) and [analysis queries](sql/06_retention_analysis.sql)
- [Retail analysis notebook](notebooks/02_retail_analysis.ipynb)

The retention section reproduces results and checks same-day repeats, days 90 and 91, exact eligibility, and blank versus zero cohort cells.

Of 790 eligible customers, 181 purchased again within 90 days of their first observed order, giving a 22.91% rate. Three customers lack full follow-up and are excluded. All 5,019 source reconciliation checks passed. The cohort heatmap displays 42 first-observed-purchase cohorts and retains unobservable months as blank. Source completeness within observed bounds is assumed.

## Phase 5 deliverables

- [Profitability findings and charts](docs/phase_05/profitability_analysis.md)
- [Profitability models](sql/07_profitability_models.sql) and [analysis SQL](sql/08_profitability_analysis.sql)
- [Retail analysis notebook](notebooks/02_retail_analysis.ipynb)

The profitability section reproduces the analysis and checks the discount-band boundaries. All 953 source checks passed.

All-history recorded profit is 286,397.02 with a 12.47% margin. Furniture has a 2.49% margin, and Tables has the largest net sub-category loss at 17,725.48. Discount patterns are observational. Currency and the accounting scope of Profit remain unverified.

## Phase 6 deliverables

- [Power BI build and reconciliation notebook](notebooks/03_power_bi.ipynb)
- [SQL reconciliation receipt](docs/phase_06/validation.json)

The project contains three pages covering Sales Overview, Customer Retention, and Profitability. Keep the project file and the adjacent Report and SemanticModel folders together. Open the generated `docs/phase_06/Retail Performance.pbip` in Power BI Desktop and select **Refresh** to populate the model if it opens without data. On older builds, enable **Store reports using enhanced metadata format** under **Options → Preview features** and restart Desktop.

The Power BI notebook regenerates the report and model from the validated SQLite views. It reconciles the embedded inputs and measure arithmetic against the saved SQL outputs. All 4,366 comparisons passed on the saved project. All three pages rendered in Power BI Desktop August 2024 (2.132.1053.0) while signed out. DAX Query View also returned 12 of 12 passing checks against Phase 3–5 SQL baselines. The saved local project includes the refreshed model cache.

### Power BI screenshots

These screenshots show the updated local Power BI report. Its dropdowns filter Sales by year or region, Profitability by category or region, and Customer Retention by segment or first purchase month. The retention segment filter applies to the 90-day metrics. The first purchase month filter applies to the cohort matrix.

**Sales Overview** shows recorded sales, order count, average order value, and comparable-period sales growth.

![Power BI Sales Overview with sales KPIs, monthly trends, and category and region comparisons](docs/phase_06/screenshots/sales-overview.png)

**Customer Retention** shows the 90-day repeat purchase rate, segment comparisons, and the monthly cohort matrix.

![Power BI Customer Retention with the 90-day repeat purchase rate and cohort matrix](docs/phase_06/screenshots/customer-retention.png)

**Profitability** shows recorded profit, weighted margins, and performance by subcategory and discount band.

![Power BI Profitability with profit and margin KPIs and product and discount comparisons](docs/phase_06/screenshots/profitability.png)

## Phase 7 deliverables

- [One-page executive summary](docs/phase_07/executive_summary.md) with recommended actions, owners, and follow-up KPIs.

## Working tools

Python supplies reproducible profiling and ingestion. SQLite supplies SQL modeling, and Power BI provides the reporting layer.

Phase 2 preserves every source row, normalizes 241 product-name labels in a derived field, and flags rows 3406 and 3407 for duplicate review. Thirty-two product IDs still have multiple names after normalization. The model preserves those variants and checks joins for row and sales preservation.

Phase 3 covers monthly sales and order trends, category and regional contributions, and average order value. Phase 4 covers eligible repeat purchasing and monthly cohort retention using first observed purchase dates. Phase 5 covers recorded profitability, discount patterns, loss concentrations, and fixed-window profit by observed repeat behavior.
