# Data dictionary

Source is `Datasets/Sample - Superstore.csv`. Observed grain is one recorded order line. Types below are proposed clean SQL types. Meanings follow column names and observed structure unless marked unresolved.

| Source column | Proposed type | Meaning and handling |
| --- | --- | --- |
| Row ID | INTEGER | Unique recorded row identifier in this file |
| Order ID | TEXT | Order identifier. Repeats across product lines |
| Order Date | DATE | Recorded purchase date. Parse month/day/year |
| Ship Date | DATE | Recorded shipment date. Parse month/day/year |
| Ship Mode | TEXT | Shipping service category |
| Customer ID | TEXT | Customer identifier for observed purchase history |
| Customer Name | TEXT | Customer display name. Use IDs in analysis outputs |
| Segment | TEXT | Recorded customer segment |
| Country | TEXT | Recorded country. All observed values are United States |
| City | TEXT | Recorded city. Address role is unverified |
| State | TEXT | Recorded state |
| Postal Code | TEXT | Geographic code. Preserve text representation |
| Region | TEXT | Central, East, South, or West |
| Product ID | TEXT | Source product identifier. Some IDs have multiple names |
| Category | TEXT | Furniture, Office Supplies, or Technology |
| Sub-Category | TEXT | Product grouping within Category |
| Product Name | TEXT | Source product label. Normalize whitespace while retaining original |
| Sales | DECIMAL | Recorded line sales. Currency and adjustment treatment require source definitions |
| Quantity | INTEGER | Recorded line quantity. All observed values are positive whole numbers |
| Discount | DECIMAL | Recorded discount fraction, observed from 0 to 0.8. Exact price basis is unverified |
| Profit | DECIMAL | Recorded line profit. Negative values are retained. Accounting scope is unverified |

SQLite will require an explicit precision strategy because DECIMAL affinity does not guarantee exact decimal storage. Phase 2 should preserve raw numeric text and reconcile numerical outputs with Python Decimal totals.

## Proposed derived fields

| Field | Rule | Purpose |
| --- | --- | --- |
| order_month | First date of the calendar month of Order Date | Monthly reporting |
| shipping_days | Ship Date minus Order Date in calendar days | Delivery operations context |
| first_observed_order_date | Minimum Order Date per Customer ID over full available history | Cohort assignment |
| cohort_month | Month of first_observed_order_date | Monthly retention grouping |
| months_since_first_purchase | Calendar-month difference between order_month and cohort_month | Retention matrix position |

Source Sales will be summed as supplied. A second discount adjustment requires confirmed financial definitions. Profit margin will use aggregated Profit divided by aggregated Sales.
