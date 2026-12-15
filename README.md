# TemanKopi Sales & Payments Performance Dashboard

**Tools:** PostgreSQL (SQL) · Looker Studio · Google Sheets
**Dashboard:** [Looker Studio link — add after publishing]
**Author:** Andrew Mathew

<!-- Add after publishing: ![Dashboard preview](images/dashboard.png) -->

## Business problem

TemanKopi is a coffee chain with 1,000 stores across Indonesia. Management wants one view that answers:

1. Is revenue really falling in 2026, or does it only look that way?
2. How do customers pay, and which payment methods carry more risk of cancellation?
3. Which locations, store formats and products drive revenue?
4. Do discounts lead to bigger baskets?
5. Can the data be trusted for these decisions?

## Data

A synthetic (randomly generated) practice dataset of 6 tables used in my data analyst bootcamp:
`stores` (1,000), `employees` (1,522), `customers` (4,000), `products` (1,000), `orders` (3,000), `order_items` (4,644).
Transactions run from January 2024 to September 2026.

Revenue is defined as `SUM(total_amount)` of orders with `status = 'completed'`.

## Approach

| Step | What I did | File |
| --- | --- | --- |
| 1. Data quality | Ran 6 checks on totals, order lines, prices, launch dates and customer segments before analysis | [`sql/03_data_quality_checks.sql`](sql/03_data_quality_checks.sql) |
| 2. Analysis | Wrote KPI queries with JOINs, CTEs, `FILTER`, and window functions (`LAG`, `SUM() OVER`) | [`sql/02_kpis_and_insights.sql`](sql/02_kpis_and_insights.sql) |
| 3. Modeling | Built two analysis-ready tables (order level and order-line level) and removed personal columns | [`sql/01_export_dashboard_data.sql`](sql/01_export_dashboard_data.sql) |
| 4. Dashboard | Built an interactive Looker Studio dashboard with KPI tiles, trend, payment mix, location and data quality views | [`LOOKER_STUDIO_BUILD_GUIDE.md`](LOOKER_STUDIO_BUILD_GUIDE.md) |

## Key insights

| # | Insight | Evidence | Recommendation |
| --- | --- | --- | --- |
| 1 | **2026 is not declining.** The yearly total looks down (Rp51.6M vs Rp67.5M) only because 2026 has 9 months of data. | Average monthly revenue: 2024 Rp5.83M, 2025 Rp5.63M (−3.6%), 2026 Rp5.73M (+1.9% vs 2025). | Report year-on-year using monthly averages or same-period comparisons. |
| 2 | **Digital payments dominate and are stable.** QRIS and e-wallets make up 60.2% of completed orders, QRIS alone 34.6%. | Digital share stayed between 59.0% and 61.2% each year. | Prioritise QRIS and e-wallet partnerships and promotions. |
| 3 | **Credit card orders are the biggest but riskiest.** | Credit card AOV Rp73,783 (highest) and cancellation rate 9.0% (highest; e-wallet is 7.2%). | Investigate card authorisation failures and checkout friction. |
| 4 | **Discounts raise basket size but also cancellations.** | Discounted orders: basket Rp81,131 before discount vs Rp69,864 (+16.1%); cancellation 8.3% vs 7.4%. | Keep discounts tied to a minimum spend, and track cancellations by campaign. |
| 5 | **Location matters more than store format.** Jakarta alone brings in 21.5% of revenue. | Revenue per store ranges only from Rp184k (Ruko) to Rp194k (Mall). | Choose new sites by city demand before format. |
| 6 | **Drinks are the core product.** | Drinks (Minuman) are 57.4% of line revenue, food 28.0%, merchandise 14.6%. | Use food and merchandise as add-ons to drink orders. |
| 7 | **Two daily peaks.** | 13:00 (278 orders) and 18:00 (273 orders) are the busiest hours. | Schedule extra baristas around lunch and early evening. |

## Data quality findings

Four checks passed: every `total_amount = subtotal − discount`, every subtotal matches its order lines, no order is missing lines, and line prices match list prices.

Two issues were flagged:

- **1,487 of 4,644 order lines (32%) are dated before the product's `launch_date`**, across 506 products. Either launch dates are wrong or orders were back-dated. Product-level analysis by launch cohort is unreliable until this is fixed.
- **2,261 of 2,383 customers labelled "New" (94.9%) have never ordered.** All Regular and VIP customers have ordered. The "New" label may be a sign-up status rather than a buying segment, or it may show a large activation gap.

## Skills shown

SQL (JOIN, CTE, CASE, aggregate and `FILTER` clauses, window functions) · data quality validation · KPI design · data visualization and dashboard design in Looker Studio · turning analysis into business recommendations.

## How to reproduce

1. Load `temankopi.sql` into a PostgreSQL database named `TemanKopi`.
2. Run `sql/03_data_quality_checks.sql` and `sql/02_kpis_and_insights.sql`.
3. Export the two queries in `sql/01_export_dashboard_data.sql` to `data/tk_orders.csv` and `data/tk_order_items.csv` (already included).
4. Follow `LOOKER_STUDIO_BUILD_GUIDE.md` to build the dashboard in Looker Studio.

## Final Result
The final result can be accessed throught this link : https://datastudio.google.com/reporting/24b75841-e35a-41f4-b64b-9366920fa9c2<img width="914" height="736" alt="image:dashboards" src="https://github.com/user-attachments/assets/53faf6d2-f582-402b-b361-439833335539" />
