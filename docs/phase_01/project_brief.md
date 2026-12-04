# Phase 1 project brief

## Problem statement

A retail management team needs a consistent view of sales, repeat purchasing, and profitability across time, product categories, customer segments, and regions. This project will identify observed patterns and support decisions about category reviews, promotion investigations, and customer retention activities.

This is a portfolio business scenario. The supplied CSV provides the evidence for analysis. Declining sales or weak retention are hypotheses to investigate.

## Objectives and stakeholders

| Objective | Business question | Decision owner | Planned evidence |
| --- | --- | --- | --- |
| Understand sales performance | How do sales, orders, and average order value change over comparable periods? | Retail manager | Monthly trends and contributions by category and region |
| Measure repeat purchasing | How often do eligible customers return within 90 days of their first observed purchase? | CRM team | Repeat purchase rate and monthly cohort heatmap |
| Evaluate profitability | Which sub-categories and regions combine material sales with low or negative profit? | Merchandising and finance | Profit, margin, and discount comparisons |
| Prioritize action | Which findings justify an operational review or test? | Retail leadership | Recommendations with evidence and follow-up metrics |

## Scope

Analyze the supplied order lines, their recorded customer IDs, product attributes, geography, dates, Sales, Quantity, Discount, and Profit. Compare complete calendar periods only after documenting a coverage assumption. Use first observed purchase for customer cohorts because earlier customer history is unavailable.

The file has no sales-channel field, return status, cancellation status, marketing spend, acquisition cost, or detailed cost components. Financial analysis will use source-recorded Profit and Sales. Attribution of discount effects will remain observational. The historical dataset supports a portfolio study of its recorded period.

## Working metric definitions

| Metric | Definition and rule |
| --- | --- |
| Recorded sales | Sum of source Sales, pending verification of tax, discount, and return treatment |
| Recorded profit | Sum of source Profit, with its accounting scope pending verification |
| Profit margin | Sum of Profit divided by sum of Sales, multiplied by 100. Return blank for a zero denominator |
| Orders | Distinct Order ID values in the selected population |
| Purchasing customers | Distinct Customer ID values in the selected population |
| Average order value | Sum of Sales divided by distinct orders within the same scope |
| Units sold | Sum of Quantity |
| Period repeat customer share | Customers with at least two distinct orders during a selected period divided by all purchasing customers in that period |
| 90-day repeat purchase rate | Customers with a distinct later order within 90 elapsed days of first observed purchase divided by customers whose first observed purchase is at least 90 days before the observation cutoff |
| Monthly cohort retention | Distinct customers purchasing in month M after their first observed purchase month divided by the initial cohort size |

Retention implementation will count a second distinct order on the same day as a repeat order, including elapsed day zero. It will use full available history to establish first observed purchase. Filters on cohort date will select cohorts without truncating their follow-up. Monthly cohort cells require a fully observed calendar month and show blank for immature follow-up. Cohort sizes will be visible.

Use December 30, 2017 as the provisional observation cutoff. This is the latest recorded order date. It requires an assumption about extraction completeness and makes December 2017 an incomplete calendar month for strict full-month comparisons. Revisit if source documentation establishes a later coverage cutoff.

## Completion criteria

- SQL transformations are reproducible and their totals reconcile to the raw file or a documented adjustment.
- Customer calculations count orders at order grain and apply consistent eligibility windows.
- Power BI uses the same metric definitions and agrees with SQL totals.
- Recommendations cite measured findings and identify an owner and a follow-up KPI.
- The README describes the source, assumptions, limitations, and how to reproduce the work.

## Phase 1 decisions

Use the supplied CSV as the controlling source. Read it using Windows-1252 and parse dates explicitly as month/day/year. Preserve source precision. Treat currency and profit accounting scope as unresolved. Plan SQLite for SQL work and Power BI for the dashboard. Preserve all source rows during assessment.
