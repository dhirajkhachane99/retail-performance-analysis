# Phase 4 customer retention analysis

**181 of 790 eligible customers (22.91%) placed a second distinct order within 90 days of their first observed purchase.** 3 of the 793 observed customers lack a full 90-day window and are excluded from this denominator. Use this as a historical baseline for a CRM review and a future follow-up test.

## Observation rules

The available order history runs from 2014-01-03 through 2017-12-30. Completeness between those bounds is assumed. First observed purchase can follow earlier activity outside this file. Distinct orders on the same day count as a repeat, and elapsed days 0 through 90 are included. Date filtering for a cohort preserves its later order history. Returns and cancellation status are unavailable.

## Repeat purchasing measures

| Measure | Customers | Denominator | Rate |
| --- | --- | --- | --- |
| Repeat within 90 days, eligible customers | 181 | 790 | 22.91% |
| Two or more orders anywhere in recorded history | 781 | 793 | 98.49% |

The full-history repeat share pools unequal follow-up lengths. The eligible 90-day metric gives every included customer the same fixed return window.

## Segment comparison

![Segment repeat rates](segment_repeat_rates.png)

| Segment | Observed customers | Eligible customers | Repeat within 90 days | Rate |
| --- | --- | --- | --- | --- |
| Consumer | 409 | 407 | 101 | 24.82% |
| Corporate | 236 | 236 | 49 | 20.76% |
| Home Office | 148 | 147 | 31 | 21.09% |

Segment rates describe the recorded populations. Cohort timing and customer mix can differ. Use the counts and cohort breakdown to decide where to investigate before allocating campaign resources.

## Monthly cohort retention

![Monthly retention heatmap](cohort_retention.png)

Each row contains customers grouped by first observed purchase month. Each cell measures customers who purchased in that specific calendar month as a share of the original cohort. Month zero includes their initial purchase. Later-month purchasing can rise after a quiet month. A customer can return after several inactive months.

A cell requires the entire activity month to lie within the observed bounds. January 2014 and December 2017 are partial-boundary months. These cells and future activity months have NULL retention. Observable months with no purchases have zero retention. The heatmap shows ages 0–12, and results.json retains the complete age grid.

| First observed year | Customers |
| --- | --- |
| 2014 | 595 |
| 2015 | 136 |
| 2016 | 51 |
| 2017 | 11 |

Most customers are first observed in the earliest recorded year. Later cohorts are small and measure first appearance within this extract. This structure limits claims about acquisition trends and comparisons across customer vintages.

### Weighted retention by cohort age

| Age in months | Observable cohorts | Eligible cohort customers | Purchasing customers | Retention |
| --- | --- | --- | --- | --- |
| 0 | 41 | 761 | 761 | 100.00% |
| 1 | 41 | 792 | 79 | 9.97% |
| 2 | 40 | 790 | 61 | 7.72% |
| 3 | 39 | 789 | 77 | 9.76% |
| 4 | 39 | 789 | 70 | 8.87% |
| 5 | 38 | 787 | 66 | 8.39% |
| 6 | 37 | 786 | 84 | 10.69% |
| 7 | 37 | 786 | 84 | 10.69% |
| 8 | 36 | 785 | 79 | 10.06% |
| 9 | 35 | 782 | 72 | 9.21% |
| 10 | 35 | 782 | 87 | 11.13% |
| 11 | 35 | 782 | 90 | 11.51% |
| 12 | 34 | 780 | 90 | 11.54% |

Each weighted rate uses total purchasing customers divided by total customers in eligible cohorts at that age. The contributing cohorts change by age. This table describes monthly activity and should be interpreted with the cohort sizes visible in the heatmap.

### Eligible 90-day rates by first-observed cohort

