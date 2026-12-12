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

<p align="center">
  <img src="dashboard.png" ><br>
  <a href="https://public.tableau.com/app/profile/ren.alcalde/viz/warehouseandretaildashboard/dashboard">View and interact with the dashboard</a>
</p>

<br>

- Beer accounts for about 70% of all cases sold, roughly four times more than wine, despite having far fewer records (50,880 vs 217,003)
- All top 5 products are beers with the most frequent brands being Corona & Heineken
- All bottom 5 products are tied with total cases sold being less than 0.1, suggesting these items were most likely sold as individual cans
- All 5 of the best months fall between May and August, pointing to high demands in the summer
- January and February make up three of the five weakest months, pointing to a post-holiday slowdown
- August 2026 is an exception: a summer month among the weakest, which suggests 2026 volume was lower overall (see the yearly averages below)

- 2017 and 2020 have the highest monthly averages, though both are partly boosted by including summer months
- 2018's low average reflects seasonality, since it only includes January and February
- 2026 stands out: it includes June to September, normally peak months, yet its average is lower than every year except 2018, suggesting a real decline in volume compared with 2017-2020
- This supports the seasonal pattern: May, July, and June have the highest averages, while January and February have the lowest
- Caveat: May, April, and December each rest on a single year of data, so their averages are less reliable than months backed by 3-4 years

- The top 5 suppliers account for roughly 60% of all cases sold, out of 535 suppliers in total
- The top 4 are all beer suppliers, matching beer's dominance
- E & J Gallo is the only wine supplier in the top 5


- Warehouse sales make up about 65% of all case movement
- Retail sales and transfers are almost equal, meaning stores sell close to what they receive
- Beer and kegs are overwhelmingly warehouse-driven (85.63% and 100%), pointing to high demand most likely from bars and restaurants
- Liquor is the opposite, being retail-driven with only 8.15% from warehouse sales
- Wine is the most balanced between channels
- Non-alcohol is the only major type where retail sales clearly exceed transfers, suggesting stores sold down existing stock

- Warehouse share has grown steadily, from 63.67% in 2017 to 68.37% in 2026, while retail share has declined from 18.33% to 15.52%
- This suggests a gradual shift in volume toward licensees and away from county retail stores
- Caveat: years with few months present may be affected by seasonality

## Recommendations

## Limitations
- The dataset has incomplete monthly records and missing years from 2020 and 2026
- Sales is measured in cases, dollar amounts are not included

