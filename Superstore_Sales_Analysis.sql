-- ============================================================================
-- PROJECT  : Superstore Sales Performance & Profitability Analysis
-- TOOL     : MySQL 8.0 (MySQL Workbench)
-- DATABASE : superstore_project
-- TABLE    : orders (10,194 rows, one row per order line)
--
-- BUSINESS OBJECTIVE
-- Evaluate overall business performance, understand sales and profitability
-- patterns, and identify opportunities to improve profitability.
--
-- NOTES
-- * Sections 0 and 3 are one-time setup: run them once on a new database.
--   If the table is already loaded, run only the SELECT queries.
-- * Profit margin = SUM(Profit) / SUM(Sales) * 100.
-- * AVG(Discount) is a simple average across order lines (not sales-weighted).
-- ============================================================================


-- ============================================================================
-- 0. SETUP AND DATA LOAD
-- ============================================================================

CREATE DATABASE IF NOT EXISTS superstore_project;
USE superstore_project;

-- Dates are loaded as text and converted in Section 3
CREATE TABLE orders (
    `Row ID`         INT,
    `Order ID`       VARCHAR(30),
    `Order Date`     VARCHAR(20),
    `Ship Date`      VARCHAR(20),
    `Ship Mode`      VARCHAR(30),
    `Customer ID`    VARCHAR(20),
    `Customer Name`  VARCHAR(100),
    `Segment`        VARCHAR(30),
    `Country/Region` VARCHAR(50),
    `City`           VARCHAR(100),
    `State/Province` VARCHAR(100),
    `Postal Code`    VARCHAR(20),
    `Region`         VARCHAR(30),
    `Product ID`     VARCHAR(30),
    `Category`       VARCHAR(50),
    `Sub-Category`   VARCHAR(50),
    `Product Name`   VARCHAR(255),
    `Sales`          DECIMAL(12,2),
    `Quantity`       INT,
    `Discount`       DECIMAL(5,2),
    `Profit`         DECIMAL(12,2)
);

-- LOCAL INFILE must be enabled on the server (needs admin rights) and in the
-- client (Workbench connection > Advanced > Others: OPT_LOCAL_INFILE=1)
SET GLOBAL local_infile = 1;

-- Replace the path with the location of your CSV file. Run this only once:
-- a second run appends the same rows again and doubles every total.
LOAD DATA LOCAL INFILE 'path/to/orders.csv'
INTO TABLE orders
CHARACTER SET utf8mb4
FIELDS TERMINATED BY ','
OPTIONALLY ENCLOSED BY '"'
LINES TERMINATED BY '\r\n'
IGNORE 1 ROWS;


-- ============================================================================
-- 1. DATABASE AND TABLE EXPLORATION
-- ============================================================================

-- Confirm the tables in the database
SHOW TABLES;

-- Review column names and data types
DESCRIBE orders;

-- Confirm the number of rows loaded
SELECT COUNT(*) AS total_rows
FROM orders;

-- Preview sample records
SELECT *
FROM orders
LIMIT 5;


-- ============================================================================
-- 2. DATA QUALITY ASSESSMENT
-- ============================================================================

-- Missing order and ship dates
SELECT
    COUNT(*) AS total_rows,
    SUM(`Order Date` IS NULL OR TRIM(`Order Date`) = '') AS missing_order_dates,
    SUM(`Ship Date`  IS NULL OR TRIM(`Ship Date`)  = '') AS missing_ship_dates
FROM orders;

-- Order dates that do not match the MM/DD/YYYY format
SELECT COUNT(*) AS invalid_order_dates
FROM orders
WHERE STR_TO_DATE(`Order Date`, '%m/%d/%Y') IS NULL;

-- Ship dates that do not match the MM/DD/YYYY format
SELECT COUNT(*) AS invalid_ship_dates
FROM orders
WHERE STR_TO_DATE(`Ship Date`, '%m/%d/%Y') IS NULL;

-- NULL values in numeric columns.
-- Limitation: LOAD DATA can store a blank numeric field as 0 instead of NULL,
-- so zero NULLs here does not by itself prove the source file had no blanks.
SELECT
    COUNT(*) AS total_rows,
    SUM(Sales    IS NULL) AS missing_sales,
    SUM(Profit   IS NULL) AS missing_profit,
    SUM(Quantity IS NULL) AS missing_quantity,
    SUM(Discount IS NULL) AS missing_discount
FROM orders;


-- ============================================================================
-- 3. DATA CLEANING AND PREPARATION
-- ============================================================================

-- Add a proper DATE column; the original text column is left unchanged
ALTER TABLE orders
ADD COLUMN Order_Date_Clean DATE;

-- Workbench safe-update mode blocks an UPDATE without a WHERE clause
SET SQL_SAFE_UPDATES = 0;

UPDATE orders
SET Order_Date_Clean = STR_TO_DATE(`Order Date`, '%m/%d/%Y');

SET SQL_SAFE_UPDATES = 1;

-- Spot-check the conversion
SELECT
    `Order Date`,
    Order_Date_Clean
FROM orders
LIMIT 10;

