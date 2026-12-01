# Day 5 – Advanced SQL: Investigating Negative Transactions and Data Quality

**Project:** Online Retail II – SQL Data Analysis  
**Database:** `uk_retail_analysis.db`  
**Tool:** SQLiteStudio 3.4.21  
**Table:** `retail_2009_2010_stage`  
**Focus:** Negative transactions, zero prices, invoice patterns, customer identification and data quality investigation.

---

## 1. Learning Objectives

The objectives of this session were to:

- Investigate negative-quantity transactions.
- Identify possible credit invoices and other transaction types.
- Understand the relationship between negative quantities and zero prices.
- Identify suspicious stock movements.
- Investigate missing product descriptions.
- Analyse customer identification issues.
- Use SQL to group, categorise and compare transactions.
- Distinguish data-quality findings from confirmed business explanations.

## 2. Investigating Negative-Quantity Transactions

The first investigation examined transactions where `Quantity_clean` was less than zero.

```sql
SELECT
    Invoice,
    StockCode,
    Description,
    Quantity_clean,
    Price_clean,
    Customer_ID_clean,
    Country
FROM retail_2009_2010_stage
WHERE Quantity_clean < 0
LIMIT 20;
```

### Initial observations

The first 20 records showed:

- Negative quantities.
- Positive unit prices.
- Invoice references beginning with the letter C.
- Different products and customers.
- Transactions from different countries.

Invoice references beginning with C could indicate credit transactions, but this needed further investigation.

### SQL concept: LIKE

The SQL operator `LIKE` allows pattern matching.

Examples:

- `LIKE 'C%'` – values starting with C.
- `LIKE '%C'` – values ending with C.
- `LIKE '%C%'` – values containing C.
- `LIKE 'C_'` – values starting with C followed by exactly one character.

## 3. Categorising Negative Transactions

The next query classified negative-quantity records according to their invoice reference.

```sql
SELECT
    CASE
        WHEN Invoice LIKE 'C%' THEN 'Credit invoice'
        ELSE 'Other invoice'
    END AS invoice_type,
    COUNT(*) AS total_records
FROM retail_2009_2010_stage
WHERE Quantity_clean < 0
GROUP BY
    CASE
        WHEN Invoice LIKE 'C%' THEN 'Credit invoice'
        ELSE 'Other invoice'
    END;
```

### Results

| Invoice category | Records |
|---|---:|
| Credit invoice | 10,205 |
| Other invoice | 2,121 |
| Total | 12,326 |

### Analysis

- 82.8% of negative-quantity records had invoice references beginning with C.
- 17.2% had other invoice references.

This demonstrated that not all negative-quantity transactions should automatically be classified as credit invoices.

## 4. Investigating Other Invoice References

The next investigation focused on the 2,121 negative-quantity records with invoice references not beginning with C.

```sql
SELECT
    Invoice,
    COUNT(*) AS negative_records,
    SUM(Quantity_clean) AS total_quantity,
    ROUND(SUM(Quantity_clean * Price_clean), 2) AS total_value
FROM retail_2009_2010_stage
WHERE Quantity_clean < 0
  AND Invoice NOT LIKE 'C%'
GROUP BY Invoice
ORDER BY negative_records DESC
LIMIT 20;
```

### Initial observations

The 20 displayed invoices had:

- One negative-quantity record per invoice.
- Negative quantities.
- Zero monetary value.

This suggested a different transaction pattern from the positive-price credit transactions.

Further investigation was required to understand the business purpose of these records.

## 5. Validating Zero Prices Against the Original Dataset

To establish whether zero prices were introduced during cleaning, the original source table was inspected.

```sql
SELECT
    Invoice,
    StockCode,
    Description,
    Quantity,
    Price,
    "Customer ID",
    Country
FROM retail_2009_2010
WHERE Invoice IN (
    '538162', '538161', '538159', '538158',
    '538092', '538090', '538074', '538072',
    '538061', '538058'
)
ORDER BY Invoice;
```

### Findings

The original records also contained:

- Negative quantities.
- Zero prices.
- Missing descriptions.
- Descriptions such as `faulty`, `?` and `Dotcom sales`.

This confirmed that the zero prices were present in the original dataset and were not introduced by the staging-table cleaning process.

## 6. Quantifying Zero-Price Transactions

The next query measured the scale of negative-quantity records with zero prices.

```sql
SELECT
    COUNT(*) AS total_records,
    COUNT(DISTINCT Invoice) AS total_invoices,
    SUM(Quantity_clean) AS total_quantity,
    SUM(CASE
        WHEN Description_clean IS NULL
             OR Description_clean = ''
        THEN 1 ELSE 0
    END) AS missing_descriptions
FROM retail_2009_2010_stage
WHERE Quantity_clean < 0
  AND Price_clean = 0;
```

### Results

