--Checkpoint 1 — Run the SQL query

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

--Checkpoint 2 - return to the zero-price transaction investigation

SELECT
    CASE
        WHEN CAST(Quantity AS REAL) < 0
            THEN 'Negative quantity'
        WHEN CAST(Quantity AS REAL) > 0
            THEN 'Positive quantity'
        ELSE 'Zero quantity'
    END AS quantity_category,
    COUNT(*) AS records,
    SUM(CAST(Quantity AS REAL)) AS total_quantity
FROM retail_2009_2010
WHERE CAST(Price AS REAL) = 0
GROUP BY quantity_category
ORDER BY records DESC;

--Day 8 — Checkpoint 2
SELECT
    StockCode,
    Description,
    COUNT(*) AS records,
    SUM(CAST(Quantity AS REAL)) AS total_quantity
FROM retail_2009_2010
WHERE CAST(Price AS REAL) = 0
  AND CAST(Quantity AS REAL) > 0
GROUP BY StockCode, Description
ORDER BY records DESC
LIMIT 15;

--Day 8 — Practical exercise 3: Investigate unusual products

SELECT
    Invoice,
    StockCode,
    Description,
    Quantity,
    Price,
    "Customer ID",
    InvoiceDate,
    Country
FROM retail_2009_2010
WHERE CAST(Price AS REAL) = 0
  AND CAST(Quantity AS REAL) > 0
  AND StockCode IN ('84016', '22950', '46000M')
ORDER BY StockCode, InvoiceDate;

--Day 8 — Practical exercise 4: Compare zero-price and priced transactions

SELECT
    StockCode,
    Description,
    CASE
        WHEN CAST(Price AS REAL) = 0 THEN 'Zero price'
        WHEN CAST(Price AS REAL) > 0 THEN 'Positive price'
        WHEN CAST(Price AS REAL) < 0 THEN 'Negative price'
    END AS price_category,
    COUNT(*) AS records,
    SUM(CAST(Quantity AS REAL)) AS total_quantity,
    MIN(CAST(Price AS REAL)) AS minimum_price,
    MAX(CAST(Price AS REAL)) AS maximum_price
FROM retail_2009_2010
WHERE StockCode IN ('84016', '22950', '46000M')
GROUP BY
    StockCode,
    Description,
    price_category
ORDER BY StockCode, price_category;

--Day 8 — Practical exercise 5: Investigate the £1,157.15 price
SELECT
    Invoice,
    StockCode,
    Description,
    Quantity,
    Price,
    CAST(Quantity AS REAL) * CAST(Price AS REAL) AS line_value,
    "Customer ID",
    InvoiceDate,
    Country
FROM retail_2009_2010
WHERE StockCode = '84016'
  AND CAST(Price AS REAL) = 1157.15;
  
--Day 8 — Final practical checkpoint
SELECT
    Invoice,
    COUNT(*) AS invoice_lines,
    SUM(CAST(Quantity AS REAL)) AS total_quantity,
    SUM(CAST(Quantity AS REAL) * CAST(Price AS REAL)) AS invoice_value,
    COUNT(DISTINCT StockCode) AS distinct_products,
    COUNT("Customer ID") AS records_with_customer_id
FROM retail_2009_2010
WHERE Invoice = '507637'
GROUP BY Invoice;

SELECT
    COUNT(*) AS invoice_lines,
    COUNT(NULLIF(TRIM(CAST("Customer ID" AS TEXT)), ''))
        AS valid_customer_ids
FROM retail_2009_2010
WHERE Invoice = '507637';