-- Confirm that every row was converted
SELECT
    COUNT(*) AS total_rows,
    COUNT(Order_Date_Clean) AS converted_dates,
    COUNT(*) - COUNT(Order_Date_Clean) AS missing_dates
FROM orders;

-- Period covered by the data
SELECT
    MIN(Order_Date_Clean) AS first_order_date,
    MAX(Order_Date_Clean) AS last_order_date,
    COUNT(*) AS total_records
FROM orders;

-- Rows dated after 2026-11-05 (fixed cut-off used during the analysis).
-- These rows are kept in all totals.
SELECT COUNT(*) AS future_dated_records
FROM orders
WHERE Order_Date_Clean > '2026-11-05';

-- Which months those rows fall in
SELECT
    MONTH(Order_Date_Clean) AS order_month,
    COUNT(*) AS future_records
FROM orders
WHERE Order_Date_Clean > '2026-11-05'
GROUP BY order_month
ORDER BY order_month;


-- ============================================================================
-- 4. OVERALL SALES AND PROFITABILITY
-- ============================================================================

-- Headline KPIs: orders, sales, profit and profit margin
SELECT
    COUNT(DISTINCT `Order ID`) AS total_orders,
    SUM(Sales) AS total_sales,
    SUM(Profit) AS total_profit,
    ROUND(SUM(Profit) / SUM(Sales) * 100, 2) AS profit_margin_pct
FROM orders;


-- ============================================================================
-- 5. CATEGORY AND SUB-CATEGORY ANALYSIS
-- ============================================================================

-- Sales, profit and margin by category
SELECT
    Category,
    SUM(Sales) AS total_sales,
    SUM(Profit) AS total_profit,
    ROUND(SUM(Profit) / SUM(Sales) * 100, 2) AS profit_margin_pct
FROM orders
GROUP BY Category
ORDER BY profit_margin_pct;

-- Sales, profit and margin by sub-category
SELECT
    Category,
    `Sub-Category`,
    SUM(Sales) AS total_sales,
    SUM(Profit) AS total_profit,
    ROUND(SUM(Profit) / SUM(Sales) * 100, 2) AS profit_margin_pct
FROM orders
GROUP BY Category, `Sub-Category`
ORDER BY total_profit;


-- ============================================================================
-- 6. REGIONAL AND STATE ANALYSIS
-- ============================================================================

-- Sales, profit and margin by state/province, largest sales first
SELECT
    `State/Province`,
    SUM(Sales) AS total_sales,
    SUM(Profit) AS total_profit,
    ROUND(SUM(Profit) / SUM(Sales) * 100, 2) AS profit_margin_pct
FROM orders
GROUP BY `State/Province`
ORDER BY total_sales DESC;

-- Texas drill-down, step 1: performance by category
SELECT
    Category,
    SUM(Sales) AS total_sales,
    SUM(Profit) AS total_profit,
    ROUND(SUM(Profit) / SUM(Sales) * 100, 2) AS profit_margin_pct
FROM orders
WHERE `State/Province` = 'Texas'
GROUP BY Category
ORDER BY total_profit;

-- Texas drill-down, step 2: Office Supplies by sub-category
SELECT
    `Sub-Category`,
    SUM(Sales) AS total_sales,
    SUM(Profit) AS total_profit,
    ROUND(SUM(Profit) / SUM(Sales) * 100, 2) AS profit_margin_pct
FROM orders
WHERE `State/Province` = 'Texas'
  AND Category = 'Office Supplies'
GROUP BY `Sub-Category`
ORDER BY total_profit;

-- Texas drill-down, step 3: Binders by product
SELECT
    `Product Name`,
    SUM(Sales) AS total_sales,
    SUM(Profit) AS total_profit,
    ROUND(SUM(Profit) / SUM(Sales) * 100, 2) AS profit_margin_pct,
    ROUND(AVG(Discount), 4) AS avg_discount
FROM orders
WHERE `State/Province` = 'Texas'
  AND Category = 'Office Supplies'
  AND `Sub-Category` = 'Binders'
GROUP BY `Product Name`
ORDER BY profit_margin_pct;

-- Texas drill-down, step 4: Binders by discount level
SELECT
    Discount,
    SUM(Quantity) AS total_quantity,
    SUM(Sales) AS total_sales,
    SUM(Profit) AS total_profit
FROM orders
WHERE `State/Province` = 'Texas'
  AND Category = 'Office Supplies'
  AND `Sub-Category` = 'Binders'
GROUP BY Discount
ORDER BY total_profit;


-- ============================================================================
-- 7. TIME-BASED ANALYSIS
-- ============================================================================

-- Yearly sales, profit and margin
SELECT
    YEAR(Order_Date_Clean) AS order_year,
    SUM(Sales) AS total_sales,
    SUM(Profit) AS total_profit,
    ROUND(SUM(Profit) / SUM(Sales) * 100, 2) AS profit_margin_pct
FROM orders
GROUP BY order_year
ORDER BY order_year;

