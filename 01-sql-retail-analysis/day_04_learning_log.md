# Day 4 – SQL Data Transformation, Staging Tables and Data Validation

**Project:** Online Retail II – Project 01  
**Tool:** SQLiteStudio 3.4.21  
**Database:** Online Retail II  
**Source table:** `retail_2009_2010_clean`  
**Staging table:** `retail_2009_2010_stage`  
**Status:** In progress

---

## 1. Learning Objectives

The main objective of Day 4 was to develop practical SQL skills in data transformation, database inspection, staging tables, data type conversion and financial data validation.

The session focused on:

- Inspecting database tables and structures.
- Understanding SQLite storage classes.
- Creating a staging table.
- Converting text values into numeric data types.
- Validating record counts after transformation.
- Calculating transaction-level revenue.
- Investigating negative quantities and revenue.
- Understanding the importance of preserving original data.

## 2. Database Inspection

The database was inspected using the SQLite system catalogue.

SQL query:

```sql
SELECT name
FROM sqlite_master
WHERE type = 'table'
ORDER BY name;
```

Three existing tables were identified:

- `retail_2009_2010`
- `retail_2009_2010_clean`
- `retail_2010_2011`

The staging table did not exist before the transformation exercise.

### Record Count Validation

The source table was checked using:

```sql
SELECT
    COUNT(*) AS total_records
FROM retail_2009_2010_clean;
```

**Result: 525,461 records.**

This established the baseline record count before creating the staging table.

## 3. Database Schema Inspection

The table structure was inspected using:

```sql
PRAGMA table_info(retail_2009_2010_clean);
```

The dataset contained eight columns:

| Column | Original data type |
|---|---|
| Invoice | Not explicitly declared |
| StockCode | Not explicitly declared |
| Description | Not explicitly declared |
| Quantity | Not explicitly declared |
| InvoiceDate | Not explicitly declared |
| Price | Not explicitly declared |
| Customer ID | Not explicitly declared |
| Country | Not explicitly declared |

Further inspection using SQLite's `typeof()` function identified the actual storage classes of Quantity, Price and Customer ID.

### Data Type Investigation

```sql
SELECT
    typeof(Quantity) AS quantity_type,
    typeof(Price) AS price_type,
    typeof("Customer ID") AS customer_id_type,
    COUNT(*) AS total_records
FROM retail_2009_2010_clean
GROUP BY
    typeof(Quantity),
    typeof(Price),
    typeof("Customer ID");
```

**Result:**

| Column | Actual storage class |
|---|---|
| Quantity | TEXT |
| Price | TEXT |
| Customer ID | TEXT |

All 525,461 records were returned in this storage-class combination.

This identified the need for explicit numeric conversion before performing numerical analysis.

## 4. Data Quality Assessment

The first inspection of Quantity and Price identified values that appeared numeric but were stored as TEXT.

An initial validation query was executed to check for blank values and attempted conversion failures.

**Results:**

| Validation | Records |
|---|---:|
| Total records | 525,461 |
| Blank or initially flagged Quantity values | 0 |
| Blank or initially flagged Price values | 0 |

These results represent preliminary checks, not a complete validation of all possible invalid numeric strings.

## 5. Staging Table Creation

A separate staging table was created to preserve the original dataset while introducing additional transformed columns.

The table was created using `CREATE TABLE AS SELECT`, retaining the original columns and adding:

- `Quantity_clean`
- `Price_clean`
- `Customer_ID_clean`
- `Description_clean`

The transformations used SQLite functions:

- `CAST()` for numeric conversion.
- `TRIM()` for removing leading and trailing whitespace.
- `CREATE TABLE IF NOT EXISTS` to avoid recreating an existing table.

The original source table was preserved.

## 6. Post-Transformation Validation

The staging table record count was checked.

**Result: 525,461 records.**

The source and staging tables therefore contained the same number of records.

### Data Type Conversion Validation

The new columns were inspected using:

