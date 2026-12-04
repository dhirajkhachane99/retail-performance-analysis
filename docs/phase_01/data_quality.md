# Phase 1 data quality assessment

## Assessment outcome

The supplied file supports sales, repeat-purchase, and recorded-profit analysis with the rules below. Product-name conflicts require care when constructing dimensions. Source provenance, currency, financial definitions, and extraction completeness remain unresolved.

Evidence is reproducible through [Data preparation](../../notebooks/01_data_preparation.ipynb) and stored in `profile.json`. The assessment uses every row of the supplied file. Counts describe recorded observations.

## Profile

| Measure | Observed result |
| --- | --- |
| Rows and columns | 9,994 rows and 21 columns |
| Distinct orders | 5,009 |
| Distinct customers | 793 |
| Distinct product IDs | 1,862 |
| Order dates | January 3, 2014 through December 30, 2017 |
| Rows by order year | 2014 has 1,993, 2015 has 2,102, 2016 has 2,587, 2017 has 3,312 |
| Missing or whitespace-only cells | 0 across all 21 columns |
| Repeated Row IDs | 0 |
| Exact duplicate excess rows including Row ID | 0 |
| Duplicate excess rows excluding Row ID | 1 |
| Orders with multiple rows | 2,471 |

## Findings and treatment

| Finding | Evidence | Analytical consequence | Phase 2 treatment |
| --- | --- | --- | --- |
| Encoding requires explicit handling | UTF-8 decoding fails. Windows-1252 reads the file | Incorrect decoding may corrupt product labels | Use Windows-1252 on ingestion and UTF-8 for generated outputs. Original encoding metadata is unavailable |
| One repeated business record | 1 excess row after excluding Row ID, about 0.01% of rows | Automatic deletion could change totals without evidence of an ingestion error | Preserve both source rows and flag for review |
| Product IDs can have multiple names | 32 of 1,862 product IDs, about 1.72%, map to multiple names after outer trimming | A name-based product dimension can multiply joins or mislabel products | Retain line-level names, normalize whitespace, reassess mappings, and enforce uniqueness before dimension joins |
| Product-name whitespace varies | 16 rows have outer whitespace. 225 rows contain nonbreaking spaces. These counts can overlap | Labels may split into apparently distinct values | Replace nonbreaking spaces with ordinary spaces and trim outer whitespace in a derived field |
| Loss-making lines exist | 1,871 rows have negative Profit, about 18.72% | Removing them would bias profitability upward | Retain them and examine their category and discount patterns in the profitability phase |
| Financial definitions are unavailable | The file has Sales, Discount, and Profit but no definition sheet or currency column | Gross/net revenue labels, cost assumptions, and currency symbols could mislead | Use recorded Sales and recorded Profit until definitions are verified |
| Follow-up is bounded | Latest observed order is December 30, 2017 | Recent cohorts have less time to return | Apply 90-day eligibility and blank immature monthly cohort cells |

Product-name mapping is the main modeling risk. Its cause is unresolved. No unsupported source correction has been applied.

## Checks that passed

Both date columns parse completely as month/day/year. No shipment precedes its order. Sales, Quantity, Discount, and Profit parse as finite numeric values. Sales and Quantity are positive, quantities are whole numbers, and discounts lie between zero and one. Customer ID maps consistently to Customer Name and Segment. Product ID maps consistently to Category and Sub-Category. Order ID maps consistently to Order Date, Customer ID, Ship Date, and Ship Mode.

These checks cover the supplied extract. External order records and source-system definitions were unavailable for reconciliation.

## Raw reconciliation baselines

| Measure | Exact sum from source text using Python Decimal |
| --- | --- |
| Sales | 2297200.8603 |
| Profit | 286397.0217 |
| Quantity | 37873 |

These baselines retain all 9,994 rows. Report presentation may round to two decimal places, while transformations should preserve the underlying precision. Currency is unverified.

## Limits and phase handoff

The row is an observed order line and Row ID is unique. Repeated Order IDs represent multiple lines, so order counts must use distinct IDs. The file lacks return and cancellation indicators, acquisition records, and a channel field. Customer analysis will measure purchasing behavior in the supplied extract.

The date range spans four years, but extraction completeness is unverified. Annual row counts are descriptive coverage checks. Sales trends and explanations belong to later phases.

Phase 2 can proceed with documented assumptions. Build raw and clean layers, preserve source values, normalize text in derived fields, maintain order and customer identifiers, and reconcile every transformation to the raw baselines. Keep product joins at a verified unique grain.