-- Monthly sales, profit and margin
SELECT
    YEAR(Order_Date_Clean) AS order_year,
    MONTH(Order_Date_Clean) AS order_month,
    SUM(Sales) AS total_sales,
    SUM(Profit) AS total_profit,
    ROUND(SUM(Profit) / SUM(Sales) * 100, 2) AS profit_margin_pct
FROM orders
GROUP BY order_year, order_month
ORDER BY order_year, order_month;


-- ============================================================================
-- 8. DISCOUNT AND LOSS ANALYSIS
-- ============================================================================

-- Average discount by Furniture sub-category
SELECT
    `Sub-Category`,
    ROUND(AVG(Discount), 4) AS avg_discount
FROM orders
WHERE Category = 'Furniture'
GROUP BY `Sub-Category`
ORDER BY avg_discount DESC;

-- Furniture profitability at each discount level
SELECT
    Discount,
    SUM(Sales) AS total_sales,
    SUM(Profit) AS total_profit,
    ROUND(SUM(Profit) / SUM(Sales) * 100, 2) AS profit_margin_pct
FROM orders
WHERE Category = 'Furniture'
GROUP BY Discount
ORDER BY Discount;

-- Furniture profitability by sub-category and discount level
SELECT
    `Sub-Category`,
    Discount,
    SUM(Sales) AS total_sales,
    SUM(Profit) AS total_profit,
    ROUND(SUM(Profit) / SUM(Sales) * 100, 2) AS profit_margin_pct
FROM orders
WHERE Category = 'Furniture'
GROUP BY `Sub-Category`, Discount
ORDER BY `Sub-Category`, Discount;

-- Product performance within Tables and Bookcases, lowest profit first
SELECT
    `Sub-Category`,
    `Product Name`,
    ROUND(AVG(Discount), 4) AS avg_discount,
    SUM(Quantity) AS total_quantity,
    SUM(Sales) AS total_sales,
    SUM(Profit) AS total_profit
FROM orders
WHERE Category = 'Furniture'
  AND `Sub-Category` IN ('Tables', 'Bookcases')
GROUP BY `Sub-Category`, `Product Name`
ORDER BY `Sub-Category`, total_profit;

-- Discount-level drill-down for the five products examined in detail
SELECT
    `Sub-Category`,
    `Product Name`,
    Discount,
    SUM(Quantity) AS total_quantity,
    SUM(Sales) AS total_sales,
    SUM(Profit) AS total_profit
FROM orders
WHERE Category = 'Furniture'
  AND (
        (`Sub-Category` = 'Tables' AND `Product Name` IN (
            'Chromcraft Bull-Nose Wood Oval Conference Tables & Bases',
            'Bush Advantage Collection Racetrack Conference Table'))
     OR (`Sub-Category` = 'Bookcases' AND `Product Name` IN (
            'O''Sullivan 4-Shelf Bookcase in Odessa Pine',
            'O''Sullivan Plantations 2-Door Library in Landvery Oak',
            'O''Sullivan Living Dimensions 5-Shelf Bookcases'))
      )
GROUP BY `Sub-Category`, `Product Name`, Discount
ORDER BY `Sub-Category`, `Product Name`, Discount;

-- Average discount in November and December
SELECT
    MONTH(Order_Date_Clean) AS order_month,
    ROUND(AVG(Discount), 4) AS avg_discount
FROM orders
WHERE MONTH(Order_Date_Clean) IN (11, 12)
GROUP BY order_month
ORDER BY order_month;


-- ============================================================================
-- 9. ADVANCED SQL: SEASONALITY USING CTEs
-- ============================================================================

-- Average sales for each calendar month across years
-- (total each year-month first, then average those totals)
WITH monthly_sales AS (
    SELECT
        YEAR(Order_Date_Clean) AS order_year,
        MONTH(Order_Date_Clean) AS order_month,
        SUM(Sales) AS total_sales
    FROM orders
    GROUP BY order_year, order_month
)
SELECT
    order_month,
    ROUND(AVG(total_sales), 2) AS avg_monthly_sales
FROM monthly_sales
GROUP BY order_month
ORDER BY order_month;

-- Average profit for each calendar month across years
WITH monthly_profit AS (
    SELECT
        YEAR(Order_Date_Clean) AS order_year,
        MONTH(Order_Date_Clean) AS order_month,
        SUM(Profit) AS total_profit
    FROM orders
    GROUP BY order_year, order_month
)
SELECT
    order_month,
    ROUND(AVG(total_profit), 2) AS avg_monthly_profit
FROM monthly_profit
GROUP BY order_month
ORDER BY order_month;


-- ============================================================================
-- 10. KEY BUSINESS FINDINGS
-- Approximate values, from the queries in Sections 4 to 6.
--
-- 1. Overall: sales 2,326,534.52, profit 292,297.57, margin 12.56%.
-- 2. Furniture margin (2.61%) is far below Office Supplies (17.22%) and
--    Technology (17.45%).
-- 3. Texas is loss-making: sales 170,187.98, profit -25,729.29,
--    margin -15.12%.
-- 4. Texas Binders lost 14,705.12, equal to about 57% of the state's net loss.
-- ============================================================================
