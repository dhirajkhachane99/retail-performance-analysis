# Interview preparation

This guide covers Phases 1 through 6, including validated SQL findings and the three-page Power BI project. The three report pages and their KPI measures were verified in Power BI Desktop. Practice the answers and explain each decision in your own words. Describe personal ownership according to the work you understand and performed. The project files were created with Codex assistance.

## A 60-second project explanation

“This retail analytics portfolio project uses Sample Superstore to examine sales, repeat purchasing, and profitability across 9,994 order lines. It includes a validated SQLite model and reproducible SQL analysis. Comparable January–November sales grew 26.78%, while AOV fell 1.30%. The eligible 90-day repeat purchase rate is 22.91%. Overall recorded profit margin is 12.47%, with Furniture at 2.49% and Tables generating a net loss of 17,725.48. The analysis identifies high-discount loss concentrations for review, documents the limits of causal interpretation, and validates results against the original CSV. A three-page Power BI project brings those measures together. Its embedded data and measure arithmetic reconcile to the saved SQL outputs.”

## Business understanding

**What business problem does the project address?**

Retail managers need to understand which categories and regions contribute to sales and profit, and whether customers return. The project will connect those measurements to category, promotion, and customer-retention decisions. A performance decline has yet to be established.

**Who are the stakeholders?**

The retail manager needs sales and order trends. CRM needs repeat-purchase and cohort measures. Merchandising and finance need category profitability comparisons. Leadership needs supported priorities and follow-up metrics.

**Why is this called a retail project?**

The supplied file has retail transactions and no channel field. Its contents alone cannot establish online purchasing. The project title reflects the available evidence.

**What has actually been completed?**

Phase 1 defined scope and metrics, documented 21 columns, and profiled the source. Phase 2 created a reproducible SQL database with raw and typed tables, cleaning views, an order view, customer and product dimensions, review flags, and validation evidence. Phase 3 measured sales trends, group contributions, order growth, and AOV. Phase 4 added repeat purchase rates and monthly cohorts. Phase 5 examined margins, discount bands, loss concentrations, comparable-period profit, and first-90-day profit by observed repeat behavior. The analytical phases include charts and independent source reconciliation. Phase 6 packages the sales, retention, and profitability views in Power BI and reconciles the model inputs and measure arithmetic to SQL.

## Dataset and quality

**What is the grain? Why does it matter?**

The grain is a recorded order line, uniquely identified by Row ID in this file. There are 2,471 multi-line orders. Counting rows as orders would overcount activity, so order metrics use distinct Order IDs or the order-level view.

**What quality problems were found?**

The file requires Windows-1252 decoding. Product labels contain outer or nonbreaking spaces. One business-record pair matches apart from Row ID. Thirty-two product IDs map to multiple names after normalization. Currency and financial definitions are unresolved.

**Were there missing values or exact duplicate rows?**

No empty or whitespace-only cells were found. Row IDs are unique, and full rows including Row ID have no exact duplicates. Excluding Row ID reveals one repeated pair, with Row IDs 3406 and 3407.

**Why retain the repeated pair?**

The source has distinct Row IDs and no evidence proving an ingestion error. Both records are flagged and retained. This preserves traceability and avoids an unsupported change to revenue and profit.

**Why retain negative profit?**

There are 1,871 negative-profit lines. A loss is a valid financial observation to investigate. Removing these rows would overstate profitability.

**What did the whitespace cleaning do?**

SQL replaces nonbreaking spaces with ordinary spaces and trims outer spaces in a new product_name_clean field. It changes 241 labels. Original labels remain available in the raw and typed layers.

**How were dates handled?**

Both source date columns parse as month/day/year and are stored as ISO dates. Shipping days is the calendar-day difference. The original dates remain as raw text. No shipment-before-order cases were found.

**What does data quality checking fail to establish?**

Valid types and reconciled totals establish internal consistency for the supplied extract. They do not verify the original publisher, extraction completeness, currency, or accounting definitions against a source system.

## SQL and modeling

