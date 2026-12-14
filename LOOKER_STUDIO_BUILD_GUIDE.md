# Looker Studio Build Guide — TemanKopi Sales & Payments Dashboard

Time needed: about 3 hours. Tool: **Looker Studio** (formerly Google Data Studio), free in the browser: https://lookerstudio.google.com

Target numbers to check your work against are in [README.md](README.md). If a scorecard doesn't match, a filter or a formula is off.

---

## 1. Load the data (15 min)

1. In Google Drive, create a Google Sheet named `TemanKopi Dashboard Data`.
2. **File → Import → Upload** `data/tk_orders.csv` → **Insert new sheet(s)**. Rename the tab `orders`.
3. Do the same for `data/tk_order_items.csv` and name the tab `order_items`.
4. In Looker Studio: **Create → Report → Google Sheets** → pick the `orders` tab (keep "Use first row as headers" on) → **Add**. Then **Resource → Manage added data sources → Add a data source** and add the `order_items` tab the same way.
5. Rename the sources `TK Orders` and `TK Order Items`.

## 2. Fix field types (10 min)

Open each data source (**Resource → Manage added data sources → Edit**):

| Field | Type | Default aggregation |
| --- | --- | --- |
| `order_id`, `customer_id`, `store_id`, `order_item_id`, `product_id` | Text | None |
| `order_year`, `order_month`, `order_hour` | Text | None |
| `order_datetime` | Date & Time | — |
| `order_date`, `launch_date` | Date (YYYYMMDD) | — |
| `store_province` | Geo → Country subdivision (1st level) | — |
| `store_city` | Geo → City | — |
| `subtotal`, `discount`, `total_amount`, `unit_price`, `line_revenue` | Currency → IDR | Sum |

Leaving IDs and years as numbers makes Looker Studio add them up, so this step matters.

## 3. Calculated fields (20 min)

In the data source editor click **Add a field**. Use exactly these names.

**TK Orders**

| Name | Formula |
| --- | --- |
| Revenue | `SUM(CASE WHEN status = "completed" THEN total_amount ELSE 0 END)` |
| Completed Orders | `COUNT_DISTINCT(CASE WHEN status = "completed" THEN order_id ELSE NULL END)` |
| AOV | `SUM(CASE WHEN status = "completed" THEN total_amount ELSE 0 END) / COUNT_DISTINCT(CASE WHEN status = "completed" THEN order_id ELSE NULL END)` |
| Cancel Rate | `COUNT_DISTINCT(CASE WHEN status = "cancelled" THEN order_id ELSE NULL END) / COUNT_DISTINCT(order_id)` |
| Buying Customers | `COUNT_DISTINCT(CASE WHEN status = "completed" THEN customer_id ELSE NULL END)` |
| Avg Monthly Revenue | `SUM(CASE WHEN status = "completed" THEN total_amount ELSE 0 END) / COUNT_DISTINCT(CASE WHEN status = "completed" THEN order_month ELSE NULL END)` |
| Avg Basket Before Discount | `AVG(subtotal)` |
| Weekday Sorted | `CASE order_weekday WHEN "Monday" THEN "1 Mon" WHEN "Tuesday" THEN "2 Tue" WHEN "Wednesday" THEN "3 Wed" WHEN "Thursday" THEN "4 Thu" WHEN "Friday" THEN "5 Fri" WHEN "Saturday" THEN "6 Sat" ELSE "7 Sun" END` |

`Avg Monthly Revenue` only makes sense split by `order_year` (it counts months within a year).

**TK Order Items**

| Name | Formula |
| --- | --- |
| Line Revenue (completed) | `SUM(CASE WHEN status = "completed" THEN line_revenue ELSE 0 END)` |
| Before-Launch Share | `SUM(CASE WHEN sold_before_launch = "Yes" THEN 1 ELSE 0 END) / COUNT(order_item_id)` |

Formatting: Revenue, AOV, Avg Monthly Revenue → Currency (IDR), compact numbers on for Revenue. Cancel Rate and Before-Launch Share → Percent, 1 decimal.

## 4. Charts (1.5 hours)

