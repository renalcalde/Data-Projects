
/* 8 WEEK SQL CHALLENGE: Case Study #8 - Fresh Segments */

-- A. Data Exploration and Cleansing

-- A1
ALTER TABLE interest_metrics
ALTER COLUMN _month TYPE INTEGER USING _month::INT,
ALTER COLUMN _year TYPE INTEGER USING _year::INT,
ALTER COLUMN month_year TYPE DATE USING TO_DATE(month_year, 'MM/YY');

-- A2
SELECT
    month_year,
    COUNT(*) AS monthly_count
FROM interest_metrics
GROUP BY month_year
ORDER BY month_year NULLS FIRST;

-- A3
SELECT 
    COUNT(*) FILTER (WHERE month_year IS NULL) AS null_count,
    COUNT (*) AS total_count,
    ROUND(COUNT(*) FILTER (WHERE month_year IS NULL) * 100.0 / COUNT(*), 2) AS null_pct 
FROM interest_metrics;

-- A4
-- 1) count the total unique interest IDs for each table
SELECT 
    COUNT(DISTINCT m.interest_id) AS metrics_count,
    COUNT(DISTINCT map.id) AS map_count
FROM interest_metrics m
CROSS JOIN interest_map map;

-- 2) find all the ids present in map but are missing in metrics
SELECT 
    map.id,
    map.interest_name,
    map.interest_summary
FROM interest_map map
LEFT JOIN interest_metrics m
    ON map.id = m.interest_id::INT
WHERE m.interest_id IS NULL;

-- A5
-- 1) check for any duplicates
SELECT 
    id,
    interest_name,
    COUNT(*)
FROM interest_map
GROUP BY id, interest_name
HAVING COUNT(*) > 1; 

-- 2) count the total number for each id in metrics
SELECT
    map.id,
    map.interest_name,
    COUNT(m.interest_id) AS record_count
FROM interest_map map
INNER JOIN interest_metrics m
    ON map.id = m.interest_id::INT
GROUP BY map.id, map.interest_name
ORDER BY record_count DESC;

-- A6
SELECT 
    m._month,
    m._year,
    m.month_year,
    m.interest_id,
    map.interest_name,
    map.interest_summary,
    map.created_at, 
    map.last_modified,
    m.composition,
    m.index_value,
    m.ranking,
    m.percentile_ranking
FROM interest_map map
INNER JOIN interest_metrics m
    ON map.id = m.interest_id::INT
WHERE interest_id = '21246' AND m.month_year IS NOT NULL;

-- A7
-- 1) count the number of month_year before created_at
SELECT 
    COUNT(*)
FROM interest_map map
INNER JOIN interest_metrics m
    ON map.id = m.interest_id::INT
WHERE m.month_year < map.created_at;

-- 2) check if the values are valid
SELECT 
    map.id,
    map.created_at::DATE,
    m.month_year,
    map.created_at::DATE - m.month_year AS day_diff
FROM interest_map map
INNER JOIN interest_metrics m
    ON map.id = m.interest_id::INT
WHERE m.month_year < map.created_at;

-- B. Interest Analysis

-- B1
-- 1) check how many unique months and unique interest ids there are
SELECT 
    COUNT(DISTINCT month_year) AS month_year,
    COUNT(DISTINCT interest_id) AS interest_count
FROM interest_metrics;

-- 2) count the total of unique interest ids who has all unique months
WITH months_cte AS(
    SELECT 
        interest_id,
        COUNT(DISTINCT month_year) AS total_months
    FROM interest_metrics
    WHERE month_year IS NOT NULL
    GROUP BY interest_id
)
SELECT
    total_months,
    COUNT(DISTINCT interest_id) AS interest_count
FROM months_cte
WHERE total_months = 14
GROUP BY total_months;

-- B2
WITH months_cte AS(
    SELECT 
        interest_id,
        COUNT(DISTINCT month_year) AS total_months
    FROM interest_metrics
    WHERE month_year IS NOT NULL
    GROUP BY interest_id
),
cumlative_cte AS(
    SELECT
        total_months,
        ROUND(SUM(COUNT(DISTINCT interest_id))OVER(ORDER BY total_months DESC) * 100.0 / SUM(COUNT(DISTINCT interest_id))OVER(), 2) AS cumulative_pct
    FROM months_cte
    GROUP BY total_months
)
SELECT *
FROM cumlative_cte
WHERE cumulative_pct > 90

-- B3
WITH month_cte AS(
    SELECT 
        interest_id
    FROM interest_metrics
    WHERE interest_id IS NOT NULL
    GROUP BY interest_id
    HAVING COUNT(DISTINCT month_year) < 6
)   
SELECT
    COUNT(*) AS interest_count
FROM interest_metrics
WHERE interest_id IN (SELECT interest_id FROM month_cte);

