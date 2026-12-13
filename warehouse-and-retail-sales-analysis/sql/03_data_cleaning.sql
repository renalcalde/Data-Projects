
--==================================================================
-- WAREHOUSE AND RETAIL SALES:
-- 03. Data Cleaning
-- Clean the data by standardizing values, handling nulls and duplicates, and setting data types
--==================================================================

-- Create a new table for the clean dataset

DROP TABLE IF EXISTS clean_sales;

CREATE TABLE clean_sales AS
SELECT
    year::INT AS year,
    month::INT AS month,
    MAKE_DATE(year::INT, month::INT, 1) AS year_month,
    REGEXP_REPLACE(UPPER(supplier), '\s+', ' ', 'g') AS supplier,
    item_code::VARCHAR AS item_code,
    REGEXP_REPLACE(UPPER(item_description), '\s+', ' ', 'g') AS item_description,
    UPPER(item_type) AS item_type,
    REGEXP_REPLACE(REGEXP_REPLACE(retail_sales, '^\((.*)\)$', '-\1'), ',', '', 'g')::NUMERIC AS retail_sales,
    REGEXP_REPLACE(REGEXP_REPLACE(retail_transfers, '^\((.*)\)$', '-\1'), ',', '', 'g')::NUMERIC AS retail_transfers,
    REGEXP_REPLACE(REGEXP_REPLACE(warehouse_sales, '^\((.*)\)$', '-\1'), ',', '', 'g')::NUMERIC AS warehouse_sales
FROM raw_sales;

-- Check if any whitespace still exist in the clean dataset
SELECT 
    (SELECT COUNT(*)
     FROM clean_sales c
     WHERE EXISTS (
         SELECT 1
         FROM jsonb_each_text(to_jsonb(c)) AS kv(key, value)
         WHERE value ~ '^\s|\s$'
     )) AS leading_trailing_cnt,

    (SELECT COUNT(*)
     FROM clean_sales c
     WHERE EXISTS (
         SELECT 1
         FROM jsonb_each_text(to_jsonb(c)) AS kv(key, value)
         WHERE value ~ '\S\s{2,}\S'
     )) AS internal_whitespace_cnt;
-- Result: 0 whitespace

--------------------------------------------------------------------
-- Handle all the NULLs
--------------------------------------------------------------------

-- Change NULL item_type 
-- After a quick google search, the item_type for this product is a wine
UPDATE clean_sales
SET item_type = 'WINE'
WHERE item_code = '347939' AND item_type IS NULL;

-- Drop NULL retail_sales
-- Removes RMS items and coupons since they no influence over sales
DELETE FROM clean_sales
WHERE retail_sales IS NULL;

-- Change NULL supplier to 'UNKNOWN'
UPDATE clean_sales
SET supplier = 'UNKNOWN'
WHERE supplier IS NULL;

-- Check if everything works and if any NULLs still exist in the clean dataset
SELECT COUNT(*) AS nulls_cnt
FROM clean_sales c,
     jsonb_each(to_jsonb(c)) AS kv(key, value)
WHERE kv.value = 'null'::jsonb;
-- Result: 0 nulls