
--==================================================================
-- WAREHOUSE AND RETAIL SALES:
-- 05. Deep-Dive Analysis 
-- Analyse the data to answer the following business questions:
--    Q1. Which item types sell the most cases?
--    Q2. Which products sell the most cases, and which sell the least?
--    Q3. How has case volume changed over time?
--    Q4. Which suppliers account for the most cases sold?
--    Q5. How do retail sales, warehouse sales, and retail transfers compare across products and over time?
--
-- Notes:
--   - "Cases sold" = retail_sales + warehouse_sales 
--   - Retail transfers are internal shipments to county stores, not sales, so they are excluded except in Q5, where they are compared directly.
--   - Because 2021-2025 are missing and several years are incomplete, years are compared using average cases per month.
--==================================================================

--------------------------------------------------------------------
-- Q1. Which item types sell the most cases?
--------------------------------------------------------------------

SELECT
    item_type,
    COUNT(*) AS item_month_records,
    SUM(retail_sales + warehouse_sales) AS total_cases_sold,
    ROUND(100.0 * SUM(retail_sales + warehouse_sales)
          / SUM(SUM(retail_sales + warehouse_sales)) OVER (), 2) AS pct_of_cases_sold
FROM product_sales
GROUP BY item_type
ORDER BY total_cases_sold DESC;
/*
Result:
item_type     item_month_records  total_cases_sold   pct_of_cases_sold
BEER          50880               8394068.80         70.17      
WINE          217003              2192371.27         18.33
LIQUOR        80700               1144197.97         9.57
KEGS          11612               136676.00          1.14
NON-ALCOHOL   3066                94496.51           0.79
REF           49                  224.49             0.00

- Beer roughly account for about 70% of all cases sold, the most cases (8,394,068.80) despite having lower records of 50,880 
- Compared to wine who has the highest record count of 217,003 but comes second in terms of cases being sold (2,192,371.27)

- Beer accounts for about 70% of all cases sold, roughly four times more than wine, despite having far fewer records (50,880 vs 217,003)
*/

--------------------------------------------------------------------
-- Q2. Which products sell the most cases, and which sell the least?
--------------------------------------------------------------------

-- The dataset doesn't define a product, so I treat each item_code as one product 
-- item_descriptions aren't reliable identifiers, since some item codes have more than one description
SELECT 
    COUNT(DISTINCT item_code) AS unique_code, 
    COUNT(DISTINCT item_description) AS unique_desciption 
FROM product_sales;
/*
Result:
- unique_code: 43,570	
- unique_description: 45,244
*/

-- To make this easier, I created a new table that uses one row per item_code using the most recent item_description and item_type
DROP TABLE IF EXISTS products;

CREATE TABLE products AS
SELECT DISTINCT ON (item_code)
    item_code,
    item_description,
    item_type
FROM product_sales
ORDER BY item_code, year_month DESC;

-- Top 5 products by cases sold
SELECT
    p.item_code,
    p.item_description,
    p.item_type,
    SUM(s.retail_sales + s.warehouse_sales) AS total_cases_sold
FROM product_sales s
JOIN products p 
    ON s.item_code = p.item_code
GROUP BY p.item_code, p.item_description, p.item_type
ORDER BY total_cases_sold DESC
LIMIT 5;
/*
Result:
item_description                     item_type    total_cases_sold
CORONA EXTRA LOOSE NR - 12OZ	     BEER	      385633.15
CORONA EXTRA 2/12 NR - 12OZ	         BEER	      293677.58
HEINEKEN LOOSE NR - 12OZ	         BEER	      215290.75
HEINEKEN 2/12 NR - 12OZ	             BEER	      182826.32
MILLER LITE 30PK CAN - 12OZ	         BEER	      170601.24

- All top 5 products are beers with the most frequent brands being Corona & Heineken
*/

-- Bottom 5 products by cases sold
-- Items with a net total of zero or less are excluded
SELECT
    p.item_code,
    p.item_description,
    p.item_type,
    SUM(s.retail_sales + s.warehouse_sales) AS total_cases_sold
