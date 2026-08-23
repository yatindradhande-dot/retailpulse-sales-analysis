-- =====================================================================
-- RetailPulse E-commerce Sales Performance Analysis
-- SQL Schema
-- Dialect: written for PostgreSQL / MySQL compatible syntax.
-- Load order: customers -> products -> orders -> order_items
-- =====================================================================

DROP TABLE IF EXISTS order_items;
DROP TABLE IF EXISTS orders;
DROP TABLE IF EXISTS products;
DROP TABLE IF EXISTS customers;

CREATE TABLE customers (
    CustomerID      VARCHAR(15)   PRIMARY KEY,
    CustomerName    VARCHAR(100),
    Region          VARCHAR(20),
    Segment         VARCHAR(20),
    SignupDate      DATE,
    Email           VARCHAR(100)
);

CREATE TABLE products (
    ProductID       VARCHAR(15)   PRIMARY KEY,
    ProductName     VARCHAR(100),
    Category        VARCHAR(50),
    SubCategory     VARCHAR(50),
    UnitCost        DECIMAL(10,2),
    UnitPrice       DECIMAL(10,2)
);

CREATE TABLE orders (
    OrderID         VARCHAR(15)   PRIMARY KEY,
    CustomerID      VARCHAR(15)   REFERENCES customers(CustomerID),
    OrderDate       DATE,
    ShipDate        DATE,
    ShipMode        VARCHAR(20)
);

CREATE TABLE order_items (
    OrderItemID     VARCHAR(15)   PRIMARY KEY,
    OrderID         VARCHAR(15)   REFERENCES orders(OrderID),
    ProductID       VARCHAR(15)   REFERENCES products(ProductID),
    Quantity        INT,
    UnitPrice       DECIMAL(10,2),
    Discount        DECIMAL(4,2),
    Sales           DECIMAL(10,2),   -- net sales after discount
    ShippingCost    DECIMAL(10,2),
    Profit          DECIMAL(10,2)
);

-- Example bulk-load commands (adjust for your database):
-- PostgreSQL:
--   \copy customers   FROM 'data/customers.csv'   DELIMITER ',' CSV HEADER;
--   \copy products    FROM 'data/products.csv'    DELIMITER ',' CSV HEADER;
--   \copy orders      FROM 'data/orders.csv'      DELIMITER ',' CSV HEADER;
--   \copy order_items FROM 'data/order_items.csv' DELIMITER ',' CSV HEADER;
--
-- MySQL (with local_infile enabled):
--   LOAD DATA LOCAL INFILE 'data/customers.csv' INTO TABLE customers
--   FIELDS TERMINATED BY ',' ENCLOSED BY '"' LINES TERMINATED BY '\n' IGNORE 1 ROWS;
--   (repeat for products, orders, order_items)
