
--==================================================================
-- WAREHOUSE AND RETAIL SALES:
-- 04. Exploratory Data Analysis (EDA) 
-- Inspect the data's structure and scope it to products for analysis
--==================================================================

--------------------------------------------------------------------
-- Summary statistics
--------------------------------------------------------------------

-- Check counts, min/max, mean, median, standard deviation, and quantiles
SELECT
    measure,
    COUNT(value) AS cnt,
    ROUND(AVG(value), 2) AS mean,
    MIN(value) AS min,
    MAX(value) AS max,
    ROUND(STDDEV_SAMP(value), 2) AS sd,
    PERCENTILE_CONT(0.25) WITHIN GROUP (ORDER BY value) AS q1,
    PERCENTILE_CONT(0.50) WITHIN GROUP (ORDER BY value) AS median,
    PERCENTILE_CONT(0.75) WITHIN GROUP (ORDER BY value) AS q3
FROM clean_sales
CROSS JOIN LATERAL (VALUES
    ('retail_sales', retail_sales),
    ('retail_transfers', retail_transfers),
    ('warehouse_sales', warehouse_sales)
) AS v(measure, value)
GROUP BY measure;
/*
Result:
measures            cnt      mean    min        max         sd        q1   median   q3         
retail_sales	    364029	 6.89	 -6.49	    2923.00	    31.30	  0	   0.25	    3.28
retail_transfers	364029	 6.86	 -56.50	    1990.83	    29.85	  0	   0	    3
warehouse_sales	    364029	 25.54	 -7800.00	18317.00	248.07	  0	   1	    5

-- warehouse_sales has an extreme min (-7,800.00) and max (18,317.00) compared to the other two measures, so I investigated both further
*/

-- Investigate the minimum
SELECT * FROM clean_sales WHERE warehouse_sales = -7800.00;
-- Result: -7,800.00 is caused by iStore training overview, which isn't a product and is likely a store adjusment

-- Investigate the maximum
SELECT * FROM clean_sales WHERE warehouse_sales = 18317.00;
-- Result: 18,317.00 is caused by a high purchase of a beer item, thus a valid purchase

--------------------------------------------------------------------
-- Defining the analysis scope
--------------------------------------------------------------------

-- The minimum came from item_type = 'REF' so I decided to explore this item_type column further
SELECT item_code, item_description, COUNT(*)
FROM clean_sales
WHERE item_type = 'REF'
GROUP BY item_code, item_description;
/*
Result:
- REF is mixed with non-products (adjustments and credits) and products (store specials), so non-products would need to be filtered out
- I decided to check the rest of the item types 
*/

-- Explore DUNNAGE
SELECT item_code, item_description, COUNT(*)
FROM clean_sales
WHERE item_type = 'DUNNAGE'
GROUP BY item_code, item_description;
-- Result: DUNNAGE contains non-products and appears to be returnable packaging and deposit containers, so this would need to be filtred out

-- Explore STR_SUPPLIES
SELECT item_code, item_description, COUNT(*)
FROM clean_sales
WHERE item_type = 'STR_SUPPLIES'
GROUP BY item_code, item_description;
/*
Result: 
- STR_SUPPLIES contains non-products and appears to be store supplies, so this would also need to be filtred out
- Corkscrew and wine aerator-in bottle appears in both STR_SUPPLIES and REF
*/

/*
Create a new table containing only products being sold
- DUNNAGE and STR_SUPPLIES are excluded entirely
- REF is kept, minus its non-product item codes:
    - BC: Beer Credit
    - WC: Wine Credit
    - 600: istore training overview
    - 112: Corkscrew
    - 140: Wine aerator-in bottle
*/

DROP TABLE IF EXISTS product_sales;

CREATE TABLE product_sales AS
SELECT * FROM clean_sales 
WHERE item_type IN ('BEER', 'KEGS', 'LIQUOR', 'NON-ALCOHOL', 'WINE', 'REF') AND 
      item_code NOT IN ('BC', 'WC', '600', '112', '140');