| Metric | Result |
|---|---:|
| Total records | 2,121 |
| Distinct invoices | 2,121 |
| Total negative quantity | -366,128 |
| Missing descriptions | 1,827 |

### Analysis

86.1% of the zero-price negative-quantity records had missing product descriptions.

These records were flagged for investigation rather than automatically deleted or modified.

## 7. Comparing Zero-Price and Positive-Price Transactions

To understand the difference between the two transaction groups, the following query was executed.

```sql
SELECT
    CASE
        WHEN Price_clean = 0 THEN 'Zero price'
        WHEN Price_clean > 0 THEN 'Positive price'
        ELSE 'Other price'
    END AS price_category,
    COUNT(*) AS total_records,
    SUM(Quantity_clean) AS total_quantity,
    COUNT(DISTINCT Invoice) AS total_invoices
FROM retail_2009_2010_stage
WHERE Quantity_clean < 0
GROUP BY
    CASE
        WHEN Price_clean = 0 THEN 'Zero price'
        WHEN Price_clean > 0 THEN 'Positive price'
        ELSE 'Other price'
    END;
```

### Results

| Metric | Positive price | Zero price |
|---|---:|---:|
| Records | 10,205 | 2,121 |
| Distinct invoices | 4,591 | 2,121 |
| Total quantity | -213,419 | -366,128 |

### Business interpretation

The zero-price group represented approximately 17.2% of negative-quantity records but accounted for approximately 63.2% of the total negative units.

This was an important finding because the number of records alone did not represent the full scale of the issue.

The zero-price group required further investigation because of its disproportionately large negative quantities.

## 8. Identifying Products with Large Negative Quantities

The following query identified products with the largest negative quantities among zero-price transactions.

```sql
SELECT
    StockCode,
    Description_clean,
    COUNT(*) AS total_records,
    SUM(Quantity_clean) AS total_quantity
FROM retail_2009_2010_stage
WHERE Quantity_clean < 0
  AND Price_clean = 0
GROUP BY
    StockCode,
    Description_clean
ORDER BY total_quantity ASC
LIMIT 15;
```

### Key findings

Some of the largest negative quantities were associated with:

| Stock code | Description | Negative quantity |
|---|---|---:|
| 84016 | ebay sales | -13,500 |
| 22197 | Missing | -10,220 |
| 20852 | given away | -10,000 |
| 22126 | given away | -10,000 |
| 22759 | Missing | -9,600 |
| 10120 | Zebra invoicing error | -9,000 |
| 16235 | ? | -9,000 |

### Observations

- Some descriptions were missing.
- Some descriptions contained operational comments.
- The same stock codes appeared with different descriptions.
- The descriptions `given away`, `ebay sales` and `Zebra invoicing error` suggested possible non-standard stock movements.

These descriptions were treated as investigation clues rather than confirmed transaction classifications.

## 9. Detailed Investigation of Stock Code 84016

Stock code 84016 was selected for further investigation because of its large negative quantity and inconsistent descriptions.

```sql
SELECT
    Invoice,
    StockCode,
    Description,
    Quantity_clean,
    Price_clean,
    Customer_ID_clean,
    Country
FROM retail_2009_2010_stage
WHERE StockCode = '84016'
  AND Quantity_clean < 0
  AND Price_clean = 0
ORDER BY Invoice;
```

### Results

| Invoice | Description | Quantity |
|---|---|---:|
| 500321 | ebay sales | -3,300 |
| 502457 | ebay sales | -5,200 |
| 502458 | ebay sales | -5,000 |
| 506648 | invoice 506647 | -299 |
| 514363 | Ebay sales by the box. | -7,100 |
| **Total** | | **-20,899** |

### Additional observations

All five records:

- Had zero prices.
- Were associated with the United Kingdom.
- Had a cleaned customer ID of zero.
- Had negative quantities.

The descriptions suggested possible eBay-related sales or other non-standard stock movements.

However, the exact business purpose could not be confirmed from these records alone.

## 10. Investigating Customer Identification

The next step examined customer IDs associated with zero-price negative transactions.

```sql
SELECT
    Customer_ID_clean,
    COUNT(*) AS total_records,
    COUNT(DISTINCT Invoice) AS total_invoices,
    SUM(Quantity_clean) AS total_quantity
FROM retail_2009_2010_stage
WHERE Quantity_clean < 0
  AND Price_clean = 0
GROUP BY Customer_ID_clean
ORDER BY total_records DESC;
```

### Results

| Customer ID | Records | Invoices | Total quantity |
|---|---:|---:|---:|
| 0 | 2,121 | 2,121 | -366,128 |

All zero-price negative-quantity records had a cleaned customer ID of zero.

### Important data-cleaning limitation

The staging table was created using:

```sql
CAST("Customer ID" AS INTEGER) AS Customer_ID_clean
```

SQLite can convert an empty text value into integer `0`.