**Why use Python and SQLite?**

Python's standard library supports CSV decoding, exact Decimal parsing, validation, and repeatable database creation. SQLite supplies portable SQL storage and transformations without a database server. SQL files expose the schema, cleaning, grouping, and validation queries.

**What is the difference between raw, typed, and clean layers?**

The raw table retains every field as source text. The typed table enforces IDs, dates, positive quantities, discount bounds, and scaled numerical values. The clean view adds normalized labels, month fields, shipping days, and review flags. The layers keep transformations traceable.

**Why store monetary values as scaled integers?**

Sales and Profit have up to four decimal places. Multiplying by 10,000 allows exact integer storage and addition in SQLite. Python Decimal checks the conversion. Source text is preserved. Reporting divides amounts by 10,000 and rounds only for display.

**What trade-off does this choice introduce?**

Every consumer must respect the scale. New data with more than four decimal places fails validation and requires a deliberate scale change. Integer overflow is also checked. This avoids silent rounding.

**How did you prevent duplicate joins?**

Customer and product dimension views group to unique IDs. Tests check their counts and verify that joins preserve line count and sales. The product dimension leaves the name blank for ambiguous IDs while keeping variant counts and line-level labels.

**Why avoid choosing the first name for conflicting product IDs?**

There is insufficient evidence to choose an authoritative name. Choosing one would silently relabel sales. Category analysis remains possible because Category and Sub-Category are consistent within each ID.

**Which SQL concepts appear in the project?**

CREATE TABLE and CHECK constraints define storage. JOIN connects lines to review flags and dimensions. COUNT OVER PARTITION BY identifies repeated raw records. GROUP BY and SUM build order totals. CASE adds review flags and handles product-name ambiguity. DATE and JULIANDAY support date transformations. NULLIF protects ratio calculations from a zero denominator.

**How does the window function differ from GROUP BY here?**

The duplicate-count window preserves each source line and annotates it with its group size. GROUP BY collapses lines into one order row when producing the orders view.

**How is the build repeatable?**

One command reads the same source and SQL files. It builds a temporary database and validates it before replacing the published database. Source hashing identifies the exact input. Repeated runs preserve the analytical results.

**How did you validate the model?**

Twenty-three checks passed. These include raw text preservation, field-level typing reconciliation, row counts, distinct orders, dimension grains, exact sales and profit totals, quantities, consistent attributes, retained losses, safe joins, and database integrity. The receipt records actual and expected values.

**What totals were reconciled?**

Recorded Sales of 2297200.8603, recorded Profit of 286397.0217, and Quantity of 37,873. All 9,994 lines contribute. Currency is unverified. These totals are reconciliation baselines.

## Metrics and upcoming analysis

**How did you calculate profit margin and AOV?**

Profit margin equals total recorded Profit divided by total Sales, multiplied by 100. AOV equals total Sales divided by distinct orders under the same filter scope. Margin is calculated from totals. Zero denominators return blank.

**How did you measure retention?**

The 90-day rate counts customers with a second distinct order within 90 elapsed days of their first observed order. The denominator includes only customers with a full 90 days of observation. Same-day distinct orders count. Monthly cohorts use first observed purchase month and show blank for unobservable future months. The observed rate is 181 divided by 790, or 22.91%.

**Why say first observed purchase?**

The history begins in 2014. A customer's first order in the extract may follow purchases made before the file began. The cohort describes available history.

**Can the project measure churn or customer lifetime value now?**

Churn needs a documented inactivity rule and sufficient follow-up. Lifetime value needs a defined horizon and financial basis. Neither has been calculated. The completed customer measures cover repeat purchasing and cohort retention.

**Can you conclude that discounting causes lower profit?**

The later analysis can describe associations within relevant categories and periods. Product mix, costs, and selection can influence both discount and profit. Establishing a causal effect needs additional evidence, such as a controlled test.

**What business improvement did this project deliver?**