| Cohort | Size | Eligible for 90 days | Repeat within 90 days | Rate |
| --- | --- | --- | --- | --- |
| 2014-01 | 32 | 32 | 4 | 12.50% |
| 2014-02 | 24 | 24 | 6 | 25.00% |
| 2014-03 | 65 | 65 | 12 | 18.46% |
| 2014-04 | 56 | 56 | 11 | 19.64% |
| 2014-05 | 56 | 56 | 11 | 19.64% |
| 2014-06 | 48 | 48 | 6 | 12.50% |
| 2014-07 | 44 | 44 | 11 | 25.00% |
| 2014-08 | 49 | 49 | 15 | 30.61% |
| 2014-09 | 68 | 68 | 21 | 30.88% |
| 2014-10 | 42 | 42 | 9 | 21.43% |
| 2014-11 | 62 | 62 | 21 | 33.87% |
| 2014-12 | 49 | 49 | 10 | 20.41% |
| 2015-01 | 7 | 7 | 2 | 28.57% |
| 2015-02 | 7 | 7 | 1 | 14.29% |
| 2015-03 | 18 | 18 | 4 | 22.22% |
| 2015-04 | 12 | 12 | 1 | 8.33% |
| 2015-05 | 12 | 12 | 1 | 8.33% |
| 2015-06 | 12 | 12 | 3 | 25.00% |
| 2015-07 | 8 | 8 | 2 | 25.00% |
| 2015-08 | 12 | 12 | 3 | 25.00% |
| 2015-09 | 16 | 16 | 4 | 25.00% |
| 2015-10 | 9 | 9 | 4 | 44.44% |
| 2015-11 | 10 | 10 | 2 | 20.00% |
| 2015-12 | 13 | 13 | 2 | 15.38% |
| 2016-01 | 6 | 6 | 1 | 16.67% |
| 2016-02 | 2 | 2 | 1 | 50.00% |
| 2016-03 | 6 | 6 | 3 | 50.00% |
| 2016-04 | 7 | 7 | 3 | 42.86% |
| 2016-05 | 7 | 7 | 2 | 28.57% |
| 2016-06 | 8 | 8 | 2 | 25.00% |
| 2016-07 | 2 | 2 | 0 | 0.00% |
| 2016-08 | 4 | 4 | 0 | 0.00% |
| 2016-10 | 1 | 1 | 1 | 100.00% |
| 2016-11 | 6 | 6 | 1 | 16.67% |
| 2016-12 | 2 | 2 | 0 | 0.00% |
| 2017-03 | 3 | 3 | 1 | 33.33% |
| 2017-04 | 1 | 1 | 0 | 0.00% |
| 2017-06 | 1 | 1 | 0 | 0.00% |
| 2017-07 | 2 | 2 | 0 | 0.00% |
| 2017-09 | 1 | 1 | 0 | 0.00% |
| 2017-10 | 2 | 0 | 0 | Unavailable |
| 2017-11 | 1 | 0 | 0 | Unavailable |

Rates for small cohorts are sensitive to a few customers. Within a recent cohort, only customers whose individual first-purchase date permits 90 days of follow-up enter its eligible denominator.

## Connection to the Phase 3 sales comparison

| Period | Purchasing customers | At least two orders in period | Period repeat share | Observed before period | First observed in period |
| --- | --- | --- | --- | --- | --- |
| Jan-Nov 2016 | 600 | 332 | 55.33% | 551 | 49 |
| Jan-Nov 2017 | 660 | 430 | 65.15% | 649 | 11 |

These period shares count repeated purchasing within the same eleven-month window. They use a different denominator and time rule from the 90-day cohort metric. The prior-history counts refer to active customers first observed before each period. They do not establish the source of sales growth.

## Recommended follow-up

| Owner | Action | Measurement |
| --- | --- | --- |
| CRM | Design a post-purchase follow-up test and compare equally eligible groups | 90-day repeat purchase rate with full follow-up, plus profit guardrails |
| Retail analytics | Review cohort sizes and mix before treating segment differences as an opportunity | Cohort-specific rates, eligible counts, and segment composition |
| Finance and merchandising | Check profitability of repeat purchasing before selecting incentives | Recorded profit and margin by purchasing group in Phase 5 |

No campaign lift or revenue gain has been measured in this phase. Detailed profitability analysis is next.

## Reproduce the analysis

Run the retention section in [Retail analysis](../../notebooks/02_retail_analysis.ipynb). The notebook uses the existing SQLite database, matplotlib, and numpy. It executes `sql/05_retention_models.sql` as temporary session views and runs the named queries in `sql/06_retention_analysis.sql`. The Phase 2 database remains the input. The saved results include customer IDs for traceability and contain no customer names.

All 5019 checks passed. Independent source validation deduplicates order lines by Order ID, reconstructs each customer's order sequence, and verifies every customer status, cohort count, cell observation flag, cell rate, segment summary, weighted rate, and comparable-period count. The source hash must match the database metadata. See `validation.json` and `results.json`.
