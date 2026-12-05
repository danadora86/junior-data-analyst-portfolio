# Day 6 – Customer ID Validation and Staging Table Improvement

## 1. Project Overview

**Project:** Online Retail II – Data Analysis  
**Dataset:** Online Retail II (2009–2010)  
**Database:** SQLite  
**Tool:** SQLiteStudio 3.4.21  
**Working table:** `retail_2009_2010_clean`  
**New staging table:** `retail_2009_2010_stage_v2`

## 2. Objective

The objective of Day 6 was to investigate missing and potentially invalid Customer ID values and improve the staging table.

During the previous analysis, an issue was identified with the original staging logic. Using `CAST("Customer ID" AS INTEGER)` converted blank text values into `0` in SQLite.

This created a data-quality problem because a missing customer identifier could be mistaken for a genuine numeric value.

The aim was to:

- Identify missing Customer ID values in the original dataset.
- Check whether non-blank Customer IDs contained unexpected characters.
- Correct the conversion logic.
- Create an improved staging table without deleting the original.
- Validate record counts, missing values and SQLite storage types.

## 3. Initial Customer ID Investigation

The first step was to categorise the original Customer ID values.

### SQL query

```sql
SELECT
    CASE
        WHEN "Customer ID" IS NULL
            THEN 'NULL'
        WHEN TRIM(CAST("Customer ID" AS TEXT)) = ''
            THEN 'Blank'
        WHEN TRIM(CAST("Customer ID" AS TEXT)) = '0'
            THEN 'Actual zero'
        ELSE 'Other customer ID'
    END AS customer_id_category,
    COUNT(*) AS total_records
FROM retail_2009_2010
GROUP BY customer_id_category;
```

### Results

| Customer ID category | Records |
|---|---:|
| Other customer ID | 417,534 |
| Blank | 107,927 |
| SQL NULL | 0 |
| Actual zero | 0 |
| **Total** | **525,461** |

### Interpretation

The investigation identified 107,927 records with blank Customer IDs.

This represents approximately 20.57% of the dataset.

No actual zero Customer IDs or existing SQL NULL values were identified in the original column.

The missing identifiers therefore needed to be handled correctly during the conversion process.

## 4. Validation of Non-Numeric Customer IDs

The next step was to check whether any non-blank Customer IDs contained unexpected non-numeric characters.

An initial screening query was reviewed and improved because its original GLOB pattern only checked whether the value started with a digit.

### Corrected SQL query

```sql
SELECT
    "Customer ID",
    COUNT(*) AS total_records
FROM retail_2009_2010
WHERE "Customer ID" IS NOT NULL
  AND TRIM(CAST("Customer ID" AS TEXT)) <> ''
  AND TRIM(CAST("Customer ID" AS TEXT)) GLOB '*[^0-9]*'
GROUP BY "Customer ID"
ORDER BY total_records DESC
LIMIT 20;
```

### Results

The query returned zero rows.

### Interpretation

No non-blank Customer ID values containing characters outside the range 0–9 were identified.

This supported proceeding with integer conversion for the non-blank identifiers.

## 5. Creating the Corrected Staging Table

The original staging table was preserved to allow comparison.

A new staging table, `retail_2009_2010_stage_v2`, was created using corrected Customer ID conversion logic.

### SQL query

```sql
CREATE TABLE retail_2009_2010_stage_v2 AS
SELECT
    *,
    CAST(Quantity AS INTEGER) AS Quantity_clean,
    CAST(Price AS REAL) AS Price_clean,
    CAST(
        NULLIF(TRIM(CAST("Customer ID" AS TEXT)), '')
        AS INTEGER
    ) AS Customer_ID_clean,
    TRIM(Description) AS Description_clean
FROM retail_2009_2010_clean;
```

### Explanation

The main improvement was the use of:

```sql
NULLIF(TRIM(CAST("Customer ID" AS TEXT)), '')
```

The expression works in three stages:

1. `CAST(... AS TEXT)` ensures the value is treated as text.
2. `TRIM()` removes leading and trailing spaces.
3. `NULLIF(..., '')` converts an empty string into SQL NULL.

The result is then converted to an integer.

This prevents blank Customer IDs from becoming zero during integer conversion.

## 6. Staging Table Record Count Validation

After creating the new table, the total record count was checked.

### SQL query

