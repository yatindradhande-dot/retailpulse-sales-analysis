-- =====================================================================
-- RetailPulse E-commerce Sales Performance Analysis
-- Analysis Queries (18 total)
-- Grouped by business question. Comments explain what each answers.
-- =====================================================================

-- ---------------------------------------------------------------------
-- SECTION A: REVENUE, PROFIT & MARGIN BY CATEGORY / SUB-CATEGORY / REGION / MONTH
-- ---------------------------------------------------------------------

-- Q1. Revenue, profit, and margin % by Category
SELECT
    p.Category,
    ROUND(SUM(oi.Sales), 2)                                   AS total_revenue,
    ROUND(SUM(oi.Profit), 2)                                  AS total_profit,
    ROUND(100.0 * SUM(oi.Profit) / NULLIF(SUM(oi.Sales), 0),2) AS profit_margin_pct
FROM order_items oi
JOIN products p ON oi.ProductID = p.ProductID
GROUP BY p.Category
ORDER BY total_revenue DESC;

-- Q2. Revenue, profit, and margin % by Sub-Category (drill-down under Q1)
SELECT
    p.Category,
    p.SubCategory,
    ROUND(SUM(oi.Sales), 2)                                    AS total_revenue,
    ROUND(SUM(oi.Profit), 2)                                   AS total_profit,
    ROUND(100.0 * SUM(oi.Profit) / NULLIF(SUM(oi.Sales), 0), 2) AS profit_margin_pct
FROM order_items oi
JOIN products p ON oi.ProductID = p.ProductID
GROUP BY p.Category, p.SubCategory
ORDER BY p.Category, total_revenue DESC;

-- Q3. Revenue and profit by Region
SELECT
    c.Region,
    ROUND(SUM(oi.Sales), 2)  AS total_revenue,
    ROUND(SUM(oi.Profit), 2) AS total_profit,
    COUNT(DISTINCT o.OrderID) AS order_count
FROM order_items oi
JOIN orders o    ON oi.OrderID = o.OrderID
JOIN customers c ON o.CustomerID = c.CustomerID
GROUP BY c.Region
ORDER BY total_revenue DESC;

-- Q4. Monthly revenue and profit trend
SELECT
    DATE_TRUNC('month', o.OrderDate)::date AS order_month,
    ROUND(SUM(oi.Sales), 2)  AS total_revenue,
    ROUND(SUM(oi.Profit), 2) AS total_profit
FROM order_items oi
JOIN orders o ON oi.OrderID = o.OrderID
GROUP BY order_month
ORDER BY order_month;

-- Q5. Region x Category revenue matrix (cross-tab style)
SELECT
    c.Region,
    p.Category,
    ROUND(SUM(oi.Sales), 2) AS total_revenue
FROM order_items oi
JOIN orders o    ON oi.OrderID = o.OrderID
JOIN customers c ON o.CustomerID = c.CustomerID
JOIN products p  ON oi.ProductID = p.ProductID
GROUP BY c.Region, p.Category
ORDER BY c.Region, total_revenue DESC;

-- Q6. Month-over-month revenue growth % (window function: LAG)
WITH monthly AS (
    SELECT
        DATE_TRUNC('month', o.OrderDate)::date AS order_month,
        SUM(oi.Sales) AS total_revenue
    FROM order_items oi
    JOIN orders o ON oi.OrderID = o.OrderID
    GROUP BY order_month
)
SELECT
    order_month,
    ROUND(total_revenue, 2) AS total_revenue,
    ROUND(total_revenue - LAG(total_revenue) OVER (ORDER BY order_month), 2)        AS revenue_change,
    ROUND(100.0 * (total_revenue - LAG(total_revenue) OVER (ORDER BY order_month))
          / NULLIF(LAG(total_revenue) OVER (ORDER BY order_month), 0), 2)           AS pct_change
FROM monthly
ORDER BY order_month;