| # | Chart | Data source & setup | What to check |
| --- | --- | --- | --- |
| 1–5 | Scorecards | TK Orders. One scorecard each for Revenue, Completed Orders, AOV, Buying Customers, Cancel Rate | Rp189.1M · 2,659 · Rp71,110 · 1,617 · 7.6% |
| 6 | Monthly revenue trend | Time series. Dimension `order_date` → granularity **Year Month**. Metric `Revenue`. Style → add a reference line (Average) | Peak Feb 2026 Rp6.93M, low Aug 2024 Rp3.99M |
| 7 | Avg monthly revenue by year | Column chart. Dimension `order_year`, metric `Avg Monthly Revenue`, sort by `order_year` ascending, data labels on | 5.83M / 5.63M / 5.73M |
| 8 | Payment mix | Bar chart. Dimension `payment_method`, metric `Completed Orders` → **Comparison calculation: Percent of total**. Sort descending | QRIS 34.6% |
| 9 | Cancel rate by payment | Bar chart. Dimension `payment_method`, metric `Cancel Rate`, sort descending. Style → colour Credit Card bar with the accent colour | Credit Card 9.0% |
| 10 | Revenue by city (Top 10) | Bar chart. Dimension `store_city`, metric `Revenue`, sort descending, **Bars: 10** | Jakarta Rp40.7M |
| 11 | Revenue by store type | Bar chart. Dimension `store_type`, metric `Revenue` | Ruko Rp73.6M |
| 12 | Revenue by category | Donut chart. TK Order Items. Dimension `category`, metric `Line Revenue (completed)` | Minuman 57.4% |
| 13 | Peak hours heatmap | **Pivot table with heatmap**. Row `Weekday Sorted`, column `order_hour`, metric `Record Count`. Sort rows and columns ascending | 13:00 and 18:00 darkest |
| 14 | Discount impact | Table. Dimension `has_discount`, metrics `Avg Basket Before Discount` and `Cancel Rate` | 81,131 vs 69,864 · 8.3% vs 7.4% |
| 15 | Data quality | Scorecard or bar chart. TK Order Items. Metric `Before-Launch Share` (bar: dimension `category`). Title "Order lines dated before product launch" | 32% overall |

## 5. Layout and interactivity (30 min)

**Theme and layout → Layout → Canvas size: Custom 1366 × 1100.**

```
┌──────────────────────────────────────────────────────────────────┐
│ TemanKopi Sales & Payments Performance · Jan 2024 – Sep 2026     │
│ [Year] [Store Type] [Province] [Order Type]   (drop-down lists)  │
├────────┬────────┬────────┬─────────┬─────────────────────────────┤
│Revenue │ Orders │  AOV   │Customers│ Cancel Rate                 │
├────────┴────────┴────────┴─────────┴─────────────────────────────┤
│ Monthly Revenue Trend (2/3 width)       │ Avg Monthly Rev by Year │
├─────────────────────────────────────────┼─────────────────────────┤
│ Payment Mix      │ Cancel Rate by Payment│ Revenue by City (Top 10)│
├──────────────────┼───────────────────────┼─────────────────────────┤
│ Category │ Store Type │ Peak Hours Heatmap  │ Discount │ Data Qual. │
└──────────────────────────────────────────────────────────────────┘
```

1. **Add a control → Drop-down list** for `order_year`, `store_type`, `store_province` and `order_type` (TK Orders). The two order-item charts (category, data quality) always show the full period; say so in a small note under them.
2. Select the Payment Mix and Revenue by City charts → **Setup → Chart interactions → Cross-filtering** on, so clicking a bar filters the rest.
3. Style: one accent colour (coffee brown `#6F4E37`) for highlights, grey `#BFBFBF` for everything else; white background; no gridlines; titles in sentence case that state the insight, e.g. "Digital payments are 60% of orders".
4. Add a text box at the bottom: "Data: synthetic practice dataset (3,000 orders). Revenue = completed orders only."

## 6. Publish (10 min)

1. Click **View** and check every scorecard against the targets above.
2. **Share → Manage access → General access: Anyone with the link can view.** The data sources use *owner's credentials* by default, so viewers see the charts without access to your Google Sheet.
3. Take a screenshot of the dashboard in View mode, save it as `images/dashboard.png`.
4. Copy the report link (`https://lookerstudio.google.com/reporting/...`) into the README and your CV.

## Interview talking points

- **Why monthly averages?** 2026 only has 9 months, so raw yearly totals make 2026 look 24% down when monthly revenue actually rose 1.9%.
- **Why check data quality first?** 32% of order lines predate their product's launch date. Product-launch analysis built on that would be wrong.
- **Audit angle:** reconciling totals (subtotal vs order lines, total = subtotal − discount) is the same check an auditor runs before relying on a client's data.
