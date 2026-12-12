
--==================================================================
-- WAREHOUSE AND RETAIL SALES:
-- 01. Import
-- Load the raw CSV into an all-text table
--==================================================================

-- Create a table to import the raw dataset

-- All columns are loaded as TEXT so that unexpected values (blanks, inconsistent formats, etc.) don't cause import to fail.
-- Data types will be changed accordingly during cleaning.

DROP TABLE IF EXISTS raw_sales;

CREATE TABLE raw_sales (
    year TEXT,
    month TEXT,
    supplier TEXT,
    item_code TEXT,
    item_description TEXT,
    item_type TEXT,
    retail_sales TEXT,
    retail_transfers TEXT,
    warehouse_sales TEXT
);

-- Copy the raw CSV to the table
COPY raw_sales FROM '/tmp/raw_sales.csv' WITH (FORMAT csv, HEADER true);

-- Preview the first 10 rows to confirm data loaded properly 
SELECT * FROM raw_sales
LIMIT 10;

-- Confirm the columns and rows match the source description
SELECT 
    (SELECT COUNT(*) 
     FROM INFORMATION_SCHEMA.COLUMNS
     WHERE table_schema = 'public' 
       AND table_name = 'raw_sales') AS column_count,
    (SELECT COUNT(*) 
     FROM raw_sales) AS row_count;
/*
Result:
- 9 columns & 364,038 rows
- Matches the source description
*/