FROM product_sales s
JOIN products p ON s.item_code = p.item_code
GROUP BY p.item_code, p.item_description, p.item_type
HAVING SUM(s.retail_sales + s.warehouse_sales) > 0
ORDER BY total_cases_sold 
LIMIT 5;
/*
Result:
item_description                                   item_type    total_cases_sold
99 SCHNAPPS TRICK OR TREAT BAG 8/15PK - 50ML	   LIQUOR	    0.04
LEO BEER - THAILAND	                               BEER	        0.04
PAUL MASSON GRANDE AMBER BRANDY VSOP - 375ML	   LIQUOR	    0.04
RED STRIPE LIGHT 4/6 NR - 12OZ	                   BEER	        0.04
PUB DOG MONSTER MASH PUNPKIN 4/6NR - 12OZ	       BEER	        0.04

- All bottom 5 products are tied with total cases sold being less than 0.1
*/

--------------------------------------------------------------------
-- Q3. How has case volume changed over time?
--------------------------------------------------------------------

-- Total cases sold across the whole period
SELECT 
    SUM(retail_sales + warehouse_sales) AS total_cases_sold
FROM product_sales;
-- Result: 11,962,035.04

-- Cases sold per month
SELECT 
    year_month,
    SUM(retail_sales + warehouse_sales) AS total_cases_sold
FROM product_sales
GROUP BY year_month
ORDER BY year_month;

-- Top 5 months by cases sold
SELECT 
    year_month,
    SUM(retail_sales + warehouse_sales) AS total_cases_sold
FROM product_sales
GROUP BY year_month
ORDER BY total_cases_sold DESC
LIMIT 5;
/*
Result:
year_month  total_cases_sold
2020-07-01	514974.98
2019-05-01	484203.37
2017-06-01	483088.47
2017-08-01	475845.67
2019-07-01	471723.60

- All 5 of the best months fall between May and August, pointing to high demands in the summer
*/

-- Bottom 5 months by cases sold
SELECT 
    year_month,
    SUM(retail_sales + warehouse_sales) AS total_cases_sold
FROM product_sales
GROUP BY year_month
ORDER BY total_cases_sold 
LIMIT 5;
/*
Result:
year_month  total_cases_sold
2019-02-01	333586.82
2018-01-01	335951.32
2026-08-01	338420.56
2018-02-01	347602.89
2026-11-01	357289.60

- January and February make up three of the five weakest months, pointing to a post-holiday slowdown
- August 2026 is an exception: a summer month among the weakest, which suggests 2026 volume was lower overall (see the yearly averages below)
*/

-- Average monthly cases by year
SELECT 
    year,
    COUNT(DISTINCT year_month) AS months_present,
    SUM(retail_sales + warehouse_sales) AS total_cases_sold,
    ROUND(SUM(retail_sales + warehouse_sales) / COUNT(DISTINCT year_month), 2) AS avg_cases_per_month
FROM product_sales
GROUP BY year
/*
Result:
year    months_present    total_cases_sold    avg_cases_per_month
2017	7	              3066844.04	      438120.58
2018	2	              683554.21	          341777.11
2019	11	              4571804.45	      415618.59
2020	4	              1759226.00	      439806.50
2026	5	              1880606.34	      376121.27

- 2017 and 2020 have the highest monthly averages, though both are partly boosted by including summer months
- 2018's low average reflects seasonality, since it only includes January and February
- 2026 stands out: it includes June to September, normally peak months, yet its average is lower than every year except 2018, suggesting a real decline in volume compared with 2017-2020
*/

-- Average cases by calendar month, across all available years
SELECT 
    month,
    COUNT(DISTINCT year) AS years_with_data,
    ROUND(SUM(retail_sales + warehouse_sales) / COUNT(DISTINCT year), 2) AS avg_cases