-- ---------------------------------------------------------------------
-- SECTION B: IMPACT OF DISCOUNTS ON PROFIT
-- ---------------------------------------------------------------------

-- Q7. Profit and margin by discount band
SELECT
    CASE
        WHEN Discount = 0        THEN 'No Discount'
        WHEN Discount <= 0.10    THEN '1-10%'
        WHEN Discount <= 0.20    THEN '11-20%'
        WHEN Discount <= 0.30    THEN '21-30%'
        ELSE '31%+'
    END AS discount_band,
    COUNT(*)                                              AS line_items,
    ROUND(SUM(Sales), 2)                                  AS total_revenue,
    ROUND(SUM(Profit), 2)                                 AS total_profit,
    ROUND(100.0 * SUM(Profit) / NULLIF(SUM(Sales), 0), 2)  AS profit_margin_pct
FROM order_items
GROUP BY discount_band
ORDER BY MIN(Discount);

-- Q8. Correlation check: average discount vs average margin by Category
SELECT
    p.Category,
    ROUND(AVG(oi.Discount), 3)                                 AS avg_discount,
    ROUND(100.0 * SUM(oi.Profit) / NULLIF(SUM(oi.Sales), 0), 2) AS profit_margin_pct
FROM order_items oi
JOIN products p ON oi.ProductID = p.ProductID
GROUP BY p.Category
ORDER BY avg_discount DESC;

-- Q9. Orders where heavy discounting produced a net loss
SELECT
    oi.OrderItemID,
    o.OrderID,
    p.ProductName,
    oi.Discount,
    oi.Sales,
    oi.Profit
FROM order_items oi
JOIN orders o   ON oi.OrderID = o.OrderID
JOIN products p ON oi.ProductID = p.ProductID
WHERE oi.Profit < 0
ORDER BY oi.Profit ASC
LIMIT 25;

-- ---------------------------------------------------------------------
-- SECTION C: TOP AND UNDERPERFORMING PRODUCTS
-- ---------------------------------------------------------------------

-- Q10. Top 10 products by total revenue
SELECT
    p.ProductName,
    p.Category,
    ROUND(SUM(oi.Sales), 2)  AS total_revenue,
    ROUND(SUM(oi.Profit), 2) AS total_profit,
    SUM(oi.Quantity)          AS units_sold
FROM order_items oi
JOIN products p ON oi.ProductID = p.ProductID
GROUP BY p.ProductName, p.Category
ORDER BY total_revenue DESC
LIMIT 10;

-- Q11. Bottom 10 products by profit (underperformers)
SELECT
    p.ProductName,
    p.Category,
    ROUND(SUM(oi.Sales), 2)  AS total_revenue,
    ROUND(SUM(oi.Profit), 2) AS total_profit,
    SUM(oi.Quantity)          AS units_sold
FROM order_items oi
JOIN products p ON oi.ProductID = p.ProductID
GROUP BY p.ProductName, p.Category
ORDER BY total_profit ASC
LIMIT 10;

-- Q12. Product ranking within each category by revenue (window function: RANK)
WITH product_revenue AS (
    SELECT
        p.Category,
        p.ProductName,
        SUM(oi.Sales) AS total_revenue
    FROM order_items oi
    JOIN products p ON oi.ProductID = p.ProductID
    GROUP BY p.Category, p.ProductName
)
SELECT
    Category,
    ProductName,
    ROUND(total_revenue, 2) AS total_revenue,
    RANK() OVER (PARTITION BY Category ORDER BY total_revenue DESC) AS rank_in_category
FROM product_revenue
ORDER BY Category, rank_in_category;

-- Q13. Products with positive revenue but negative overall profit
SELECT
    p.ProductName,
    p.Category,
    ROUND(SUM(oi.Sales), 2)  AS total_revenue,
    ROUND(SUM(oi.Profit), 2) AS total_profit