The current deliverables are a validated analytical foundation and sales, retention, and profitability analyses. Business impact has yet to be measured. The findings identify areas for review and provide a repeat purchase baseline and profit guardrails for a proposed CRM test. Proposed actions need evaluation through follow-up metrics.

## Code exercises to prepare

1. Explain each view in `sql/02_models.sql` and its grain.
2. Run `sql/03_validation.sql` and interpret the scaled totals.
3. Calculate distinct order counts and explain why line counts differ.
4. Join clean lines to dim_products and verify that totals stay consistent.
5. Trace rows 3406 and 3407 through raw and clean layers.
6. Rebuild the database and inspect `docs/phase_02/validation.json`.

## Resume wording for the current stage

Adapt these statements to your actual contribution and understanding.

- Developed a reproducible SQLite retail data model covering 9,994 order lines and 5,009 orders, with raw-data traceability and 23 validation checks.
- Documented KPI definitions and data-quality decisions, preserving exact source financial values and resolving product-label handling for safe analytical joins.

- Analyzed comparable January–November periods and identified 26.78% recorded sales growth alongside 28.45% order growth and a 1.30% AOV decline, supported by SQL and 245 source reconciliation checks.

Add dashboard details after that phase is completed and verified.

## Phase 3 sales analysis questions

**Why compare January through November?**

December 2017 crosses the observed end boundary of December 30. The primary comparison uses the same January–November months in 2016 and 2017. Both windows lie inside the available bounds. Completeness of the source within those bounds is still an assumption. Annual recorded totals are included as context.

**What is the main sales finding?**

Recorded sales grew from 512,206.56 to 649,385.94, a 26.78% increase. Orders rose from 1,139 to 1,463, while AOV declined from 449.70 to 443.87. The arithmetic shows order-volume growth offsetting lower basket value.

**Which groups contributed most?**

Office Supplies contributed 69,717.82, or 50.82% of the total sales increase. West contributed 66,117.59, or 48.20%. These are overlapping views of the same growth and should be interpreted within their respective dimensions.

**How is contribution different from growth rate?**

Group growth rate divides the group's sales change by its own baseline sales. Share of net growth divides the group's change by total business sales change. Office Supplies grew 47.77% and contributed 50.82% of total net growth in the chosen windows.

**What happened within sub-categories?**

Binders contributed 34,793.86 of growth and Phones contributed 31,120.25. Machines declined by 13,329.65. Phase 5 adds margin and loss analysis to these sales findings.

**How did you distinguish order volume from AOV?**

Sales equals orders multiplied by AOV. The symmetric decomposition allocates 144,758.55 to order-count movement and -7,579.17 to AOV movement. These sum to the 137,179.38 recorded sales increase. It averages the two sequencing choices for allocating the interaction. It is an accounting explanation, with operational causes still requiring investigation.

**Did you check concentration and margin?**

The five largest orders represented 9.95% of baseline sales and 8.28% of current-period sales. Recorded profit margin increased from 12.48% to 13.08%, a 0.61 percentage-point change calculated from unrounded totals. Phase 5 provides detailed profitability analysis.

**How did you validate Phase 3?**

The script independently reads the original CSV using Python Decimal and compares SQL sales by month and group, period totals, orders, customers, quantities, date-bound flags, and top-five concentration. All 245 checks passed. The volume/AOV decomposition also reconciles. Both saved charts were visually inspected.

**What would you recommend based on this phase?**

Review the order-growth pattern alongside AOV and margin. Investigate Office Supplies and West because of their contributions. Examine the Machines decline before choosing an intervention. Use retention and profitability phases to distinguish sustainable repeat purchasing and profitable growth from other observed changes.

**What cannot be concluded yet?**

The evidence does not identify the operational cause of order growth, the cause of the Machines decline, or the effect of a promotion. It describes recorded historical activity. Currency, financial definitions, and extraction completeness remain unverified.

## Phase 4 retention questions

**What is the main retention finding?**

Of 793 observed customers, 790 have at least 90 days of follow-up. Among those, 181 place a second distinct order within 90 days of their first observed purchase, giving a 22.91% rate. Three customers are excluded because their follow-up is incomplete.

