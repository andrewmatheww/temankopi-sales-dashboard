# Tableau Build Guide — TemanKopi Sales & Payments Dashboard

Time needed: about 3–4 hours. Tool: **Tableau Public** (free, works on Mac): https://public.tableau.com/app/discover → "Create" → download Tableau Public desktop.

Target numbers to check your work against are in [README.md](README.md). If a tile doesn't match, a filter or a calculation is off.

---

## 1. Connect the data (10 min)

1. Open Tableau Public → **Connect → Text file** → choose `data/tk_orders.csv`.
2. Drag `tk_order_items.csv` onto the canvas next to it. Tableau creates a **relationship**. Set it to `Order Id = Order Id`.
3. Check the data types in the data grid:
   - `Order Datetime` → Date & Time, `Order Date` and `Launch Date` → Date
   - `Order Id`, `Customer Id`, `Store Id`, `Order Year`, `Order Month`, `Order Hour` → change to **Dimension** (drag them above the line in the Data pane)
   - `Store Province` → Geographic role → State/Province; `Store City` → City
4. Rename the data source `TemanKopi`.

## 2. Calculated fields (20 min)

Create these with **Analysis → Create Calculated Field**. Use exactly these names.

| Name | Formula |
| --- | --- |
| Revenue | `SUM(IF [Status] = "completed" THEN [Total Amount] END)` |
| Completed Orders | `COUNTD(IF [Status] = "completed" THEN [Order Id] END)` |
| AOV | `[Revenue] / [Completed Orders]` |
| Cancel Rate | `COUNTD(IF [Status] = "cancelled" THEN [Order Id] END) / COUNTD([Order Id])` |
| Buying Customers | `COUNTD(IF [Status] = "completed" THEN [Customer Id] END)` |
| Active Months | `COUNTD(IF [Status] = "completed" THEN DATETRUNC('month', [Order Date]) END)` |
| Avg Monthly Revenue | `[Revenue] / [Active Months]` |
| Order Share | `[Completed Orders] / TOTAL([Completed Orders])` |
| Line Revenue (completed) | `SUM(IF [Status (tk_order_items)] = "completed" THEN [Line Revenue] END)` |
| Before-Launch Share | `SUM(IF [Sold Before Launch] = "Yes" THEN 1 ELSE 0 END) / COUNT([Order Item Id])` |

Formatting: Revenue, AOV and Avg Monthly Revenue → Number (Custom), prefix `Rp`, 0 decimals, display units Millions (M) for Revenue. Cancel Rate, Order Share and Before-Launch Share → Percentage, 1 decimal.

## 3. Worksheets (2 hours)

Build one worksheet per row. Name each sheet as given.

| # | Sheet | How to build | What to check |
| --- | --- | --- | --- |
| 1 | KPI – Revenue | Drag `Revenue` to Text. Make the font 28 pt bold. Repeat for the next 4 tiles. | Rp189.1M |
| 2 | KPI – Orders | `Completed Orders` to Text | 2,659 |
| 3 | KPI – AOV | `AOV` to Text | Rp71,110 |
| 4 | KPI – Customers | `Buying Customers` to Text | 1,617 |
| 5 | KPI – Cancel Rate | `Cancel Rate` to Text | 7.6% |
| 6 | Monthly Revenue Trend | `Order Date` (continuous MONTH) to Columns, `Revenue` to Rows, mark = Line. Add **Analytics → Average Line** per Pane. | Peak Feb 2026 Rp6.93M, low Aug 2024 Rp3.99M |
| 7 | Avg Monthly Revenue by Year | `Order Year` to Columns, `Avg Monthly Revenue` to Rows, mark = Bar, show labels | 5.83M / 5.63M / 5.73M |
| 8 | Payment Mix | `Payment Method` to Rows, `Order Share` to Columns, sort descending, colour by `Payment Group`, add `Cancel Rate` and `AOV` to Tooltip | QRIS 34.6% |
| 9 | Cancel Rate by Payment | `Payment Method` to Rows, `Cancel Rate` to Columns, sort descending, highlight Credit Card in a contrast colour | Credit Card 9.0% |
| 10 | Revenue by City | `Store City` to Rows, `Revenue` to Columns, sort descending, filter Top 10 by Revenue | Jakarta Rp40.7M |
| 11 | Revenue by Store Type | `Store Type` to Rows, `Revenue` to Columns, `COUNTD(Store Id)` to Tooltip | Ruko Rp73.6M |
| 12 | Revenue by Category | `Category` to Rows, `Line Revenue (completed)` to Columns, quick table calc **Percent of Total** on labels | Minuman 57.4% |
| 13 | Peak Hours Heatmap | `Order Hour` to Columns, `Order Weekday` to Rows (sort Monday→Sunday), `CNT(Order Id)` to Colour, mark = Square | 13:00 and 18:00 darkest |
| 14 | Discount Impact | `Has Discount` to Columns, `AVG(Subtotal)` and `Cancel Rate` to Rows (dual bar), show labels | 81,131 vs 69,864 |
| 15 | Data Quality | `Category` to Rows, `Before-Launch Share` to Columns, title "Order lines dated before product launch" | 32% overall |