FROM product_sales
GROUP BY month
ORDER BY avg_cases DESC;
/*
Result:
months    years_with_data    avg_cases
5	      1	                 484203.37
7	      4	                 448752.17
6	      3	                 447189.56
12	      1	                 444819.75
10	      2	                 422568.97
8	      3	                 422469.12
9	      4	                 408257.01
3	      2	                 406440.71
11	      3	                 402778.58
4	      1	                 385061.44
1	      3	                 354464.30
2	      2	                 340594.86

- This supports the seasonal pattern: May, July, and June have the highest averages, while January and February have the lowest
- Caveat: May, April, and December each rest on a single year of data, so their averages are less reliable than months backed by 3-4 years
*/

--------------------------------------------------------------------
-- Q4. Which suppliers account for the most cases sold?
--------------------------------------------------------------------

-- Note: the supplier column reflects the distributor, not necessarily the producer (see EDA section 4.4)

SELECT
    supplier,
    item_type,
    SUM(retail_sales + warehouse_sales) AS total_cases_sold,
    ROUND(100.0 * SUM(retail_sales + warehouse_sales) / SUM(SUM(retail_sales + warehouse_sales)) OVER (), 2) AS pct_of_cases_sold
FROM product_sales
GROUP BY supplier, item_type
ORDER BY total_cases_sold DESC
LIMIT 5;
/*
Result:
supplier                 item_type      total_cases_sold   pct_of_cases_sold
CROWN IMPORTS            BEER           2180412.27         18.23
ANHEUSER BUSCH INC       BEER           1757276.84         14.69
MILLER BREWING COMPANY   BEER           1739611.19	       14.54
HEINEKEN USA             BEER           1014481.43         8.48
E & J GALLO WINERY       WINE           459161.98          3.84

- The top 5 suppliers account for roughly 60% of all cases sold, out of 535 suppliers in total
- The top 4 are all beer suppliers, matching beer's dominance
- E & J Gallo is the only wine supplier in the top 5
*/

--------------------------------------------------------------------
-- Q5. How do retail sales, warehouse sales, and retail transfers compare across products and over time?
--------------------------------------------------------------------

-- Overall share of total case movement
SELECT 
    SUM(retail_sales) AS retail_cases,
    ROUND(100.0 * SUM(retail_sales) / SUM(retail_sales + retail_transfers + warehouse_sales), 2) AS retail_pct,
    SUM(retail_transfers) AS transfer_cases,
    ROUND(100.0 * SUM(retail_transfers) / SUM(retail_sales + retail_transfers + warehouse_sales), 2) AS transfer_pct,
    SUM(warehouse_sales) AS warehouse_cases,
    ROUND(100.0 * SUM(warehouse_sales) / SUM(retail_sales + retail_transfers + warehouse_sales), 2) AS warehouse_pct
FROM product_sales;
/*
Result:
measure            cases         pct
retail_sales       2505610.05	 17.34	
retail_transfers   2483891.01	 17.19	
warehouse_sales    9456424.99	 65.46

- Warehouse sales make up about 65% of all case movement
- Retail sales and transfers are almost equal, meaning stores sell close to what they receive 
*/

-- Across products (by item type)
SELECT 
    item_type,
    SUM(retail_sales) AS retail_cases,
    SUM(retail_transfers) AS transfer_cases,
    SUM(warehouse_sales) AS warehouse_cases,
    ROUND(100.0 * SUM(retail_sales) / NULLIF(SUM(retail_sales + retail_transfers + warehouse_sales), 0), 2) AS retail_pct,
    ROUND(100.0 * SUM(retail_transfers) / NULLIF(SUM(retail_sales + retail_transfers + warehouse_sales), 0), 2) AS transfer_pct,
    ROUND(100.0 * SUM(warehouse_sales) / NULLIF(SUM(retail_sales + retail_transfers + warehouse_sales), 0), 2) AS warehouse_pct