-- B4
-- 1) compare interest ids who has all `month_year` and who has less than 6 of `month_year`
(
SELECT 
    '14 months' AS category,
    m.interest_id,
    map.interest_name,
    map.interest_summary,
    COUNT(DISTINCT m.month_year) AS total_months
FROM interest_metrics m
INNER JOIN interest_map map
    ON m.interest_id::INT = map.id
GROUP BY m.interest_id, map.interest_name, map.interest_summary
HAVING COUNT(DISTINCT month_year) = 14
LIMIT 1
)

UNION ALL

(
SELECT 
    'less than 6 months' AS category,
    m.interest_id,
    map.interest_name,
    map.interest_summary,
    COUNT(DISTINCT m.month_year) AS total_months
FROM interest_metrics m
INNER JOIN interest_map map
    ON m.interest_id::INT = map.id
GROUP BY m.interest_id, map.interest_name, map.interest_summary
HAVING COUNT(DISTINCT month_year) < 6
LIMIT 1
);

-- 2) find the percentage split of `month_year` that are less than 6 
WITH month_cte AS(
    SELECT 
        interest_id
    FROM interest_metrics
    WHERE interest_id IS NOT NULL
    GROUP BY interest_id
    HAVING COUNT(DISTINCT month_year) < 6
)
SELECT
    COUNT(CASE WHEN interest_id IN (SELECT interest_id FROM month_cte) THEN 1 END) AS id_count,
    COUNT(*) AS total_id,
    ROUND(COUNT(CASE WHEN interest_id IN (SELECT interest_id FROM month_cte) THEN 1 END) * 100.0 / (SELECT COUNT(*) FROM interest_metrics), 2) AS pct
FROM interest_metrics;

-- B5
WITH month_cte AS(
    SELECT 
        interest_id
    FROM interest_metrics
    WHERE interest_id IS NOT NULL
    GROUP BY interest_id
    HAVING COUNT(DISTINCT month_year) >= 6 
)   
SELECT
    month_year,
    COUNT(*) AS interest_count
FROM interest_metrics
WHERE interest_id IN (SELECT interest_id FROM month_cte)
GROUP BY month_year
ORDER BY month_year NULLS FIRST;

-- C. Segment Analysis

-- C1
-- 1) create a temp table that removes all interests with less than 6 months worth of data
DROP TABLE IF EXISTS temp_metrics;

CREATE TABLE temp_metrics AS 
WITH month_cte AS(
    SELECT 
        interest_id
    FROM interest_metrics
    WHERE interest_id IS NOT NULL
    GROUP BY interest_id
    HAVING COUNT(DISTINCT month_year) >= 6 
)   
SELECT *
FROM interest_metrics
WHERE interest_id IN (SELECT interest_id FROM month_cte);

-- 2) find the top 10 interests
SELECT 
    m.month_year,
    m.interest_id,
    map.interest_name,
    MAX(m.composition) AS max_comp
FROM temp_metrics m
INNER JOIN interest_map map
    ON m.interest_id::INT = map.id
GROUP BY month_year, interest_id, map.interest_name
ORDER BY max_comp DESC
LIMIT 10;

-- 3) find the bottom 10 interests
SELECT 
    m.month_year,
    m.interest_id,
    map.interest_name,
    MAX(m.composition) AS max_comp
FROM temp_metrics m
INNER JOIN interest_map map
    ON m.interest_id::INT = map.id
GROUP BY month_year, interest_id, map.interest_name
ORDER BY max_comp 
LIMIT 10;

-- C2
SELECT 
    m.interest_id,
    map.interest_name,
    ROUND(AVG(m.ranking), 2) AS avg_ranking
FROM temp_metrics m
INNER JOIN interest_map map
    ON m.interest_id::INT = map.id
GROUP BY interest_id, map.interest_name
ORDER BY avg_ranking  
LIMIT 5;

-- C3
SELECT 
    m.interest_id,
    map.interest_name,
    ROUND(STDDEV_SAMP(percentile_ranking)::NUMERIC, 2) AS sd
FROM temp_metrics m
INNER JOIN interest_map map
    ON m.interest_id::INT = map.id
GROUP BY interest_id, map.interest_name
ORDER BY sd DESC
LIMIT 5;

-- C4
WITH cte AS(
    SELECT 
        m.interest_id,
        map.interest_name,
        m.month_year,
        m.percentile_ranking,
        ROW_NUMBER()OVER(PARTITION BY interest_id ORDER BY percentile_ranking) AS min_val,
        ROW_NUMBER()OVER(PARTITION BY interest_id ORDER BY percentile_ranking DESC) AS max_val,
        STDDEV_SAMP(m.percentile_ranking)OVER(PARTITION BY interest_id) AS sd
    FROM temp_metrics m
    INNER JOIN interest_map map
        ON m.interest_id::INT = map.id
    GROUP BY m.interest_id, map.interest_name, m.percentile_ranking, m.month_year, m.percentile_ranking
)
SELECT
    interest_id,
    interest_name,
    MAX(percentile_ranking) FILTER (WHERE min_val = 1) AS min_val,
    MAX(month_year) FILTER (WHERE min_val = 1) AS min_month,
    MAX(percentile_ranking) FILTER (WHERE max_val = 1) AS max_val,
    MAX(month_year) FILTER (WHERE max_val = 1) AS max_month,
    ROUND(MAX(sd)::NUMERIC, 2) as sd