```sql
SELECT COUNT(*) AS total_records
FROM retail_2009_2010_stage_v2;
```

### Result

| Validation | Result |
|---|---:|
| Total records | 525,461 |

### Interpretation

The new staging table contains the same number of records as the original dataset.

No records were lost during the staging process.

## 7. Missing Customer ID Validation

The next validation checked the number of populated Customer IDs, SQL NULL values and zero values.

### SQL query

```sql
SELECT
    COUNT(*) AS total_records,
    COUNT(Customer_ID_clean) AS records_with_customer_id,
    COUNT(*) - COUNT(Customer_ID_clean) AS records_with_null_customer_id,
    SUM(
        CASE
            WHEN Customer_ID_clean = 0 THEN 1
            ELSE 0
        END
    ) AS records_with_zero_id
FROM retail_2009_2010_stage_v2;
```

### Results

| Validation | Records |
|---|---:|
| Total records | 525,461 |
| Customer IDs present | 417,534 |
| Customer IDs stored as NULL | 107,927 |
| Customer IDs equal to zero | 0 |

### Interpretation

The results confirmed that the corrected conversion worked as expected.

All 107,927 missing Customer IDs were preserved as SQL NULL values.

No missing Customer IDs were incorrectly converted into zero.

## 8. SQLite Data Type Validation

The final technical check examined the actual SQLite storage types of the cleaned columns.

### SQL query

```sql
SELECT
    typeof(Quantity_clean) AS quantity_type,
    typeof(Price_clean) AS price_type,
    typeof(Customer_ID_clean) AS customer_id_type,
    COUNT(*) AS total_records
FROM retail_2009_2010_stage_v2
GROUP BY
    typeof(Quantity_clean),
    typeof(Price_clean),
    typeof(Customer_ID_clean);
```

### Results

| Quantity type | Price type | Customer ID type | Records |
|---|---|---|---:|
| integer | real | integer | 417,534 |
| integer | real | null | 107,927 |

### Interpretation

The validation confirmed that:

- Quantity values are stored as integers.
- Price values are stored as real numbers.
- Populated Customer IDs are stored as integers.
- Missing Customer IDs are stored as genuine SQL NULL values.

The cleaned columns therefore have the expected storage types.

## 9. Key Data Quality Findings

The Day 6 investigation identified and corrected an important data-quality issue.

The original staging logic converted blank Customer IDs into zero when using a direct integer CAST in SQLite.

This could have caused incorrect customer-level analysis because zero would appear to be a valid identifier rather than a missing value.

The corrected staging logic uses NULLIF and TRIM before integer conversion.

The final results confirmed:

- 525,461 total records preserved.
- 417,534 populated Customer IDs.
- 107,927 missing Customer IDs correctly represented as SQL NULL.
- Zero Customer IDs incorrectly created through conversion.
- No non-numeric characters detected in non-blank Customer IDs.
- Correct SQLite storage types for the cleaned columns.

## 10. Skills Practised

During this session, the following SQL concepts and techniques were applied:

- `CAST()` for data type conversion.
- `NULLIF()` for handling empty values.
- `TRIM()` for removing unnecessary spaces.
- `CASE WHEN` for categorising records.
- `COUNT()` and `SUM()` for data validation.
- `GLOB` for identifying unexpected characters.
- `IS NULL` and SQL NULL handling.
- `typeof()` for checking SQLite storage types.
- `GROUP BY` for grouping validation results.
- Creating and validating staging tables.

## 11. Conclusion

Day 6 focused on improving data quality before further analysis.

The original staging table contained a conversion issue that caused missing Customer IDs to be represented as zero. By investigating the original data, correcting the SQL transformation and creating a new staging table, the issue was resolved.

The new `retail_2009_2010_stage_v2` table preserves all 525,461 records and correctly represents missing Customer IDs as SQL NULL.

The original staging table has been retained for comparison.

The corrected staging table is now ready for further data-quality checks and analytical work.

## 12. Next Steps

The next stage of the project will include:

- Further validation of Quantity and Price values.
- Checking for invalid or inconsistent descriptions.
- Comparing the original and corrected staging tables.
- Reviewing the overall cleaning process.
- Preparing the SQL analysis for the final portfolio project.

---

**Project status:** Day 6 completed – Customer ID validation and staging table improvement.

**Suggested Git commit message:**

`Improve customer ID validation and staging table quality`