**Why calculate eligibility before evaluating repeat behavior?**

Every customer in the denominator needs the same opportunity to repeat. Including recent customers solely because they already repeated would select on the outcome. The SQL first checks whether first purchase plus 90 days is on or before December 30, 2017.

**How do same-day and day-90 orders work?**

Distinct orders on the first observed date count as repeats. A second order exactly 90 days later qualifies. A second order 91 days later falls outside the window. Order lines are aggregated to distinct orders before ranking. Two actual customers have same-day first and second orders in this extract.

**How does the cohort heatmap work?**

Customers are assigned to one of 42 first-observed-purchase month cohorts. A cell counts distinct members who purchase at a given calendar-month age, divided by the original cohort size. The displayed heatmap covers ages 0 through 12. The underlying results retain the full grid.

**What is the difference between blank and zero retention?**

A blank cell lacks a full observable calendar month. A zero cell has a fully observed month and no purchasers. January 2014 begins before the first observed order, and December 2017 ends after the latest observed order, so their activity-month cells remain blank under the conservative coverage rule.

**Can monthly retention rise after falling?**

Yes. This metric measures purchasing in each specific month. Customers can skip a month and return later. The cohort denominator remains fixed.

**How did the segments compare?**

Consumer has 101 repeats among 407 eligible customers, or 24.82%. Corporate has 49 of 236, or 20.76%. Home Office has 31 of 147, or 21.09%. These are descriptive differences. Cohort mix and other factors require review before choosing a targeted intervention.

**Why is the full-history repeat share much higher?**

The full-history share is 781 of 793, or 98.49%, counting two or more orders anywhere in the recorded history. Many customers have years to repeat. The 90-day rate applies a fixed window and an eligibility rule. Each metric answers its own defined question.

**What did the comparable period repeat shares show?**

The share of purchasing customers with at least two orders during January–November rose from 332 of 600, or 55.33%, in 2016 to 430 of 660, or 65.15%, in 2017. That is a 9.82 percentage-point difference. Both use the same eleven calendar months. These period measures have a different denominator from first-purchase cohort retention.

**What limits conclusions about acquisition and recent cohorts?**

The first-observed customer counts by year are 595 in 2014, 136 in 2015, 51 in 2016, and 11 in 2017. Earlier purchases are unavailable, and later cohorts are very small. First appearance within this file cannot establish true customer acquisition timing or an acquisition decline.

**How were the calculations validated?**

Independent Python logic reconstructs distinct orders from the original CSV, sequences every customer's purchases, and checks every status and cohort cell. All 5,019 source reconciliation checks passed. A targeted in-memory SQL regression test passed same-day, day-90, day-91, exact eligibility, partial-month, and zero-versus-blank cases. Both charts were visually inspected.

**What is the next business action?**

Use the 22.91% rate as a historical baseline for designing a post-purchase CRM test with full 90-day follow-up. Check customer and cohort mix before targeting segments. Phase 5 supplies candidate profit guardrails for evaluating incentives. Campaign impact still needs to be measured.

**How could you describe this work on a resume?**

“Built SQL cohort and repeat-purchase analysis for 793 retail customers, measured a 22.91% eligible 90-day repeat purchase rate, and validated 42 monthly cohorts through independent source reconciliation and boundary checks.”

## Additional retention practice

1. Explain ROW_NUMBER and why Order ID breaks same-date ranking ties.
2. Trace eligibility and second-purchase dates in `sql/05_retention_models.sql`.
3. Explain why COUNT DISTINCT customer_id is needed for monthly activity.
4. Compare monthly retention, eligible 90-day repeat purchasing, and period repeat share.
5. Run the retention boundary checks in [Retail analysis](../notebooks/02_retail_analysis.ipynb) and describe each boundary case.

## Phase 5 profitability questions

**What are the main profitability findings?**