-- From here on, I will only explore product_sales

-- Rerun summary statistics on product_sales
SELECT
    measure,
    COUNT(value) AS cnt,
    ROUND(AVG(value), 2) AS mean,
    MIN(value) AS min,
    MAX(value) AS max,
    ROUND(STDDEV_SAMP(value), 2) AS sd,
    PERCENTILE_CONT(0.25) WITHIN GROUP (ORDER BY value) AS q1,
    PERCENTILE_CONT(0.50) WITHIN GROUP (ORDER BY value) AS median,
    PERCENTILE_CONT(0.75) WITHIN GROUP (ORDER BY value) AS q3
FROM product_sales
CROSS JOIN LATERAL (VALUES
    ('retail_sales', retail_sales),
    ('retail_transfers', retail_transfers),
    ('warehouse_sales', warehouse_sales)
) AS v(measure, value)
GROUP BY measure;
/*
Result:
measures            cnt      mean    min        max         sd        q1   median   q3   
retail_sales	    363310	 6.90	 -6.49	    2923.00	    31.32	  0	   0.25	    3.28
retail_transfers	363310	 6.84	 -56.50	    1990.83	    29.81	  0	   0	    3
warehouse_sales	    363310	 26.03	 -229.33	18317.00	245.43	  0	   1	    5

- Filtering removed 719 rows (364,029 -> 363,310)
- The warehouse_sales minimum rose from -7,800.00 to -229.33, while the retail measures were barely affected, confirming the extreme values came from non-product entries
*/

--------------------------------------------------------------------
-- Data coverage
--------------------------------------------------------------------

-- Find the earliest and latest dates
SELECT 
    MIN(year_month) AS earliest_date,
    MAX(year_month) AS latest_date
FROM product_sales;
/*
Result:
- earliest_date: 2017-06-01 (June 2017)
- latest_date: 2026-11-01 (Nov 2026)
*/

-- Check if all months are present in each year
SELECT
    year,
    COUNT(*) AS months_present,
    STRING_AGG(TO_CHAR(year_month, 'Mon'), ', ' ORDER BY year_month) AS months
FROM (SELECT DISTINCT year, year_month FROM product_sales) t
GROUP BY year
ORDER BY year;
/*
Result:
- 2017: 7 months (Jun to Dec)
- 2018: 2 months (Jan to Feb)
- 2019: 11 months (Jan to Nov)
- 2020: 4 months (Jan, Mar, Jul, Sep)
- 2026: 5 months (Jun to Sep, Nov)

- 2021 to 2025 are missing and several years are incomplete
- Because of this, years are compared using average volume per month rather than yearly totals
- Caveat: averages for years with few months can be skewed by seasonality
*/ 

--------------------------------------------------------------------
-- Suppliers, products and item types
--------------------------------------------------------------------

-- Distinct count of suppliers, item_code, and item_type
SELECT 
    COUNT(DISTINCT supplier) AS supplier,
    COUNT(DISTINCT item_code) AS item_code,
    COUNT(DISTINCT item_type) AS item_type
FROM product_sales;
/*
Result:
- supplier: 544
- item_code: 43,571  
- item_type: 6
*/

-- Before continuing on, I wanted to check if there were any supplier names that referred to the same company but are written differently  

-- Find supplier names that share the same core name
WITH normalized AS (
    SELECT DISTINCT
        supplier,
        TRIM(
            REGEXP_REPLACE(
                REGEXP_REPLACE(
                    REGEXP_REPLACE(
                        REGEXP_REPLACE(supplier, ' DBA .*$', ''),           
                    '[.,]', '', 'g'),                                       
                '\m(INC|LLC|CO|CORP|CORPORATION|LTD|COMPANY|LP)\M', '', 'g'),
            '\s+', ' ', 'g')                                              
        ) AS core_name
    FROM product_sales
)
SELECT 
    core_name,
    COUNT(*) AS name_variants,
    STRING_AGG(supplier, ' | ' ORDER BY supplier) AS suppliers