FROM product_sales
GROUP BY item_type
ORDER BY warehouse_cases DESC;
/*
Result:
item_type       retail_cases    transfer_cases    warehouse_cases   retail_pct    transfer_pct    warehouse_pct
BEER	        649040.13	    650942.66	      7745028.67	    7.18	      7.20	          85.63
WINE	        829955.54	    824159.87	      1362415.73	    27.51	      27.32	          45.16
LIQUOR	        971712.30	    971996.78	      172485.67	        45.92	      45.93	          8.15
KEGS	        0.00	        -1.00	          136676.00	        0.00	      0.00	          100.00
NON-ALCOHOL	    54677.59	    36792.78	      39818.92	        41.65	      28.02	          30.33
REF	            224.49	        -0.08	          0.00	            100.04	      -0.04	          0.00

- Beer and kegs are overwhelmingly warehouse-driven (85.63% and 100%), pointing to high demand most likely from bars and restaurants
- Liquor is the opposite, being retail-driven with only 8.15% from warehouse sales
- Wine is the most balanced between channels
- Non-alcohol is the only major type where retail sales clearly exceed transfers, suggesting stores sold down existing stock
- REF's percentages exceed 100% because of a small negative transfer value; with only 224 cases, it has no meaningful effect on the results
*/

-- Over time (share of case movement by year)
SELECT 
    year,
    COUNT(DISTINCT year_month) As month_present,
    ROUND(100.0 * SUM(retail_sales) / NULLIF(SUM(retail_sales + retail_transfers + warehouse_sales), 0), 2) AS retail_pct,
    ROUND(100.0 * SUM(retail_transfers) / NULLIF(SUM(retail_sales + retail_transfers + warehouse_sales), 0), 2) AS transfer_pct,
    ROUND(100.0 * SUM(warehouse_sales) / NULLIF(SUM(retail_sales + retail_transfers + warehouse_sales), 0), 2) AS warehouse_pct
FROM product_sales
GROUP BY year
ORDER BY year;
/*
Result:
year    month_present   retail_pct    transfer_pct    warehouse_pct
2017	7	            18.33	      18.00	          63.67
2018	2	            18.34	      18.29	          63.36
2019	11	            17.36	      17.23	          65.41
2020	4	            17.11	      16.37	          66.52
2026	5	            15.52	      16.11	          68.37

- Warehouse share has grown steadily, from 63.67% in 2017 to 68.37% in 2026, while retail share has declined from 18.33% to 15.52%
- This suggests a gradual shift in volume toward licensees and away from county retail stores
- Caveat: years with few months present may be affected by seasonality
*/

--------------------------------------------------------------------
-- KPIs
--------------------------------------------------------------------

-- Total products
SELECT COUNT(DISTINCT item_code) FROM product_sales;
-- Result: 43,570

-- Avg cases sold per month
SELECT 
    ROUND(SUM(retail_sales + warehouse_sales) / COUNT(DISTINCT year_month), 2) AS avg_cases_sold
FROM product_sales;
-- Result: 412,483.97

-- Retail vs warehouse share of cases sold
SELECT 
    SUM(retail_sales) AS retail_cases,
    ROUND(100.0 * SUM(retail_sales) / SUM(retail_sales + warehouse_sales), 2) AS retail_pct,
    SUM(warehouse_sales) AS warehouse_cases,
    ROUND(100.0 * SUM(warehouse_sales) / SUM(retail_sales + warehouse_sales), 2) AS warehouse_pct
FROM product_sales;
/*
Result:
measure          cases        pct
retail_sales     2505610.05	  20.95	
warehouse_sales  9456424.99	  79.05
*/

-- Retail sell-through rate
SELECT 
    ROUND(SUM(retail_sales) * 100.0/ NULLIF(SUM(retail_transfers), 0), 2) AS retail_sell_thru_rate
FROM product_sales;
-- Result: 100.87%

-- Top 10 products share of cases sold
WITH product_totals AS (
    SELECT 
        item_code, 
        SUM(retail_sales + warehouse_sales) AS cases_sold
    FROM product_sales
    GROUP BY item_code
)
SELECT 
    ROUND(100.0 * SUM(cases_sold) / (SELECT SUM(cases_sold) FROM product_totals), 2) AS top_10_share_pct
FROM (
    SELECT cases_sold
    FROM product_totals
    ORDER BY cases_sold DESC
    LIMIT 10
) t;
-- Result: 16.34% (10 out of 43,570 products)