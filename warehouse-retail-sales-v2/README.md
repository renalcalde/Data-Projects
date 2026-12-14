# 🍺 Warehouse and Retail Sales Analysis

> **Version 2** of my [original analysis](https://github.com/renalcalde/data-projects-archieve/blob/main/warehouse-retail-sales-v1/README.md) with cleaner data, updated visuals and clearer findings.

## Project Background

The Montgomery County Warehouse and Retail Sales dataset from Data.gov, is a monthly public dataset tracking alcohol product movement and sales across Montgomery County, Maryland.

This project analyzes the dataset by using PostgreSQL to examine sales trends, product performance, and identifying key drivers. The findings were then translated into an interactive Tableau dashboard that illustrates sales by item type and over time, with emphasis on top-selling products and seasonal patterns.

Insights and recommendations are provided based on the following questions:

1. Which item types sell the most cases?
2. Which products sell the most cases, and which sell the least?
3. How has case volume changed over time?
4. Which suppliers account for the most cases sold?
5. How do retail sales, warehouse sales, and retail transfers compare across products and over time?
   
Link to the data source can be found [here](https://catalog.data.gov/dataset/warehouse-and-retail-sales?from_hint=eyJxIjoiV2FyZWhvdXNlIGFuZCByZXRhaWwgc2FsZXMiLCJzb3J0IjoicmVsZXZhbmNlIn0%3D).

An interactive Tableau dashboard can be found [here](https://public.tableau.com/app/profile/ren.alcalde/viz/warehouseandretaildashboard/dashboard).

## Data Overview 

The data comes from the [Montgomery County Warehouse and Retail Sales dataset](https://catalog.data.gov/dataset/warehouse-and-retail-sales?from_hint=eyJxIjoiV2FyZWhvdXNlIGFuZCByZXRhaWwgc2FsZXMiLCJzb3J0IjoicmVsZXZhbmNlIn0%3D) on Data.gov. This analysis uses the version last updated on December 5, 2026; because the dataset is updated monthly, newer versions may produce different results.

Two tables are used for this project: `product_sales` and `products` with a total count of 363,310 records.

<p align="center">
<img src="img/erd.png" alt="Entity Relationship Diagram" width="600">
</p>

## Executive Summary

### Overview of Findings
Alcohol sales in Montgomery County are driven by beer, which makes up about 70% of all cases sold and accounts for every top-selling product. Demand is strongly seasonal, peaking from May to August and dipping in January and February, with 2026 volume running lower than most prior years. Sales are also concentrated: the top 5 of 535 suppliers account for about 60% of cases, and warehouse sales (mostly to licensees) make up roughly 65% of case movement, a share that has grown since 2017 while retail's has declined.

Below is the overview page from the Tableau dashboard. The interactive dashboard can be viewed [here](https://public.tableau.com/app/profile/ren.alcalde/viz/warehouseandretaildashboard/dashboard).
<p align="center">
<img src="img/dashboard.png" alt="Warehouse and Retail Sales Dashboard">
</p>

### Products & Suppliers
- Beer accounts for about 70% of all cases sold, roughly four times the volume of wine, despite having far fewer records (50,880 vs. 217,003). This makes it the priority for inventory planning.
- All top-selling products are beers, led by Corona and Heineken, so keeping these brands in stock is especially important ahead of the summer peak.
- Each of the bottom five products sold fewer than 0.1 cases in total. These items should be reviewed to determine whether they are single-unit sales, discontinued products, or slow-moving stock.
- Just 5 of 535 suppliers (under 1%) account for roughly 60% of all cases sold, making reliable supply from these partners essential.
- Four of the top five are beer suppliers, while E & J Gallo is the only wine supplier in the group.

### Seasonality 
- The strongest months fall between May and August, averaging roughly 440,000 to 480,000 cases. Building inventory ahead of this period would help prevent stockouts.
- January and February are among the weakest months, averaging roughly 340,000 to 350,000 cases. Scaling back inventory during this period would help reduce excess stock.
- The 2026 monthly average is lower than that of every year except 2018 (January and February only), despite 2026 including peak summer months. This trend should be monitored using the same months across years.

*Note: May, April, and December each rest on a single year of data, and years with few months present may be skewed by seasonality.*

### Sales Channel
- Warehouse sales account for about 65% of all cases moved across the three channels, making warehouse inventory a key planning priority.
- Warehouse sales represent 100% of keg and 85.63% of beer movement, but only 8.15% of liquor movement. Wine is the most evenly distributed, so inventory should be planned by item type rather than with a single approach.
- Warehouse share rose from 63.67% in 2017 to 68.37% in 2026, while retail share fell from 18.33% to 15.52%. This trend should be monitored, as 2026 is an incomplete year.

## Recommendations

Based on the uncovered insights, the following recommendations have been provided:

- Prioritize beer inventory, especially keeping stock of top brands like Corona and Heineken, since beers makes up about 70% of case volume.
- Build stock before May and scale back for January and February, as monthly averages drop from as high as 480,000 cases to about 340,000.
- Set contingency plans for the top five suppliers, where a disruption could affect up to 60% of volume combined.
- Plan by sales channel, directing warehouse capacity toward kegs and beer (100% and 85.63% warehouse), and manage liquor primarily through retail channels, given its 8.15% warehouse share.
- Check products under 0.1 cases for discontinuation or single-unit sales before removing them.
  
## Limitations
- The dataset has incomplete monthly records and missing years from 2020 and 2026.
- Sales is measured in cases, dollar amounts are not included.

## SQL Queries
- [Import](sql/01_import.sql): Load raw CSV into a table
- [Data Quality Check](sql/02_data_quality_check.sql): Check for whitespace, NULLs, duplicates
- [Data Cleaning](sql/03_data_cleaning.sql): Standardizes text, fixes sales formats, and handles NULLs
- [Exploratory Data Analysis (EDA)](sql/04_eda.sql): Explore distributions, scope the data to products, and combine supplier name variants
- [Deep Dive Analysis](sql/05_deep_dive_analysis.sql): Analyzes the clean dataset to answer buisness questions
- [Export](sql/06_export.sql): Exports the cleaned data to create visualization

## Repository Structure
```
warehouse-and-retail-sales-analysis/
│
├── sql/                                 # PostgreSQL queries used for analysis
│   ├── 01_import.sql
│   ├── 02_data_quality_check.sql
│   ├── 03_data_cleaning.sql
│   ├── 04_eda.sql
│   ├── 05_deep_dive_analysis.sql
│   └── 06_export.sql
│
├── img/                                 # PNG images
│   ├── dashboard.png
│   └── erd.png
|
└── README.md                            # Project overview
```