FROM normalized
GROUP BY core_name
HAVING COUNT(*) > 1
ORDER BY name_variants DESC;
-- Result: There are 8 core names with 2 varations for each

-- Before combining, I wanted to checked if the name change reflected change over time or inconsistent data entry

-- First and last appearance of each supplier name variant
WITH normalized AS (
    SELECT
        supplier,
        year_month,
        TRIM(
            REGEXP_REPLACE(
                REGEXP_REPLACE(
                    REGEXP_REPLACE(
                        REGEXP_REPLACE(supplier, ' DBA .*$', ''),
                    '[.,]', '', 'g'),
                '\m(INC|LLC|CO|CORP|CORPORATION|LTD|COMPANY|LP)\M', '', 'g'),
            '\s+', ' ', 'g')
        ) AS core_name
    FROM product_sales
),
variants AS (
    SELECT core_name
    FROM normalized
    GROUP BY core_name
    HAVING COUNT(DISTINCT supplier) > 1
)
SELECT 
    n.core_name,
    n.supplier,
    MIN(n.year_month) AS first_seen,
    MAX(n.year_month) AS last_seen,
    COUNT(*) AS rows
FROM normalized n
JOIN variants v ON n.core_name = v.core_name
GROUP BY n.core_name, n.supplier
ORDER BY n.core_name, first_seen;
/*
Result:
- 7 out of 8 names reflected a change over time, while 1 name showed inconsistent data entry
- Classic Wine Imports used both names over the same period, indicating inconsistent data entry
- In both cases the names refer to the same company, so they were merged
*/

-- Combine supplier names to the most recent name
UPDATE product_sales
SET supplier = CASE supplier
    WHEN 'BOORDY VINEYARDS' THEN 'BOORDY VINEYARDS INC'
    WHEN 'CARROLL CREEK WHISKEY LLC' THEN 'CARROLL CREEK WHISKEY LLC DBA TENTH'
    WHEN 'CLASSIC WINE IMPORTS INC' THEN 'CLASSIC WINE IMPORTS INC DBA VISION WINE'
    WHEN 'DOGFISH HEAD CRAFT BREWERY' THEN 'DOGFISH HEAD CRAFT BREWERY LLC'
    WHEN 'RED INK IMPORTS' THEN 'RED INK IMPORTS LLC'
    WHEN 'SANTA MARGHERITA USA INC' THEN 'SANTA MARGHERITA USA INC DBA HERITA USA'
    WHEN 'SLIGO MILL BREWING LLC' THEN 'SLIGO MILL BREWING COMPANY'
    WHEN 'USA WINE IMPORTS' THEN 'USA WINE IMPORTS INC'
    ELSE supplier
END;

-- While scanning supplier names, I noticed some were set to 'DEFAULT'
-- I decided to change 'DEFAULT' into 'UNKNOWN' as both are placeholder names
UPDATE product_sales
SET supplier = 'UNKNOWN'
WHERE supplier = 'DEFAULT';

-- Check the updated distinct count
SELECT 
    COUNT(DISTINCT supplier) AS supplier,
    COUNT(DISTINCT item_code) AS item_code,
    COUNT(DISTINCT item_type) AS item_type
FROM product_sales;
/*
Result:
- supplier: 535 (8 variants merged + DEFAULT merged into UNKNOWN)
- item_code: 43,571  
- item_type: 6
*/

-- Check whether item codes appear under more than one supplier
SELECT 
    COUNT(*) AS item_codes_with_multiple_suppliers
FROM (
    SELECT item_code
    FROM product_sales
    GROUP BY item_code
    HAVING COUNT(DISTINCT supplier) > 1
) t;
/*
Result:
- 5,104 item codes share multiple suppliers
- Possible explanation for this is products changing distributors over time rather than suppliers being duplicated
- This means the supplier column reflects the distributor, so name variants were identified by normalizing supplier names instead
*/