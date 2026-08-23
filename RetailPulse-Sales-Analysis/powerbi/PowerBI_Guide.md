# RetailPulse — Power BI Guide

## 1. Data Model (Star Schema)

Import all four CSVs into Power BI (`Get Data > Text/CSV`). Build this star schema:

```
                    customers (dim)
                         |
                         | CustomerID
                         |
   products (dim) --- order_items (fact) --- orders (dim)
     ProductID              |                   OrderID
                             |
                       (fact table grain:
                        one row per order line item)
```

Relationships (Model view):
- `orders[CustomerID]` → `customers[CustomerID]` (many-to-one)
- `order_items[OrderID]` → `orders[OrderID]` (many-to-one)
- `order_items[ProductID]` → `products[ProductID]` (many-to-one)

Also add a **Date table** (best practice for time intelligence):
```dax
DateTable = CALENDAR(MIN(orders[OrderDate]), MAX(orders[OrderDate]))
```
Mark it as a Date Table (`Table Tools > Mark as Date Table`), then relate
`DateTable[Date]` → `orders[OrderDate]` (one-to-many).

## 2. Key DAX Measures

Create a new table/measure group called `_Measures` and add:

```dax
Total Revenue = SUM(order_items[Sales])

Total Profit = SUM(order_items[Profit])

Profit Margin % = DIVIDE([Total Profit], [Total Revenue], 0)

Total Orders = DISTINCTCOUNT(order_items[OrderID])

Average Order Value = DIVIDE([Total Revenue], [Total Orders], 0)

Total Customers = DISTINCTCOUNT(customers[CustomerID])

Total Units Sold = SUM(order_items[Quantity])

Avg Discount = AVERAGE(order_items[Discount])

Revenue LM (Last Month) =
CALCULATE([Total Revenue], DATEADD(DateTable[Date], -1, MONTH))

Revenue MoM % =
DIVIDE([Total Revenue] - [Revenue LM], [Revenue LM], 0)

-- Simple version: build a "Customer Revenue" measure first, then use it in a
-- table/matrix visual with a filter (CustRev >= 2000) rather than one dense
-- formula. That's easier to build and debug than a nested SUMMARIZE/FILTER.
Customer Revenue = SUM(order_items[Sales])

-- Then in a Card visual or KPI, add a filter card showing count of customers
-- where [Customer Revenue] >= 2000 using a what-if parameter or a simple
-- table visual with Customer Revenue as a filtered field — no DAX needed
-- beyond the measure above. Only reach for CALCULATE + FILTER + SUMMARIZE
-- once you're comfortable with basic measures.

Loss-Making Line Items =
CALCULATE(COUNTROWS(order_items), order_items[Profit] < 0)
```

## 3. Suggested Dashboard Pages

### Page 1 — Executive Overview
- KPI cards: Total Revenue, Total Profit, Profit Margin %, Total Orders, AOV
- Line chart: Revenue & Profit by Month
- Bar chart: Revenue by Category
- Map or bar chart: Revenue by Region
- Slicers: Date range, Region, Segment (top of page, applies to whole page)

### Page 2 — Product Performance
- Table: Top 10 products by revenue (with Profit, Margin %)
- Table: Bottom 10 products by profit
- Matrix: Category x Sub-Category revenue/profit (drill-down enabled)
- Scatter chart: Avg Discount (x) vs. Profit Margin % (y) by Category — shows discount impact visually

### Page 3 — Customer Insights
- KPI cards: Total Customers, High Value Customer Count, AOV by Segment
- Bar chart: Top 20 customers by lifetime revenue
- Donut chart: Revenue by Segment
- Table: Customer spend tier breakdown (High/Mid/Low value)

### Page 4 — Discounts & Profitability
- Column chart: Profit Margin % by Discount Band
- Table: Loss-making line items (drill-through from any page)
- Card: Loss-Making Line Items count

## 4. Step-by-Step Build

1. `Get Data > Text/CSV` → import all 4 CSVs + build the DateTable measure table.
2. `Model` view → drag to create the relationships listed in Section 1.
3. Create a new table for measures: `Modeling > New Table > _Measures = ROW("x",0)`,
   delete the placeholder column, then add each DAX measure above via `New Measure`.
4. Build Page 1 first — get KPI cards and the two main charts working before adding
   more pages.
5. Add slicers last, then use `Format > Edit Interactions` to control which
   visuals each slicer affects.
6. Apply a consistent theme (`View > Themes`) — pick one and use it across all pages.
7. Add a title text box and a small "Data as of [date]" note on each page.
8. Publish to Power BI Service (optional) if you want a shareable link for
   your resume/LinkedIn instead of just a `.pbix` file.

## 5. Deliverable
Save as `RetailPulse_Dashboard.pbix`. Export 2-3 page screenshots as PNGs to
include in your README and LinkedIn post — recruiters rarely open the raw file
but will look at the images.
