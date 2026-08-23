# RetailPulse — Excel Dashboard Guide

This guide walks you through turning the raw CSVs into a simple, professional Excel dashboard.
Use the exported summary files in `../docs/` (category_summary.csv, discount_summary.csv,
top_customers.csv) or rebuild everything from the raw `order_items.csv` joined data.

## Beginner Fallback (Skip Power Query Entirely)

If Power Query feels like too much on your first pass, you can build this
whole dashboard with just PivotTables:

1. Open `order_items.csv` in Excel. In a separate workbook, open `orders.csv`,
   `customers.csv`, and `products.csv`.
2. Use `VLOOKUP` (or `XLOOKUP` if available) in `order_items` to pull in
   `Region`, `Segment`, `Category`, and `SubCategory` as new columns, matching
   on `CustomerID`/`ProductID`/`OrderID`. This gives you one flat sheet
   without ever touching Power Query.
3. Select the full range, `Insert > Table` to make it an Excel Table, then
   build PivotTables directly from that table as described in Step 2 below.

Power Query is worth learning eventually (it's the more "real" analyst
skill), but this VLOOKUP path gets you a working dashboard today.

## Step 1: Import and Prepare the Data

1. Open a new Excel workbook. Rename the first sheet **RawData**.
2. Go to `Data > Get Data > From Text/CSV` and import `order_items.csv`, `orders.csv`,
   `products.csv`, and `customers.csv` as separate queries (Power Query).
3. In Power Query, merge them into one flat table (`Merge Queries`) joining on
   OrderID, ProductID, CustomerID — this replicates the SQL JOINs.
4. Load the merged result as a Table named `SalesData` on a sheet called **RawData**.
5. Convert OrderDate to a proper date type, and add a calculated column
   `OrderMonth = EOMONTH([OrderDate],0)-DAY(EOMONTH([OrderDate],0))+1` (first of month).

## Step 2: Build PivotTables

Create a new sheet called **PivotTables** and build these from `SalesData`:

| Pivot Name | Rows | Values | Filters |
|---|---|---|---|
| Revenue by Category | Category | Sum of Sales, Sum of Profit | — |
| Revenue by Region | Region | Sum of Sales | Segment |
| Monthly Trend | OrderMonth | Sum of Sales, Sum of Profit | Category |
| Discount Impact | DiscountBand (see below) | Sum of Sales, Sum of Profit, Average of Profit Margin | — |
| Top Customers | CustomerName | Sum of Sales, Count of OrderID | Region |
| Top/Bottom Products | ProductName | Sum of Sales, Sum of Profit | Category |

**Discount Band helper column** (add to SalesData before pivoting):
```
=IF([Discount]=0,"No Discount",IF([Discount]<=0.1,"1-10%",IF([Discount]<=0.2,"11-20%",IF([Discount]<=0.3,"21-30%","31%+"))))
```

**Profit Margin % helper column:**
```
=[Profit]/[Sales]
```
(Format as percentage in the Pivot's Value Field Settings → Show Values As → % of Grand Total, or just divide the summed columns in a separate cell.)

## Step 3: Build the Charts

From the PivotTables above, insert:
1. **Bar chart** — Revenue by Category (horizontal bar, sorted descending)
2. **Line chart** — Monthly Revenue & Profit trend (two series)
3. **Column chart** — Profit Margin % by Discount Band
4. **Bar chart** — Top 10 Customers by Revenue
5. **Map chart** or clustered column — Revenue by Region

## Step 4: Build the Dashboard Sheet

Create a new sheet called **Dashboard**. Suggested layout (A1 top-left):

```
+---------------------------------------------------------------+
|  RETAILPULSE — SALES PERFORMANCE DASHBOARD                    |
+-----------------+-----------------+-----------------+---------+
|  Total Revenue   |  Total Profit   |  Profit Margin  |  AOV    |   <- KPI cards (linked cells)
|  $XX,XXX,XXX     |  $X,XXX,XXX     |  XX.X%          |  $XXX   |
+-----------------+-----------------+-----------------+---------+
|                                    |                           |
|  Revenue by Category (bar chart)   |  Monthly Trend (line)     |
|                                    |                           |
+------------------------------------+---------------------------+
|  Profit Margin by Discount Band    |  Revenue by Region         |
|  (column chart)                    |  (bar/map chart)           |
+------------------------------------+---------------------------+
|  Top 10 Customers (table + bar chart, full width)               |
+------------------------------------------------------------------+
```

**KPI Cards**: use large-font cells referencing formulas like:
```
=SUM(SalesData[Sales])
=SUM(SalesData[Profit])
=SUM(SalesData[Profit])/SUM(SalesData[Sales])
=SUM(SalesData[Sales])/COUNTA(UNIQUE(SalesData[OrderID]))
```

## Step 5: Add Interactivity

- Insert a **Slicer** for `Category`, `Region`, and `Segment`; connect it to all
  PivotTables via `PivotTable Analyze > Filter Connections`.
- Add a **Timeline** slicer on `OrderDate` for the monthly trend chart.
- Freeze the top KPI row so it stays visible while scrolling.

## Step 6: Polish

- Use a consistent color palette (2-3 brand colors + neutral gray).
- Remove gridlines on the Dashboard sheet (`View > Gridlines` uncheck).
- Add a title and last-refreshed date/time in a corner cell:
  `="Last updated: "&TEXT(TODAY(),"mmm dd, yyyy")`

## Deliverable
Save as `RetailPulse_Dashboard.xlsx` and include a screenshot of the Dashboard
sheet in your README for GitHub (screenshots render better than raw .xlsx on GitHub).