All-history recorded Profit is 286,397.02 on Sales of 2,297,200.86, giving a 12.47% margin. Furniture's margin is 2.49%. Tables has the largest net sub-category loss at 17,725.48. All 933 lines with discounts above 40% have negative recorded Profit. The findings prioritize reviews of category mix and promotion economics.

**How does recorded profit differ from gross profit or net income?**

The supplied column is named Profit, and its cost and accounting scope are unverified. The project uses recorded Profit consistently. A gross-profit or net-income interpretation requires source documentation explaining included revenue and costs.

**How did you calculate overall margin?**

Total Profit divided by total Sales, multiplied by 100. Both amounts preserve source precision. This calculation weights line margins by their sales amounts. Averaging individual line percentages would answer a different question.

**Why does the overall 12.47% margin differ from the Phase 3 result?**

The 12.47% margin covers all recorded history. Phase 3 compares January–November 2016 and 2017, where margins are 12.48% and 13.08%. The reporting populations and time windows differ.

**What is negative-profit magnitude?**

It is the sum of absolute negative Profit values on loss-making lines. Positive-profit lines contribute 442,528.31 and negative-profit lines contribute -156,131.29. Together they reconcile to net Profit of 286,397.02. These displayed values are rounded from exact source totals.

**Why distinguish loss-making lines from net-loss orders?**

One order can contain profitable and unprofitable lines. The dataset has 1,871 loss-making lines and 1,022 net-loss orders after summing line Profit by Order ID. The distinction matters when deciding whether to investigate products, baskets, or whole orders.

**Which losses are most concentrated?**

Binders, Tables, and Machines account for 101,041.31, or 64.72%, of all negative-profit magnitude. Binders and Machines remain net profitable overall because their positive lines offset losses. Tables is net loss-making.

**Which geographic findings matter?**

Central has the lowest regional margin at 7.92% and the largest regional negative-profit magnitude at 56,314.88. Texas has net Profit of -25,729.36 and negative-profit magnitude of 36,813.19. These are different summaries of the same underlying transactions and should be interpreted at their stated geographic grain.

**How were discount bands selected?**

For an interpretable first comparison, the project uses zero discount, greater than zero through 20%, greater than 20 through 40%, and greater than 40%. These are analyst-selected descriptive bands. Exact boundary checks ensure that 20% and 40% enter the intended groups.

**What was observed for discounts above 40%?**

The band contains 933 lines, all with negative Profit. Its recorded Profit is -99,558.59, its margin is -77.40%, and it contributes 63.77% of all negative-profit magnitude. This association identifies products and promotion rules for investigation.

**How did you reduce category-mix bias?**

The heatmap compares discount bands within each sub-category and displays line counts. Product mix, location, timing, costs, and selection can still differ within sub-categories. A controlled test or additional causal evidence would be needed to estimate an effect of changing discounts.

**Why can a profit margin be below -100%?**

If the magnitude of recorded negative Profit exceeds recorded Sales, the ratio is below -100%. Appliances in the highest-discount band has a recorded margin of about -255.1%. The project preserves this observation. Detailed cost records would be needed to explain its accounting basis.

**Did you subtract discounts again when calculating Profit?**

Sales and Profit are used as supplied. Discount is a descriptive field for grouping. Applying an additional discount adjustment requires confirmed source definitions to avoid changing the intended financial measures.

**How did you connect profitability to retention?**

Only the 790 customers eligible for 90-day follow-up are included. Each customer's initial order and all distinct orders through elapsed day 90 are aggregated. Customers are then grouped by whether they repeat within that window. The comparison preserves the same observation horizon.

**What did the retention profitability comparison show?**

The 181 repeat customers have recorded first-90-day profit of 114.42 per customer and an 11.87% margin. The 609 customers without a repeat in that window have profit of 50.51 per customer and a 10.07% margin. These groups are selected by observed behavior. The differences cannot estimate campaign lift or the effect of making someone repeat.

**What recommendations follow from Phase 5?**