```sql
SELECT
    typeof(Quantity_clean) AS quantity_type,
    typeof(Price_clean) AS price_type,
    typeof(Customer_ID_clean) AS customer_id_type,
    COUNT(*) AS total_records
FROM retail_2009_2010_stage
GROUP BY
    typeof(Quantity_clean),
    typeof(Price_clean),
    typeof(Customer_ID_clean);
```

**Results:**

| Column | New storage class |
|---|---|
| Quantity_clean | INTEGER |
| Price_clean | REAL |
| Customer_ID_clean | INTEGER |

All 525,461 records were returned with these storage classes.

This confirmed that the numeric conversions worked for the inspected fields.

## 7. Revenue Calculation

Transaction-level revenue was calculated using:

```sql
SELECT
    Invoice,
    Quantity_clean,
    Price_clean,
    Quantity_clean * Price_clean AS revenue
FROM retail_2009_2010_stage
LIMIT 10;
```

The calculation used:

**Revenue = Quantity × Unit Price**

Example:

12 × 6.95 = 83.40

The first ten transaction-line calculations were inspected and returned the expected results.

This exercise introduced calculated expressions and demonstrated how SQL can generate analytical values without modifying the underlying table.

## 8. Negative Quantity Investigation

Negative quantities were investigated separately because they may represent legitimate business transactions rather than data errors.

SQL query:

```sql
SELECT
    COUNT(*) AS negative_quantity_records,
    SUM(Quantity_clean) AS total_negative_quantity
FROM retail_2009_2010_stage
WHERE Quantity_clean < 0;
```

**Results:**

| Metric | Result |
|---|---:|
| Negative quantity records | 12,326 |
| Total negative quantity | -579,547 |

These records were retained for further investigation.

Possible business explanations include customer returns, cancellations and transaction adjustments.

No records were deleted.

## 9. Negative Revenue Investigation

The financial value associated with negative quantities was calculated.

SQL logic:

```sql
SELECT
    COUNT(*) AS negative_records,
    SUM(Quantity_clean * Price_clean) AS negative_revenue
FROM retail_2009_2010_stage
WHERE Quantity_clean < 0;
```

**Results:**

| Metric | Result |
|---|---:|
| Negative quantity records | 12,326 |
| Negative revenue | -630,228.94 |

The negative revenue total highlights the importance of distinguishing standard sales from potentially reversed or adjusted transactions.

Further invoice-level investigation is required before classifying these transactions.

## 10. SQL Skills Practised

The following SQL concepts were practised during this session:

| SQL concept | Practical application |
|---|---|
| SELECT | Retrieving data |
| COUNT(*) | Counting records |
| WHERE | Filtering records |
| GROUP BY | Grouping storage classes |
| SUM() | Calculating totals |
| CAST() | Converting data types |
| typeof() | Inspecting SQLite storage classes |
| TRIM() | Text standardisation |
| CREATE TABLE AS SELECT | Creating staging tables |
| IF NOT EXISTS | Preventing duplicate table creation |
| PRAGMA table_info | Inspecting database structure |
| Calculated expressions | Calculating transaction revenue |

## 11. Business Interpretation

The session demonstrated that successful data analysis requires more than extracting records.

Before using a dataset for reporting, an analyst must understand its structure, verify data types, validate transformations and investigate unusual business values.

The discovery of 12,326 negative quantity records demonstrates why automated deletion of unusual values can lead to misleading business results.

Negative transactions must be investigated in context before deciding how they should be treated in financial reporting.

## 12. Outstanding Work

The following tasks remain outstanding and must not be considered completed:

- Investigate negative invoice numbers and transaction types.
- Distinguish potential returns from cancellations and adjustments.
- Perform more rigorous numeric validation.
- Validate Customer ID conversions, including missing values.
- Check description standardisation.
- Complete staging table validation.
- Update the main project README.
- Save and organise SQL scripts and query results.

## 13. Key Learning Outcome

Day 4 strengthened practical SQL skills in database inspection, staging table creation, data type conversion, validation and transaction-level financial analysis.

The work established a foundation for more advanced SQL investigations and future Power BI reporting.

**Next session:** Continue the negative transaction investigation, then complete the remaining staging table quality checks.

---

**Project note:** This project uses the public Online Retail II dataset. No employer-confidential data or internal business information is included.
