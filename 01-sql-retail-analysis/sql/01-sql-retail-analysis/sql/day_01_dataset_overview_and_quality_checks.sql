
SELECT
    '2009-2010' AS dataset,
    COUNT(*) AS total_records
FROM retail_2009_2010

UNION ALL

SELECT
    '2010-2011' AS dataset,
    COUNT(*) AS total_records
FROM retail_2010_2011;

PRAGMA table_info(retail_2009_2010);

/*Exercise 2: Identify missing customer IDs*/


SELECT
    COUNT(*) AS total_records,
    COUNT(*) - COUNT("Customer ID") AS missing_customer_ids,
    COUNT("Customer ID") AS records_with_customer_id
FROM retail_2009_2010;


-- DATA QUALITY CHECK: MISSING CUSTOMER IDs
--
-- Customer IDs may be missing in the original dataset.
-- During CSV import, empty Excel cells may be represented
-- as NULL values or empty strings in SQLite.
--
-- COUNT(column) excludes NULL values but includes blank strings.
-- Therefore, we check for both NULL and blank values.
--
-- TRIM() also removes surrounding whitespace, helping identify
-- fields that appear empty but contain spaces.
--
-- We must identify missing values before customer-level analysis
-- to avoid misleading customer counts and retention metrics.

SELECT
    COUNT(*) AS total_records,
    SUM(CASE
        WHEN "Customer ID" IS NULL THEN 1
        ELSE 0
    END) AS null_customer_ids,
    SUM(CASE
        WHEN TRIM(CAST("Customer ID" AS TEXT)) = '' THEN 1
        ELSE 0
    END) AS blank_customer_ids,
    SUM(CASE
        WHEN "Customer ID" IS NULL
          OR TRIM(CAST("Customer ID" AS TEXT)) = ''
        THEN 1
        ELSE 0
    END) AS total_missing_customer_ids
FROM retail_2009_2010;


-- FINDING:
-- The 2009-2010 dataset contains 525,461 records.
-- 107,927 records (approximately 20.54%) have missing
-- customer IDs, stored as blank strings rather than NULL.
--
-- IMPACT:
-- These transactions can contribute to overall sales analysis,
-- but cannot reliably support customer-level analysis.
--
-- DECISION:
-- Retain these records for transaction and revenue analysis.
-- Exclude missing customer IDs from customer-level metrics.
-- Do not automatically delete these transactions.


SELECT
    COUNT(*) AS total_records,
    COUNT(*) - COUNT("Customer ID") AS missing_customer_ids,
    COUNT("Customer ID") AS records_with_customer_id
FROM retail_2010_2011;

PRAGMA table_info(retail_2010_2011);

SELECT *
FROM retail_2010_2011
WHERE "Customer ID" IS NOT NULL
  AND TRIM(CAST("Customer ID" AS TEXT)) <> ''
LIMIT 10;


SELECT
    COUNT(*) AS total_records,

    SUM(CASE
        WHEN "Customer ID" IS NULL THEN 1
        ELSE 0
    END) AS null_ids,

    SUM(CASE
        WHEN TRIM(CAST("Customer ID" AS TEXT)) = '' THEN 1
        ELSE 0
    END) AS blank_ids,

    SUM(CASE
        WHEN "Customer ID" IS NOT NULL
         AND TRIM(CAST("Customer ID" AS TEXT)) <> ''
        THEN 1
        ELSE 0
    END) AS valid_customer_ids

FROM retail_2010_2011;

SELECT
    COUNT(*) AS duplicate_groups,
    SUM(record_count - 1) AS extra_duplicate_rows
FROM (
    SELECT
        "Invoice",
        "StockCode",
        "Description",
        "Quantity",
        "InvoiceDate",
        "Price",
        "Customer ID",
        "Country",
        COUNT(*) AS record_count
    FROM retail_2009_2010
    GROUP BY
        "Invoice",
        "StockCode",
        "Description",
        "Quantity",
        "InvoiceDate",
        "Price",
        "Customer ID",
        "Country"
    HAVING COUNT(*) > 1
);

