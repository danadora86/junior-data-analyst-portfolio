
-- ============================================================
-- Project: Online Retail II - SQL Analysis
-- Day 7: Numeric Data Validation
-- Database: SQLite
-- Purpose:
-- Inspect Quantity and Price values before relying on
-- numeric conversions. Identify unusual values and transactions.
-- ============================================================


-- 1. Demonstrate SQLite CAST behaviour

SELECT CAST('12.50' AS REAL);

SELECT CAST('abc' AS REAL);


-- 2. Preliminary screening of Quantity values

SELECT
    Quantity,
    COUNT(*) AS occurrences
FROM retail_2009_2010
WHERE TRIM(CAST(Quantity AS TEXT)) = ''
   OR TRIM(CAST(Quantity AS TEXT)) GLOB '*[^0-9.-]*'
GROUP BY Quantity
ORDER BY occurrences DESC
LIMIT 30;


-- 3. Quantity range and distinct values

SELECT
    MIN(CAST(Quantity AS REAL)) AS minimum_quantity,
    MAX(CAST(Quantity AS REAL)) AS maximum_quantity,
    COUNT(*) AS total_records,
    COUNT(DISTINCT Quantity) AS distinct_quantity_values
FROM retail_2009_2010;


-- 4. Inspect records with extreme Quantity values

SELECT
    Invoice,
    StockCode,
    Description,
    Quantity,
    InvoiceDate,
    Price,
    Country
FROM retail_2009_2010
WHERE CAST(Quantity AS REAL) IN (-9600, 19152);


-- 5. Inspect all product lines for the unusual invoices

SELECT *
FROM retail_2009_2010
WHERE Invoice IN ('519017', '497946')
ORDER BY Invoice, StockCode;


-- 6. Calculate invoice-level quantity and financial value

SELECT
    Invoice,
    Country,
    COUNT(*) AS product_lines,
    SUM(CAST(Quantity AS REAL)) AS total_quantity,
    SUM(
        CAST(Quantity AS REAL) * CAST(Price AS REAL)
    ) AS invoice_value
FROM retail_2009_2010
WHERE Invoice IN ('519017', '497946')
GROUP BY Invoice, Country
ORDER BY Invoice;


-- 7. Preliminary screening of Price values

SELECT
    Price,
    COUNT(*) AS occurrences
FROM retail_2009_2010
WHERE TRIM(CAST(Price AS TEXT)) = ''
   OR TRIM(CAST(Price AS TEXT)) GLOB '*[^0-9.-]*'
GROUP BY Price
ORDER BY occurrences DESC
LIMIT 30;


-- 8. Price range and distinct values

SELECT
    MIN(CAST(Price AS REAL)) AS minimum_price,
    MAX(CAST(Price AS REAL)) AS maximum_price,
    COUNT(*) AS total_records,
    COUNT(DISTINCT Price) AS distinct_price_values
FROM retail_2009_2010;


-- 9. Inspect records with extreme Price values

SELECT
    Invoice,
    StockCode,
    Description,
    Quantity,
    Price,
    "Customer ID",
    InvoiceDate,
    Country,
    CAST(Quantity AS REAL) * CAST(Price AS REAL) AS line_value
FROM retail_2009_2010
WHERE CAST(Price AS REAL) IN (-53594.36, 25111.09)
ORDER BY Price;


-- 10. Inspect all records with negative Price values

SELECT
    Invoice,
    StockCode,
    Description,
    Quantity,
    Price,
    "Customer ID",
    InvoiceDate,
    Country,
    CAST(Quantity AS REAL) * CAST(Price AS REAL) AS line_value
FROM retail_2009_2010
WHERE CAST(Price AS REAL) < 0
ORDER BY CAST(Price AS REAL);


-- 11. Summarise negative Price records

SELECT
    COUNT(*) AS negative_price_records,
    COUNT(DISTINCT Invoice) AS affected_invoices,
    SUM(CAST(Quantity AS REAL)) AS total_quantity,
    SUM(
        CAST(Quantity AS REAL) * CAST(Price AS REAL)
    ) AS total_financial_value
FROM retail_2009_2010
WHERE CAST(Price AS REAL) < 0;


-- 12. Summarise zero Price records

SELECT
    COUNT(*) AS zero_price_records,
    COUNT(DISTINCT Invoice) AS affected_invoices,
    SUM(CAST(Quantity AS REAL)) AS total_quantity,
    SUM(
        CAST(Quantity AS REAL) * CAST(Price AS REAL)
    ) AS total_financial_value
FROM retail_2009_2010
WHERE CAST(Price AS REAL) = 0;


-- 13. NEXT ANALYSIS: Classify zero-price records by quantity sign
-- Run this query during the next learning session.

SELECT
    CASE
        WHEN CAST(Quantity AS REAL) < 0 THEN 'Negative quantity'
        WHEN CAST(Quantity AS REAL) > 0 THEN 'Positive quantity'
        ELSE 'Zero quantity'
    END AS quantity_category,
    COUNT(*) AS records,
    SUM(CAST(Quantity AS REAL)) AS total_quantity
FROM retail_2009_2010
WHERE CAST(Price AS REAL) = 0
GROUP BY quantity_category
ORDER BY records DESC;