Review Tables and the largest loss concentrations for product mix and pricing issues. Investigate high-discount cells before testing revised promotion rules. Evaluate a CRM follow-up test using both the 90-day repeat rate and profit per customer, including incentive costs when available. Financial gains have yet to be measured.

**How did you validate profitability?**

All 953 source reconciliation checks passed. Independent Python Decimal calculations verify grouped Sales, Profit, losses, discount totals, net-loss orders, comparable periods, and fixed-window customer groups. The largest loss-line IDs are matched to the CSV. A separate test verifies exact discount-band boundaries. Both charts were visually inspected and the analysis rebuilt successfully.

**How could you describe Phase 5 on a resume?**

“Analyzed retail profitability and discount patterns across 9,994 order lines, identified loss concentrations and low-margin categories, and reconciled findings through 953 source checks.”

## Additional profitability practice

1. Explain the positive-profit and negative-profit bridge to net Profit.
2. Recalculate a category margin from unrounded scaled totals.
3. Explain why category losses, regional losses, and discount losses overlap.
4. Run the discount boundary checks in [Retail analysis](../notebooks/02_retail_analysis.ipynb) and explain the 20% and 40% boundaries.
5. Inspect `sql/07_profitability_models.sql` to confirm the 90-day customer window and eligibility rule.
6. Explain the evidence needed before claiming that a promotion change would increase profit.

## Phase 6 Power BI

**How would you demo the report?**

1. Start on Sales Overview. Show 2,297,200.86 in recorded sales, 5,009 distinct orders, and 458.61 average order value across the extract. Use the monthly, category, and region charts to explain where sales are concentrated. The 26.78% growth card compares January–November 2017 with the same months of 2016.
2. Open Customer Retention. Explain that 181 of 790 eligible customers repeated within 90 days, or 22.91%. Compare segments, then use the cohort matrix to explain the difference between a fully observed zero and a blank unobservable month.
3. Open Profitability. Point out 286,397.02 in recorded profit and a 12.47% overall margin. Use the subcategory chart to locate Tables and the discount chart to discuss where lower margins merit investigation.

**Why did you use separate tables for sales and retention?**

Order Lines has one row per recorded order line. Customers has one row per customer with eligibility and repeat flags calculated over the full observed order history. Cohorts has one row per first-purchase month and elapsed calendar month. Segment selections update the customer-grain measures. The matrix shows all segments because its SQL input is aggregated at cohort-month and elapsed-month grain.

**How do the DAX measures handle totals?**

Recorded sales and profit sum scaled integers and divide by 10,000. Orders uses DISTINCTCOUNT on Order ID, so category-level orders may overlap. AOV divides recorded sales by distinct orders. Profit margin divides total profit by total sales. The 90-day repeat rate uses eligible customers as its denominator. Matrix cells divide the active count by the observable cohort size using DIVIDE so immature cells return blank.

**What did you verify against SQL?**

The [Power BI notebook](../notebooks/03_power_bi.ipynb) reads the embedded Power BI partition data, recomputes KPI arithmetic, and compares results with the saved Phase 3–5 SQL outputs. All 4,366 comparisons passed, covering overview totals, monthly sales, comparable growth, segment repeat rates, the full 2,016-cell cohort grid, discount bands, and profitability breakouts. All three pages rendered in Desktop while signed out. The saved DAX query evaluated 12 measures against SQL-based expectations, including month-one cohort retention, and returned 12 passes.

**What assumptions should you mention?**

The data describes recorded activity. The cutoff is December 30, 2017, so the growth comparison excludes December and cohort cells require fully observed calendar months. Same-day distinct orders qualify as repeats. Currency and the scope of recorded Profit are unverified. Discount patterns can guide investigation, and causal claims would require additional evidence.

## Phase 7 portfolio presentation

Use the [executive summary](phase_07/executive_summary.md) for the decision and KPI discussion. Rehearse the [three-minute walkthrough](phase_07/portfolio_walkthrough.md) with Power BI Desktop open. Ask the interviewer whether they want to go deeper into comparable-period sales, cohort maturity, or profit validation.
