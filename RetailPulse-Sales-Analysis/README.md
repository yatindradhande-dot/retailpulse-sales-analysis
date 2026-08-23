# RetailPulse — E-commerce Sales Performance Analysis

I built this project to practice a complete sales analysis workflow using SQL, Python (pandas), Excel, and Power BI on one realistic e-commerce dataset. Instead of treating each tool as a separate exercise, I wanted to answer the same business questions across the whole workflow.

## Business Context

RetailPulse is a fictional mid-size online retailer. The goal was to figure out where revenue and profit were coming from, whether discounts were actually helping, and which customers and products mattered most.

Questions I focused on:

- How do revenue, profit, and margin change by category, region, and month?
- At what point do discounts start hurting profit?
- Which products consistently perform well?
- Who are the highest-value customers?

The workflow mirrors how I'd approach a small analyst project: SQL for querying, Python for cleaning and EDA, Excel for reporting, and Power BI for the final dashboard.

## Dataset

Synthetic but realistic e-commerce data generated for this project.

| Table | Rows | Description |
|---|---:|---|
| customers.csv | 1,200 | Customer details |
| products.csv | 70 | Product catalog |
| orders.csv | 6,500 | Order-level information |
| order_items.csv | ~12,300 | Line-item sales, profit, discounts, shipping |

I intentionally included a few messy parts like duplicate rows, inconsistent region names, and missing shipping costs so the cleaning section reflected something closer to a real dataset.

> Note: Monetary values are scaled for demonstration purposes so patterns stay easy to read.

## Repository Structure

- data/ — Raw CSV files
- sql/ — Schema and business queries
- python/ — Cleaning and exploratory analysis
- excel/ — Dashboard guide
- powerbi/ — Dashboard guide
- docs/ — Exported charts and summary tables

## What I found

- Revenue is concentrated in a relatively small group of customers.
- Electronics ended up with stronger margins than I initially expected.
- Profit drops noticeably once discounts become too aggressive.
- Standard shipping carries most orders, but faster shipping doesn't automatically mean higher profit.

## Things I changed while building

These are a few problems I actually worked through while building the project.

- Fixed duplicate order items that inflated revenue totals.
- Changed shipping-cost imputation from a global median to a ShipMode median because it produced more sensible values.
- Rebuilt the monthly trend after realizing the dates still needed proper parsing.
- Double-checked category totals after merging tables to make sure sales weren't being counted twice.

## Tools Used

- SQL (PostgreSQL + MySQL variants)
- Python (pandas, matplotlib)
- Excel
- Power BI

## How to run

1. Import the schema from `sql/01_schema.sql`.
2. Load the CSV files.
3. Run `sql/02_analysis_queries.sql`.
4. Re-run `python/RetailPulse_EDA.ipynb` to reproduce the analysis.
5. Open the Power BI and Excel guides to recreate the dashboards.

## Notes

This project focuses on demonstrating a realistic junior-level analytics workflow rather than building a production system.