FROM cte
GROUP BY interest_id, interest_name
ORDER BY sd DESC
LIMIT 5;

-- C5
-- 1) learn more about the highest repeating interests in the top 10 by composition
SELECT * FROM interest_map WHERE id IN (21057, 6284, 39, 77, 12133);

-- 2) learn more about the top 5 with low avg rankings
SELECT * FROM interest_map WHERE id IN (41548, 42203, 115, 171, 6206);

-- D. Index Analysis

-- D1

WITH rank_cte AS(
    SELECT 
        m.month_year,
        m.interest_id,
        map.interest_name,
        SUM(m.composition / m.index_value) AS avg_comp,
        ROW_NUMBER()OVER(PARTITION BY m.month_year ORDER BY SUM(m.composition / m.index_value) DESC) AS rn
    FROM interest_metrics m
    INNER JOIN interest_map map
        ON m.interest_id::INT = map.id
    GROUP BY m.month_year, m.interest_id, map.interest_name
)
SELECT 
    month_year,
    interest_id,
    interest_name,
    ROUND(avg_comp::NUMERIC, 2) AS avg_comp
FROM rank_cte
WHERE rn <= 10;

-- D2
WITH rank_cte AS(
    SELECT 
        m.month_year,
        m.interest_id,
        map.interest_name,
        SUM(m.composition / m.index_value) AS avg_comp,
        ROW_NUMBER()OVER(PARTITION BY m.month_year ORDER BY SUM(m.composition / m.index_value) DESC) AS rn
    FROM interest_metrics m
    INNER JOIN interest_map map
        ON m.interest_id::INT = map.id
    GROUP BY m.month_year, m.interest_id, map.interest_name
),
list_cte AS(
    SELECT 
        month_year,
        interest_id,
        interest_name,
        ROUND(avg_comp::NUMERIC, 2) AS avg_comp
    FROM rank_cte
    WHERE rn <= 10
)
SELECT 
    lc.interest_id,
    map.interest_name,
    COUNT(*) AS total
FROM list_cte lc
INNER JOIN interest_map map
    ON map.id = lc.interest_id::NUMERIC
GROUP BY lc.interest_id, map.interest_name
ORDER BY total DESC;

-- D3
WITH rank_cte AS(
    SELECT 
        m.month_year,
        m.interest_id,
        map.interest_name,
        SUM(m.composition / m.index_value) AS avg_comp,
        ROW_NUMBER()OVER(PARTITION BY m.month_year ORDER BY SUM(m.composition / m.index_value) DESC) AS rn
    FROM interest_metrics m
    INNER JOIN interest_map map
        ON m.interest_id::INT = map.id
    GROUP BY m.month_year, m.interest_id, map.interest_name
)
SELECT 
    month_year,
    interest_id,
    interest_name,
    ROUND(AVG((avg_comp::NUMERIC)), 2) AS avg_avg_comp
FROM rank_cte
WHERE rn <= 10
GROUP BY month_year, interest_id, interest_name
ORDER BY month_year, avg_avg_comp DESC;

-- D4
WITH rank_cte AS(
    SELECT 
        m.month_year,
        map.interest_name,
        ROUND(SUM(m.composition / m.index_value)::NUMERIC, 2) AS avg_comp,
        ROW_NUMBER()OVER(PARTITION BY m.month_year ORDER BY SUM(m.composition / m.index_value) DESC) AS rn
    FROM interest_metrics m
    INNER JOIN interest_map map
        ON m.interest_id::INT = map.id
    GROUP BY m.month_year, map.interest_name
),
month_cte AS(
    SELECT 
        month_year,
        interest_name,
        avg_comp AS max_index_composition,
        ROUND(AVG(avg_comp)OVER(ORDER BY month_year ROWS BETWEEN 2 PRECEDING AND CURRENT ROW), 2) AS "3_month_moving_avg",
        LAG(interest_name, 1)OVER(ORDER BY month_year) || ': ' || LAG(avg_comp, 1)OVER(ORDER BY month_year) AS "1_month_ago",
        LAG(interest_name, 2)OVER(ORDER BY month_year) || ': ' || LAG(avg_comp, 2)OVER(ORDER BY month_year) AS "2_month_ago"
    FROM rank_cte
    WHERE rn = 1
)
SELECT * FROM month_cte WHERE month_year BETWEEN '2018-09-01' AND '2019-08-01';

-- D5