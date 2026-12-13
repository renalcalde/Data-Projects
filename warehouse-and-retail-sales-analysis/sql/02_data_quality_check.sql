
--==================================================================
-- WAREHOUSE AND RETAIL SALES:
-- 02. Data Quality Check
-- Assess the dataset in raw_sales
--==================================================================

-- Whitespace (leading, trailing, internal) count
SELECT 
    (SELECT COUNT(*)
     FROM raw_sales r
     WHERE EXISTS (
         SELECT 1
         FROM jsonb_each_text(to_jsonb(r)) AS kv(key, value)
         WHERE value ~ '^\s|\s$'
     )) AS leading_trailing_cnt,

    (SELECT COUNT(*)
     FROM raw_sales r
     WHERE EXISTS (
         SELECT 1
         FROM jsonb_each_text(to_jsonb(r)) AS kv(key, value)
         WHERE value ~ '\S\s{2,}\S'
     )) AS internal_whitespace_cnt;
/*
Result:
- Leading & trailing whitespace: 0
- Internal whitespace: 7,762
*/

-- Internal whitespace count per column
SELECT 
    key AS column_name,
    COUNT(*) AS internal_whitespace_cnt
FROM raw_sales r,
     jsonb_each_text(to_jsonb(r)) AS kv(key, value)
WHERE value ~ '\S\s{2,}\S'
GROUP BY key
ORDER BY internal_whitespace_cnt DESC;
/*
Result:
- item_description: 7735
- supplier: 27

- These columns will be fixed in cleaning
*/

-- Empty string count
SELECT 
    COUNT(*) AS empty_str_cnt
FROM raw_sales r
WHERE EXISTS (
    SELECT 1
    FROM jsonb_each_text(to_jsonb(r)) AS kv(key, value)
    WHERE value = ''
);
-- Result: 0 empty strings

-- Duplicates count
SELECT COUNT(*) - COUNT(DISTINCT (year, month, supplier, item_code, item_description, item_type, retail_sales, retail_transfers, warehouse_sales)) AS duplicate_rows
FROM raw_sales;
-- Result: 0 duplicates

-- NULLs count
SELECT COUNT(*) AS nulls_cnt
FROM raw_sales r,
     jsonb_each(to_jsonb(r)) AS kv(key, value)
WHERE kv.value = 'null'::jsonb;
-- Result: 244 NULLs

-- NULLs count & total percentage for each column
SELECT 
    key AS column_name,
    COUNT(*) FILTER (WHERE value IS NULL) AS null_count,
    ROUND(100.0 * COUNT(*) FILTER (WHERE value IS NULL) / COUNT(*), 2) AS null_pct
FROM raw_sales r,
     jsonb_each_text(to_jsonb(r))
GROUP BY key
ORDER BY null_pct DESC;
/*
Results: 
- suppliers: 234 NULLs (0.06%)
- item_type: 1 NULLs (<0.01%)
- retail_sales: 9 NULLs (<0.01%)

- These columns will be fixed in cleaning
*/

-- Count non-numeric formats in measure columns (commas, parentheses, etc.)
SELECT 
    COUNT(*) FILTER (WHERE retail_sales !~ '^-?\d+(\.\d+)?$') AS retail_sales_cnt,
    COUNT(*) FILTER (WHERE retail_transfers !~ '^-?\d+(\.\d+)?$') AS retail_transfers_cnt,
    COUNT(*) FILTER (WHERE warehouse_sales !~ '^-?\d+(\.\d+)?$') AS warehouse_sales_cnt
FROM raw_sales;
/*
Result:
- retail_sales_cnt: 166	
- retail_transfers_cnt: 1077	
- warehouse_sales_cnt: 2255

- Values use commas as separators and accounting-style parentheses for negatives
- This will be fixed in cleaning
*/