FROM order_items oi
JOIN products p ON oi.ProductID = p.ProductID
GROUP BY p.ProductName, p.Category
HAVING SUM(oi.Sales) > 0 AND SUM(oi.Profit) < 0
ORDER BY total_profit ASC;

-- ---------------------------------------------------------------------
-- SECTION D: HIGH-VALUE CUSTOMERS
-- ---------------------------------------------------------------------

-- Q14. Top 20 customers by lifetime revenue
SELECT
    c.CustomerID,
    c.CustomerName,
    c.Region,
    c.Segment,
    ROUND(SUM(oi.Sales), 2)   AS lifetime_revenue,
    ROUND(SUM(oi.Profit), 2)  AS lifetime_profit,
    COUNT(DISTINCT o.OrderID) AS order_count
FROM order_items oi
JOIN orders o    ON oi.OrderID = o.OrderID
JOIN customers c ON o.CustomerID = c.CustomerID
GROUP BY c.CustomerID, c.CustomerName, c.Region, c.Segment
ORDER BY lifetime_revenue DESC
LIMIT 20;

-- Q15. Customer segmentation by spend tier (CTE + CASE)
WITH customer_spend AS (
    SELECT
        c.CustomerID,
        SUM(oi.Sales) AS lifetime_revenue
    FROM order_items oi
    JOIN orders o    ON oi.OrderID = o.OrderID
    JOIN customers c ON o.CustomerID = c.CustomerID
    GROUP BY c.CustomerID
)
SELECT
    CASE
        WHEN lifetime_revenue >= 5000 THEN 'High Value'
        WHEN lifetime_revenue >= 1500 THEN 'Mid Value'
        ELSE 'Low Value'
    END AS spend_tier,
    COUNT(*)                       AS customer_count,
    ROUND(SUM(lifetime_revenue), 2) AS total_revenue
FROM customer_spend
GROUP BY spend_tier
ORDER BY total_revenue DESC;

-- Q16. Average order value (AOV) by customer Segment
SELECT
    c.Segment,
    ROUND(SUM(oi.Sales) / COUNT(DISTINCT o.OrderID), 2) AS avg_order_value,
    COUNT(DISTINCT o.OrderID)                            AS order_count
FROM order_items oi
JOIN orders o    ON oi.OrderID = o.OrderID
JOIN customers c ON o.CustomerID = c.CustomerID
GROUP BY c.Segment
ORDER BY avg_order_value DESC;

-- Q17. Running total of revenue per customer over time (window function)
SELECT
    c.CustomerID,
    o.OrderDate,
    oi.Sales,
    SUM(oi.Sales) OVER (PARTITION BY c.CustomerID ORDER BY o.OrderDate) AS running_customer_revenue
FROM order_items oi
JOIN orders o    ON oi.OrderID = o.OrderID
JOIN customers c ON o.CustomerID = c.CustomerID
WHERE c.CustomerID = 'CUST-00001'   -- swap in any CustomerID
ORDER BY o.OrderDate;

-- ---------------------------------------------------------------------
-- SECTION E: OPERATIONS / SHIPPING
-- ---------------------------------------------------------------------

-- Q18. Average shipping cost and delivery days by Ship Mode
SELECT
    o.ShipMode,
    ROUND(AVG(oi.ShippingCost), 2)                      AS avg_shipping_cost,
    ROUND(AVG(o.ShipDate - o.OrderDate), 1)             AS avg_delivery_days,
    COUNT(DISTINCT o.OrderID)                            AS order_count
FROM orders o
JOIN order_items oi ON o.OrderID = oi.OrderID
GROUP BY o.ShipMode
ORDER BY avg_shipping_cost DESC;

-- Note on dialect differences:
--   DATE_TRUNC() is PostgreSQL syntax. In MySQL, replace with:
--     DATE_FORMAT(OrderDate, '%Y-%m-01')
--   Date subtraction (ShipDate - OrderDate) works directly in PostgreSQL;
--     in MySQL use DATEDIFF(ShipDate, OrderDate).