## 4. Dashboard layout (45 min)

**Dashboard → New Dashboard**, size **Fixed 1366 × 900** (fits a laptop and Tableau Public's preview).

```
┌──────────────────────────────────────────────────────────────────┐
│ TemanKopi Sales & Payments Performance · Jan 2024 – Sep 2026     │
│ [Year filter] [Store Type] [Province] [Order Type]               │
├────────┬────────┬────────┬────────┬────────────────────────────── │
│Revenue │ Orders │  AOV   │Customers│ Cancel Rate                  │
├────────┴────────┴────────┴─────────┴──────────────────────────────┤
│ Monthly Revenue Trend (2/3 width)       │ Avg Monthly Rev by Year │
├─────────────────────────────────────────┼─────────────────────────┤
│ Payment Mix      │ Cancel Rate by Payment│ Revenue by City (Top 10)│
├──────────────────┼───────────────────────┼─────────────────────────┤
│ Category │ Store Type │ Peak Hours Heatmap  │ Discount │ Data Qual. │
└──────────────────────────────────────────────────────────────────┘
```

1. Use a **Vertical** container for the whole page, then **Horizontal** containers for each row.
2. Add the filters from sheet 6 → **Apply to Worksheets → All Using This Data Source**. Show them as single-value dropdowns, except Year (multiple values).
3. Turn **Use as Filter** on for Payment Mix and Revenue by City, so clicking a bar filters the rest.
4. Style: one accent colour (e.g. coffee brown `#6F4E37`) for highlights, grey `#BFBFBF` for everything else; white background; remove gridlines; titles in sentence case that state the insight, e.g. "Digital payments are 60% of orders".
5. Add a small text box at the bottom: "Data: synthetic practice dataset (3,000 orders). Revenue = completed orders only."

## 5. Publish (15 min)

1. **File → Save to Tableau Public As…** → name `TemanKopi Sales & Payments Dashboard`.
2. On Tableau Public, open the viz → **Edit Details**: add a one-line description and the GitHub link.
3. Take a screenshot of the dashboard, save it as `images/dashboard.png` (the README shows it).
4. Copy the Tableau Public link into the README and your CV.

## 6. Put it on GitHub (15 min)

```bash
cd ~/"DA bootcamp/TemanKopi/portfolio-sales-dashboard"
git init && git add . && git commit -m "TemanKopi sales and payments dashboard"
```

Then create a public repo named `temankopi-sales-dashboard` on github.com and push. Pin it on your GitHub profile, and add it under **Projects** on LinkedIn.

## Interview talking points

- **Why monthly averages?** 2026 only has 9 months, so raw yearly totals make 2026 look 24% down when monthly revenue actually rose 1.9%.
- **Why check data quality first?** 32% of order lines predate their product's launch date. Product-launch analysis built on that would be wrong.
- **Banking angle:** payment-method analysis (QRIS share, card cancellations) is the same thinking a digital bank uses to track transaction success rates and channel adoption.
