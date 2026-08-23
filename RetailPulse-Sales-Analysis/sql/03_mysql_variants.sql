-- =====================================================================
-- RetailPulse — MySQL-Compatible Variants
-- Only the queries that use PostgreSQL-specific syntax (DATE_TRUNC,
-- direct date subtraction) are rewritten here. All other queries in
-- 02_analysis_queries.sql (JOINs, GROUP BY, CTEs, RANK, LAG partitions)
-- run unmodified on MySQL 8.0+.
-- =====================================================================

-- Q4 (MySQL). Monthly revenue and profit trend
SELECT
    DATE_FORMAT(o.OrderDate, '%Y-%m-01') AS order_month,
    ROUND(SUM(oi.Sales), 2)  AS total_revenue,
    ROUND(SUM(oi.Profit), 2) AS total_profit
FROM order_items oi
JOIN orders o ON oi.OrderID = o.OrderID
GROUP BY order_month
ORDER BY order_month;

-- Q6 (MySQL). Month-over-month revenue growth % (window function: LAG)
WITH monthly AS (
    SELECT
        DATE_FORMAT(o.OrderDate, '%Y-%m-01') AS order_month,
        SUM(oi.Sales) AS total_revenue
    FROM order_items oi
    JOIN orders o ON oi.OrderID = o.OrderID
    GROUP BY order_month
)
SELECT
    order_month,
    ROUND(total_revenue, 2) AS total_revenue,
    ROUND(total_revenue - LAG(total_revenue) OVER (ORDER BY order_month), 2) AS revenue_change,
    ROUND(100.0 * (total_revenue - LAG(total_revenue) OVER (ORDER BY order_month))
          / NULLIF(LAG(total_revenue) OVER (ORDER BY order_month), 0), 2)    AS pct_change
FROM monthly
ORDER BY order_month;

-- Q5. Region x Category revenue matrix — identical to Postgres version, no change needed.

-- Q18 (MySQL). Average shipping cost and delivery days by Ship Mode
SELECT
    o.ShipMode,
    ROUND(AVG(oi.ShippingCost), 2)             AS avg_shipping_cost,
    ROUND(AVG(DATEDIFF(o.ShipDate, o.OrderDate)), 1) AS avg_delivery_days,
    COUNT(DISTINCT o.OrderID)                   AS order_count
FROM orders o
JOIN order_items oi ON o.OrderID = oi.OrderID
GROUP BY o.ShipMode
ORDER BY avg_shipping_cost DESC;

-- Note: MySQL 8.0+ supports CTEs and window functions (RANK, LAG, SUM OVER),
-- so Q6, Q12, and Q17 from the main file work as-is once the date functions
-- above are swapped in.