Therefore, a cleaned customer ID of zero does not necessarily mean that the original dataset contained an actual customer ID of zero.

The original customer ID values must be checked before concluding that these records belong to a non-standard customer account.

This is an important limitation of the current cleaning process.

## 11. Comparing Customer IDs Across Price Categories

The final query compared customer identification across both zero-price and positive-price negative transactions.

```sql
SELECT
    CASE
        WHEN Customer_ID_clean = 0 THEN 'Customer ID 0'
        WHEN Customer_ID_clean IS NULL THEN 'Missing customer ID'
        ELSE 'Identified customer'
    END AS customer_category,
    CASE
        WHEN Price_clean = 0 THEN 'Zero price'
        ELSE 'Positive price'
    END AS price_category,
    COUNT(*) AS total_records
FROM retail_2009_2010_stage
WHERE Quantity_clean < 0
GROUP BY
    customer_category,
    price_category
ORDER BY
    customer_category,
    price_category;
```

### Results

| Customer category | Price category | Records |
|---|---|---:|
| Customer ID 0 | Positive price | 366 |
| Customer ID 0 | Zero price | 2,121 |
| Identified customer | Positive price | 9,839 |
| **Total** | | **12,326** |

### Interpretation

The results showed:

- 2,121 zero-price records had a cleaned customer ID of zero.
- Another 366 positive-price records also had a cleaned customer ID of zero.
- 9,839 positive-price records had an identified customer ID.

This established that customer ID zero was not exclusively associated with zero-price transactions.

However, because of SQLite's conversion of blank text to zero, the original values still need validation.

---

## 12. Main Findings and Business Insights

The investigation identified several important patterns:

**Finding 1 – Negative transactions**

A total of 12,326 negative-quantity records were identified.

**Finding 2 – Invoice references**

10,205 records (82.8%) had invoice references beginning with C. The remaining 2,121 records required separate investigation.

**Finding 3 – Zero-price transactions**

2,121 negative-quantity records had zero prices, representing 63.2% of the total negative units.

**Finding 4 – Missing descriptions**

1,827 of the zero-price negative-quantity records (86.1%) had missing descriptions.

**Finding 5 – Unusual stock movements**

Stock code 84016 had five zero-price negative-quantity records representing a combined negative quantity of 20,899 units.

**Finding 6 – Customer identification**

All 2,121 zero-price negative-quantity records had a cleaned customer ID of zero. However, this may be caused by converting blank source values into integers.

## 13. Data Quality Recommendations

Based on the investigation, the following actions are recommended:

1. Preserve the original source data.
2. Investigate negative-quantity transactions separately from ordinary sales.
3. Validate invoice prefixes before classifying credit transactions.
4. Flag zero-price transactions for further investigation.
5. Investigate missing product descriptions.
6. Standardise inconsistent product descriptions only after validating product identity.
7. Check original customer ID values before interpreting cleaned zero values.
8. Avoid automatically deleting suspicious records.
9. Maintain a data-quality log documenting anomalies and decisions.

## 14. SQL Skills Practised

During this session, I practised:

| SQL concept | Application |
|---|---|
| `WHERE` | Filtering negative quantities |
| `LIKE` | Identifying invoice prefixes |
| `CASE WHEN` | Categorising transaction types |
| `GROUP BY` | Grouping transactions |
| `COUNT()` | Counting records |
| `COUNT(DISTINCT)` | Counting unique invoices |
| `SUM()` | Calculating total quantities |
| `ROUND()` | Formatting monetary values |
| `ORDER BY` | Ranking unusual quantities |
| `LIMIT` | Inspecting selected records |
| `IN` | Filtering selected invoices |
| `IS NULL` | Checking missing values |
| `CAST()` | Converting data types |
| `TRIM()` | Cleaning text values |

## 15. Outstanding Tasks

The following tasks remain incomplete and must be addressed in future sessions:

- Verify whether cleaned customer ID zero represents blank source values.
- Investigate the 366 positive-price transactions with cleaned customer ID zero.
- Examine the remaining zero-price stock codes.
- Investigate invoice relationships and possible cancellations.
- Review missing product descriptions.
- Assess whether the staging table requires improved validation.
- Create reusable SQL scripts for the completed investigations.
- Update the main project README with validated findings.
- Save relevant query results for portfolio evidence.

## 16. Final Reflection

This session demonstrated how SQL can be used to investigate unusual transaction patterns and identify potential data-quality problems.

Rather than immediately deleting or changing suspicious records, the analysis focused on understanding the data, comparing transaction groups and identifying patterns that could have business significance.

An important lesson was that cleaning operations can introduce interpretation problems. For example, converting blank customer IDs into integers can result in zero values that may be mistaken for genuine identifiers.

The next stage will focus on validating the original customer ID values and improving the reliability of the staging table.

**Project status: In progress – negative transaction investigation completed, with further validation required.**
