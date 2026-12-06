# Day 7 – Numeric Data Validation and Transaction Investigation

## 1. Learning Objectives

The objective of this session was to investigate numeric data quality in the Online Retail II dataset (2009–2010).

The session focused on:

- Understanding how SQLite handles text-to-number conversion using `CAST()`.
- Identifying suspicious Quantity and Price values.
- Investigating extreme numerical values.
- Examining unusual invoices and transactions.
- Calculating the financial impact of negative and zero prices.
- Understanding why unusual values should be investigated before being removed.

## 2. Understanding SQLite CAST()

The source table stores Quantity and Price as TEXT.

SQLite allows values to be converted using `CAST()`.

Examples tested:

```sql
SELECT CAST('12.50' AS REAL);
SELECT CAST('abc' AS REAL);
```

The first expression returns 12.5. The second returns 0.0.

This demonstrates an important data-quality risk: invalid text can be converted into a numeric value without necessarily generating an error.

**Learning point:** Successful SQL execution does not guarantee that the resulting data is valid.

## 3. Quantity Validation

A preliminary screening query was used to identify blank Quantity values and unexpected characters.

The query returned zero rows.

This indicated that no values matched the screening conditions. However, this was not a complete numeric validation because malformed values such as `--5` or `12.3.4` could still pass.

### Quantity range results

| Metric | Result |
|---|---:|
| Minimum Quantity | -9,600 |
| Maximum Quantity | 19,152 |
| Total records | 525,461 |
| Distinct Quantity values | 825 |

### Investigation of extreme quantities

Two records were investigated.

**Invoice 497946 – Denmark**

- 30 product lines.
- Customer ID: 13902.
- Total quantity: 83,774.
- Calculated invoice value: 16,973.10.

The unusually high quantity of 19,152 was part of a larger multi-product transaction. This supports the possibility of a bulk order.

**Conclusion:** Retain the transaction pending further evidence. A high quantity alone does not prove that a record is incorrect.

**Invoice 519017 – United Kingdom**

- One product line.
- Quantity: -9,600.
- Price: 0.
- Customer ID: Missing.
- Description: Missing.

This transaction contains several unusual characteristics.

**Conclusion:** Flag for further investigation. Its exact business purpose cannot be established from the available fields.

## 4. Price Validation

A preliminary screening query was used to identify blank prices and unexpected characters.

The query returned zero rows.

As with Quantity, this screening does not prove that every Price value is a valid number.

### Price range results

| Metric | Result |
|---|---:|
| Minimum Price | -53,594.36 |
| Maximum Price | 25,111.09 |
| Total records | 525,461 |
| Distinct Price values | 1,606 |

### Investigation of extreme prices

Three transactions were identified.

| Invoice | Description | Quantity | Price | Line value |
|---|---|---:|---:|---:|
| A506401 | Adjust bad debt | 1 | -53,594.36 | -53,594.36 |
| C512770 | Manual | -1 | 25,111.09 | -25,111.09 |
| 512771 | Manual | 1 | 25,111.09 | 25,111.09 |

The two manual transactions have opposite quantities and cancel each other financially.

The bad debt adjustment contributes -53,594.36.

**Conclusion:** These transactions appear to represent accounting adjustments rather than ordinary product sales. They should be classified separately when analysing standard product revenue.

## 5. Negative Price Analysis

The negative-price validation query returned:

| Metric | Result |
|---|---:|
| Negative-price records | 3 |
| Affected invoices | 3 |
| Total quantity | 3 |
| Total financial value | -136,552.02 |

Although only three records have negative prices, their combined financial impact is significant.

The transactions should be investigated and classified rather than automatically deleted.

## 6. Zero Price Analysis

The zero-price validation query returned:

| Metric | Result |
|---|---:|
| Zero-price records | 3,687 |
| Affected invoices | 3,346 |
| Total quantity | -186,472 |
| Total financial value | 0.00 |

The negative total quantity suggests that returns or credit-related transactions may be present.

However, the records have not yet been classified by quantity category.

## 7. Key Findings

1. The preliminary Quantity and Price screening queries returned no suspicious character matches.
2. The Quantity range included both very large positive and negative values.
3. The largest positive quantity was part of a multi-product transaction associated with a customer in Denmark.
4. Three negative-price transactions were identified, including a bad debt adjustment and two offsetting manual transactions.
5. There were 3,687 zero-price records across 3,346 invoices, requiring further investigation.

## 8. Skills Practised

- SQLite `CAST()`.
- `MIN()` and `MAX()`.
- `COUNT()` and `COUNT(DISTINCT)`.
- `SUM()` and calculated fields.
- `WHERE`, `IN` and `GROUP BY`.
- `ORDER BY`.
- `CASE` screening concepts.
- Invoice-level investigation.
- Financial impact analysis.
- Data-quality interpretation.

## 9. Business Interpretation

Unusual values should not automatically be treated as incorrect data.

A large quantity may represent a legitimate bulk order. A negative price may represent an accounting adjustment. A zero-price transaction may have a valid business explanation.

A data analyst must investigate the records, understand their business context and document the limitations before deciding how they should be treated in reporting.

## 10. Outstanding Work – Next Session

The next task is to classify zero-price transactions by Quantity category:

- Negative quantity.
- Positive quantity.
- Zero quantity.

The objective is to understand the composition of the 3,687 zero-price records before deciding how they should be handled in sales and returns analysis.

Further numeric format validation is also required because the initial GLOB checks are only preliminary screening checks.

## 11. Conclusion

Day 7 developed practical data-validation and investigation skills using the original Online Retail II dataset.

The session demonstrated why numeric conversion, extreme-value investigation and business interpretation are important parts of data analysis.

No source records were modified or deleted during this investigation.

**Project:** Online Retail II – SQL Data Analysis  
**Database:** SQLite  
**Tool:** SQLiteStudio 3.4.21  
**Dataset:** 2009–2010
