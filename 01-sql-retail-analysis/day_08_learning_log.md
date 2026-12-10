# Day 8 – Zero-Price Transaction Analysis

## Learning objectives

- Use CASE to classify transactions.
- Apply GROUP BY and aggregate functions.
- Investigate zero-price transactions.
- Compare zero-price and positive-price records.
- Identify unusual product quantities and prices.
- Interpret findings and recommend further investigation.

## 1. Zero-price transaction classification

The dataset contained 3,687 zero-price records.

| Quantity category | Records | Total quantity |
|---|---:|---:|
| Negative quantity | 2,121 | -366,128 |
| Positive quantity | 1,566 | 179,656 |
| **Total** | **3,687** | **-186,472** |

The negative quantities exceeded the positive quantities, producing a net quantity of -186,472.

## 2. Product-level investigation

Three products were selected for further analysis.

| StockCode | Product | Zero-price positive quantity |
|---|---|---:|
| 84016 | Flag of St George Car Flag | 17,996 |
| 22950 | Missing description in selected records | 1,052 |
| 46000M | Polyester Filler Pad 45x45cm | 1,008 |

The investigation identified unusually large quantities, missing descriptions and missing customer identifiers.

## 3. Price comparison

The products also appeared in positive-price transactions.

- Product 22950 had positive prices ranging from £1.25 to £2.98.
- Product 46000M had a consistent positive price of £1.55.
- Product 84016 had positive prices ranging from £0.35 to £1,157.15.

The zero-price records included both positive and negative quantities. Some descriptions referred to sales channels or invoice references rather than product names.

## 4. Invoice 507637 investigation

An individual transaction showed:

| Field | Value |
|---|---|
| Invoice | 507637 |
| StockCode | 84016 |
| Quantity | 1 |
| Price | £1,157.15 |
| Line value | £1,157.15 |
| Customer ID | Displayed as blank |

The invoice-level investigation returned:

- 2 invoice lines.
- Total quantity of 10,201.
- Invoice value of £1,157.15.
- 1 distinct product code.
- COUNT(Customer ID) returned 2.

The two invoice lines include the 10,200-unit zero-price transaction and the one-unit transaction priced at £1,157.15.

**Important SQL finding:** COUNT(column) excludes SQL NULL but includes empty strings. Therefore, COUNT(Customer ID) cannot independently confirm that customer identifiers are populated. TRIM and NULLIF should be used to identify non-empty values.

## 5. SQL concepts practised

- CASE WHEN – conditional classification.
- GROUP BY – grouping records for analysis.
- COUNT(*) – counting records.
- SUM() – calculating total quantities.
- MIN() and MAX() – identifying price ranges.
- DISTINCT – identifying unique product codes.
- CAST() – converting values for calculations.
- NULLIF() and TRIM() – handling blank values.
- COUNT(column) – understanding NULL handling.

## 6. Key findings and recommendations

1. Zero-price transactions contain both positive and negative quantities.
2. Product 84016 has unusually large quantities recorded at zero price.
3. Product 22950 has missing descriptions in the selected zero-price records.
4. Product 46000M has both positive-price and zero-price transactions.
5. Invoice 507637 contains an unusually high unit price compared with the other recorded prices for product 84016.

These records should be flagged for further investigation. They should not automatically be deleted or corrected without business evidence.

## 7. Next steps

- Validate blank and NULL Customer IDs separately.
- Investigate unusual invoice values.
- Check whether zero-price records represent promotions, adjustments, replacements or data-quality issues.
- Document findings and preserve the original dataset.

**Project:** Online Retail II – SQL Data Quality Analysis  
**Tool:** SQLiteStudio  
**Status:** Day 8 learning exercises completed; documentation and GitHub commit pending.
