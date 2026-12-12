# 🛒 Warehouse and Retail Sales Analysis

## Objective
Use the Warehouse and Retail Sales data to identify patterns in product sales and movement (measured in cases) and give County liquor operations leadership recommendations on purchasing, inventory, and supplier strategy.

**Dataset**: [Warehouse and Retail Sales](https://catalog.data.gov/dataset/warehouse-and-retail-sales?from_hint=eyJxIjoiV2FyZWhvdXNlIGFuZCByZXRhaWwgc2FsZXMiLCJzb3J0IjoicmVsZXZhbmNlIn0%3D)

**Tools**: PostgreSQL & Tableau

### Questions
1. Which item types sell the most cases?
2. Which products sell the most cases, and which sell the least?
3. How has case volume changed over time?
4. Which suppliers account for the most cases sold?
5. How do retail sales, warehouse sales, and retail transfers compare across products and over time?

## Project Structure
| File | Description |
|------|-------------|
| [01_import.sql](sql/01_import.sql) | Load raw CSV into a table |
| [02_data_quality_check.sql](sql/02_data_quality_check.sql) | Check whitespace, NULLs, duplicates |
| [03_data_cleaning.sql](sql/03_data_cleaning.sql) | Standardize text, fix sales formats, handle NULLs |
| [04_eda.sql](sql/04_eda.sql) | Explore distributions, scope to products, merge supplier variants |
| [05_deep_dive_analysis.sql](sql/05_deep_dive_analysis.sql) | Analyze the clean dataset to answer the following questions |
| [06_export.sql](sql/06_export.sql) | Export the clean data to create visualization |

## Key Findings

## Recommendations

## Limitations
- The dataset has incomplete monthly records and missing years from 2020 and 2026
- Sales is measured in cases, dollar amounts are not included

