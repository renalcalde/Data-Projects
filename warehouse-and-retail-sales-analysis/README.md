# 🛒 Warehouse and Retail Sales Analysis

## Introduction

This project analyzes Montgomery County, Maryland's alcohol Warehouse and Retail Sales dataset from Data.gov. Using PostgreSQL, I explored sales trends, top-performing products, and supplier and item-type performance to identify what drives sales. I then built an interactive Tableau dashboard that visualizes sales by item type and over time, highlighting top sellers and seasonal trends.

<p align="center">
  <img src="dashboard.png"><br>
</p>

**Tools**: PostgreSQL | Tableau

**Live Dashboard**:[Warehouse and Retail Dashboard](https://public.tableau.com/app/profile/ren.alcalde/viz/warehouseandretaildashboard/dashboard)

## Objective

Use the Warehouse and Retail Sales data to identify patterns in product sales and movement (measured in cases) and give Montgomery County alcohol operations recommendations on purchasing, inventory, and supplier strategy.

### Questions
1. Which item types sell the most cases?
2. Which products sell the most cases, and which sell the least?
3. How has case volume changed over time?
4. Which suppliers account for the most cases sold?
5. How do retail sales, warehouse sales, and retail transfers compare across products and over time?

## Key Findings

### Products
- **Beer dominates volume**: it accounts about 70% of all cases sold, roughly four times more than wine, despite having far fewer records (50,880 vs 217,003).
- **Top sellers are all beer**, led by Corona & Heineken.
- **Bottom sellers are likely single-unit items**: all bottom 5 products sold fewer than 0.1 cases total, suggesting they were sold as individual cans.

### Seasonality 
- **Summer peaks**: months that performed the best fall between May and August.
- **Post-holiday slump**: January and February make up three of the five weakest months.
- **Volume appears to be declining:** 2026 includes peak summer months, yet its monthly average is lower than every year except 2018 (which only includes Jan-Feb).

### Suppliers 
- **Highly concentrated**: the top 5 suppliers account for roughly 60% of all cases sold, out of 535 suppliers in total.
- **Beer suppliers dominate popularity**: the top 4 are beer suppliers, while E & J Gallo is the only wine supplier in the top 5.

### Sales Channel
- **Warehouse sales drive volume**: they make up about 65% of all case movement.
- **Channels vary by product**: beer (85.63%) and kegs (100%) are overwhelmingly warehouse-driven, while liquor is the opposite at only 8.15%. Wine is the most balanced.
- **Shift away from retail**: warehouse share grew from 63.67% in 2017 to 68.37% in 2026, while retail share fell from 18.33% to 15.52%.

*Note: May, April, and December each rest on a single year of data, and years with few months present may be skewed by seasonality.*

## Recommendations
- **Prioritize beer inventory,** especially top brands like Corona and Heineken, since beer drives most of the volume.
- **Stock up ahead of summer (May-August)** and scale back in January-February to match demand and reduce excess inventory.
- **Review low-volume items.** Products selling under 0.1 cases may be candidates for discontinuing or bundling.
- **Manage supplier dependence.** With 5 suppliers accounting for about 60% of cases, secure strong relationships with them and consider diversifying to reduce risk.
- **Tailor strategy by channel.** Focus on licensee relationships for beer and kegs, and on retail for liquor.
- **Investigate the decline in retail share and overall 2026 volume,** since it may reflect a lasting shift toward licensees.

## Limitations
- The dataset has incomplete monthly records and missing years from 2020 and 2026
- Sales is measured in cases, dollar amounts are not included

## Repository Structure

```text
Warehouse and Retail Sales Analysis/
│
├── data/
│   └── Mall_Customers.csv
│
├── sql/
│   ├── 01_import.sql
│   ├── 02_data_quality_check.sql
│   ├── 03_data_cleaning.sql
│   ├── 04_eda.sql
│   ├── 05_deep_dive_analysis.sql
│   └── 06_export.sql
│
└── README.md
```





<br>



## Objective
Use the Warehouse and Retail Sales data to identify patterns in product sales and movement (measured in cases) and give Montgomery County alcohol operations recommendations on purchasing, inventory, and supplier strategy.

### Questions
1. Which item types sell the most cases?
2. Which products sell the most cases, and which sell the least?
3. How has case volume changed over time?
4. Which suppliers account for the most cases sold?
5. How do retail sales, warehouse sales, and retail transfers compare across products and over time?



## Dataset & Tools

This project uses **Warehouse and Retail Sales** from Data.gov.

**Dataset** [Warehouse and Retail Sales](https://catalog.data.gov/dataset/warehouse-and-retail-sales?from_hint=eyJxIjoiV2FyZWhvdXNlIGFuZCByZXRhaWwgc2FsZXMiLCJzb3J0IjoicmVsZXZhbmNlIn0%3D)

**Tools**: PostgreSQL & Tableau

## Project Structure
| File | Description |
|------|-------------|
| [01_import.sql](sql/01_import.sql) | Load raw CSV into a table |
| [02_data_quality_check.sql](sql/02_data_quality_check.sql) | Check whitespace, NULLs, duplicates |
| [03_data_cleaning.sql](sql/03_data_cleaning.sql) | Standardize text, fix sales formats, handle NULLs |
| [04_eda.sql](sql/04_eda.sql) | Explore distributions, scope to products, merge supplier variants |
| [05_deep_dive_analysis.sql](sql/05_deep_dive_analysis.sql) | Analyze the clean dataset to answer the following questions |
| [06_export.sql](sql/06_export.sql) | Export the clean data to create visualization |

