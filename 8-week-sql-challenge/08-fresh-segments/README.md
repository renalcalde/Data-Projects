# 🍊 Case Study #8: Fresh Segments

<p align="center">
  <img src="png/fresh_segments.png" alt="Fresh Segments Poster" width="500"><br>
  <strong>Source:</strong> <a href="https://8weeksqlchallenge.com/case-study-8/">8 Week SQL Challenge: Case Study #8 - Fresh Segments </a>
</p>

## Table of Contents
- [Objective](#objective)
- [Entity Relationship Diagram](#entity-relationship-diagram)
- [Question & Solution](#question-and-solution)
- [Key Takeaways](#key-takeaways)
- [Challenges](#challenges)

## Objective
Fresh Segments is a digital marketing agency that helps other businesses analyse trends in online ad click behavior for their unique customer base. CEO Danny, needs help to analyse aggregated metrics for an example client and provide some high level insights about the customer list and their interests.

## Entity Relationship Diagram
There are 2 key datasets for this case study:
- `interest_metrics` : contains information about aggregated interest metrics for specific major client of Fresh Segments which makes up a large proportion of their customer base
- `interest_map` : maps relevant interest information
  
<p align="center">
<img src="png/entity_relationship_diagram.png" alt="Entity Relationship Diagram" width="800">
</p>

## Question and Solution

View the [full code](https://github.com/renalcalde/Data-Projects/blob/main/8%20Week%20SQL%20Challenge/Case%20Study%20%238%3A%20Fresh%20Segments/solutions/fresh_segments.sql)

### A. Data Exploration and Cleansing

<details>
  <summary>View Solution</summary><br>

**A1. Update the `fresh_segments.interest_metrics` table by modifying the `month_year` column to be a date data type with the start of the month**

  Use a CAST on `_month`, `_year` to convert the columns into proper INT data types and TO_DATE() to convert `month_year` into a date with a 'MM/YYYY' format.

  ```SQL
  ALTER TABLE interest_metrics
  ALTER COLUMN _month TYPE INTEGER USING _month::INT,
  ALTER COLUMN _year TYPE INTEGER USING _year::INT,
  ALTER COLUMN month_year TYPE DATE USING TO_DATE(month_year, 'MM/YY');
  ```

<img width="1100" height="158" alt="Screenshot 2026-11-28 at 8 51 09 PM" src="https://github.com/user-attachments/assets/56d57946-6ae3-4ba1-b6d2-84b5819dcd00" /><br>
*Not all outputs are shown, only the top 5 rows*


**A2. What is count of records in the `fresh_segments.interest_metrics` for each `month_year` value sorted in chronological order (earliest to latest) with the null values appearing first?**

Use COUNT() to count the number of rows and GROUP BY `month_year` to find the number for every unique month. Then add NULLS FIRST to ORDER BY to ensure NULL is at the top.

```SQL
SELECT
    month_year,
    COUNT(*) AS monthly_count
FROM interest_metrics
GROUP BY month_year
ORDER BY month_year NULLS FIRST;
```

<img width="331" height="401" alt="Screenshot 2026-11-28 at 8 49 29 PM" src="https://github.com/user-attachments/assets/62e88e4c-dce6-4f7f-a03e-9ecb03708ca6" /><br>
A majority of our data has a missing `month_year` since NULL has the largest count (1,194) than any months. Following this, August 2019 has the second largest count of records with 1,149 while July 2018 has the lowest count of 729. Overall, the table shows a steady growth. In the beginning, from August to October 2018 numbers were ranging in the 700s, then peaked to the 900s and 1000s during November 2018 to April 2019, and eventually evened out to the 800s after May 2019. But as seen in August 2019, the number is starting to pick up again. 


**A3. What do you think we should do with these null values in the `fresh_segments.interest_metrics`**

Before determining our next step of action, we should explore the NULLS in our dataset. I decided to count the total of ids who has a NULL in `month_year` along with the percentage split.

```SQL
SELECT 
    COUNT(*) FILTER (WHERE month_year IS NULL) AS null_count,
    COUNT (*) AS total_count,
    ROUND(COUNT(*) FILTER (WHERE month_year IS NULL) * 100.0 / COUNT(*), 2) AS null_pct 
FROM interest_metrics;
```

<img width="431" height="65" alt="Screenshot 2026-11-28 at 8 48 32 PM" src="https://github.com/user-attachments/assets/46d234ae-473c-4496-97e2-51fe8f7f7fee" /><br>
There is 1,194 rows where `month_year` is NULL, this takes up 8.37% of our dataset. We can remove these rows if we believe they don't provide any additional information.

**A4. How many `interest_id` values exist in the `fresh_segments.interest_metrics` table but not in the `fresh_segments.interest_map` table? What about the other way around?**

Use COUNT() to count the total of unique interest ids in both `interest_metrics` and `interest_maps` using a CROSS JOIN.

```SQL
SELECT 
    COUNT(DISTINCT m.interest_id) AS metrics_count,
    COUNT(DISTINCT map.id) AS map_count
FROM interest_metrics m
CROSS JOIN interest_map map;
```

<img width="321" height="68" alt="4 1" src="https://github.com/user-attachments/assets/f1524981-2dfd-49fb-8cb5-e571bb9b9724" /><br>
From this, we can see there are 7 ids in  `interest_map` but are not in  `interest_metrics`. I wanted to further explore this and learn what were the 7 missing ids.

```SQL
SELECT 
    map.id,
    map.interest_name,
    map.interest_summary
FROM interest_map map
LEFT JOIN interest_metrics m
    ON map.id = m.interest_id::INT
WHERE m.interest_id IS NULL;
```

<img width="710" height="210" alt="4 2" src="https://github.com/user-attachments/assets/ab3dcf93-0a7b-45ca-8abc-b34b6493d10f" /><br>
It seems that a common theme that is overlooked in metrics but in maps are video game interests along with wrestling, astronomy, Doctor Who fans, and Israel trip planning. It's possible that clicks were not documented for the missing ids or there is a lack of interest.


**A5. Summarise the `id` values in the `fresh_segments.interest_map` by its total record count in this table**

This question was a bit confusing as it was unclear what was the main objective. If I were to run a query that counts for every unique ids in maps, I assume that the count per unique id will be 1. So, I decided to check if my logical was correct by also checking for any duplicates in `interest_map`.  

```SQL
SELECT 
    id,
    interest_name,
    COUNT(*)
FROM interest_map
GROUP BY id, interest_name
HAVING COUNT(*) > 1; 
```

The query returned nothing, proving my logic right. Therefore, I decided to take one step further with my analysis and count the total for each id in `interest_metrics`.

```SQL
SELECT
    map.id,
    map.interest_name,
    COUNT(m.interest_id) AS record_count
FROM interest_map map
INNER JOIN interest_metrics m
    ON map.id = m.interest_id::INT
GROUP BY map.id, map.interest_name
ORDER BY record_count DESC;
```

<img width="587" height="156" alt="5" src="https://github.com/user-attachments/assets/7a24f614-2a15-4382-a069-f55ac9fc51ec" /><br>
*Not all outputs are shown, only the top 5 rows*


**A6. What sort of table join should we perform for our analysis and why? Check your logic by checking the rows where `interest_id = 21246` in your joined output and include all columns from `fresh_segments.interest_metrics` and all columns from `fresh_segments.interest_map` except from the id column.**

Use an INNER JOIN to match the rows between `interest_metrics` and `interest_map`.

```SQL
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
```

<img width="1830" height="277" alt="6 2" src="https://github.com/user-attachments/assets/14ebf1c0-a8ff-4618-87d4-2ff263de7afa" /><br>


**A7. Are there any records in your joined table where the `month_year` value is before the `created_at` value from the `fresh_segments.interest_map` table? Do you think these values are valid and why?**

Use COUNT() and filter results to return the count of those with `month_year` before `created_at`.

```SQL
SELECT 
    COUNT(*)
FROM interest_map map
INNER JOIN interest_metrics m
    ON map.id = m.interest_id::INT
WHERE m.month_year < map.created_at;
```

<img width="137" height="70" alt="7" src="https://github.com/user-attachments/assets/1705e3b0-f2e7-43a4-bd29-ba3f4958f15f" /><br>
There are 188 rows whose `month_year` is before `created_at`. Recall, that `month_year` is set to the first of every month. So to check if these values are valid, I checked if the month of `created_at` is the same or later than the month of `month_year`. 

<img width="500" height="158" alt="7 2" src="https://github.com/user-attachments/assets/2421ccde-91a1-4fbb-8c61-c4f3d172f53a" /><br>
*Not all outputs are shown, only the top 5 rows*

Since `created_at` shares the same or later month as `month_year`, this means that the 188 rows are valid.


</details>

### B. Interest Analysis

<details>
  <summary>View Solution</summary><br>

**B1. Which interests have been present in all `month_year` dates in our dataset?**

To understand our data, we should first count all unique months in `month_year` and every unique `interest_id`.

```SQL
SELECT 
    COUNT(DISTINCT month_year) AS month_year,
    COUNT(DISTINCT interest_id) AS interest_count
FROM interest_metrics;
```

<img width="332" height="66" alt="1" src="https://github.com/user-attachments/assets/af3fe184-e497-4cd9-97d3-c8dc62c6a2fb" /><br>
There is a total of 14 unique months and 1,202 unique interest ids. 

From this we can now create a filter that count every interest id that contains all 14 months. 

```SQL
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
```

<img width="348" height="62" alt="1 2" src="https://github.com/user-attachments/assets/aedb8279-fe1b-47b9-ab36-14996c58fdc3" /><br>
Only 480 unique ids contain all 14 months.


**B2. Using this same `total_months` measure - calculate the cumulative percentage of all records starting at 14 months - which `total_months` value passes the 90% cumulative percentage value?**

To calculate the cumulative percentage I would need to divide the cumulative frequency by the total frequency multiplied by 100. To do so, I did the following steps:

  - Create a CTE that counts every unique dates in `month_year` and filter results not to include NULL
  - Create another CTE that calculates the cumulative percentage by the sum of every unique id ordered by the unique month over the grand total
  - Filter results so only the months with a 90% or higher are returned

```SQL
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
```

<img width="349" height="185" alt="2" src="https://github.com/user-attachments/assets/7363c64d-7c18-4313-8576-96852cd5a133" /><br>
Interest ids with 6 months or less only takes up about 10% of our data. Because it has very little data this makes the ids harder to trust since their count doesn't explain a real pattern.


**B3. If we were to remove all `interest_id` values which are lower than the `total_months` value we found in the previous question - how many total data points would we be removing?**

Use COUNT() to count all the rows from a CTE that excludes results with interest ids that are fewer than 6 months.

```SQL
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
```

<img width="202" height="69" alt="3" src="https://github.com/user-attachments/assets/96257577-21d1-440c-bb7d-df6b866adf41" /><br>
400 data points will be removed.


**B4. Does this decision make sense to remove these data points from a business perspective? Use an example where there are all 14 months present to a removed `interest` example for your arguments - think about what it means to have less months present from a segment perspective.**

To understand how these values influence buisness perspective, I decided to pull two examples from the dataset. One that contains all 14 months and another that contains less than 6 months.

```SQL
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
```

<img width="1001" height="91" alt="4 2" src="https://github.com/user-attachments/assets/de29a310-bfc4-49fa-bc4b-c753f72d9fbc" /><br>
Nutrition Conscious Eaters contains all 14 months, demonstrating it's popularity and relevance to customers. Suggesting, customers are interested in taking care of themselves and their well-being. Compared to Big Box Shoppers which only contained a single month, which would need further investigation as it could have been an accidental click, a one-time trend and etc.

Therefore, to determine if these data points should be kept or removed, I decided to check how much of these values take up the dataset including how many interest ids contain less than 6 months, the grand total of interest id across the table and the percentage split.

```SQL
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
```

<img width="361" height="64" alt="4 1" src="https://github.com/user-attachments/assets/6233715c-a395-4dd3-8978-bd93eecab9f6" /><br>
There are 400 data points that contains less than 6 months out of 14,273 ids (including duplicates in `interest_metrics`) which is 2.80% of data. Because this percentage is small, we can remove the data since it doesn't add meaningful insight to our analysis, which also allowing us to focus on much stronger data.


**B5. After removing these interests - how many unique interests are there for each month?**

We will create a CTE that filters results with 6 months and higher, then GROUP BY every unique month.

```SQL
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
```

<img width="332" height="401" alt="5" src="https://github.com/user-attachments/assets/637fb8a6-3280-4725-96cd-7cb02de1463c" /><br>
While the change isn't drastic and the pattern remains consistent, the only difference is that the months with high count seems 100 shorter than before. Interestingly enough, NULL seems to be greatly affected by this removal as it was previously (in A2) 1,194 and dropped to 1. While I did filter out any `month_year` with NULL, there is a single interest id with a valuable insight.

  
</details>

### C. Segment Analysis

<details>
  <summary>View Solution</summary><br>

**C1. Using our filtered dataset by removing the interests with less than 6 months worth of data, which are the top 10 and bottom 10 interests which have the largest composition values in any `month_year`? Only use the maximum composition value for each interest but you must keep the corresponding `month_year`**

For this section, I decided to create table that filters out the ids with less than 6 months.

```SQL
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
```

After creating this table, we can now answer the question. 

To get the top 10 ids, use MAX() on `composition` to get the largest composition value and GROUP BY `month_year` and `interest_id`. Then ORDER BY the largest composition in descending order so that the highest values are at the top for each month and LIMIT to the top 10.

```SQL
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
```

<img width="682" height="282" alt="1 1" src="https://github.com/user-attachments/assets/2df9e9d7-3e83-4b36-baab-ff0110ca1afe" /><br>

Work Comes First Travelers takes up a majority of our list with a composition value ranging between 21 to 18.

To get the bottom 10 ids, simply switch the order from descending to ascending.

```SQL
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
```

<img width="643" height="279" alt="1 2" src="https://github.com/user-attachments/assets/7f3f5d66-cee5-42a7-88fc-7b163841feca" /><br>
While the interest varies, a majority of these ids share the same composition value between 1.51 and 1.53.


**C2. Which 5 interests had the lowest average `ranking` value?**

Use AVG() on `ranking` and GROUP BY `interest_id`, then ORDER BY the average ranking and LIMIT to the top 5.

```SQL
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
```

<img width="543" height="158" alt="2" src="https://github.com/user-attachments/assets/472d045b-c123-45af-b4ef-8b89526118ab" /><br>
It appears that clothing items have the lowest average ranking. 


**C3. Which 5 interests had the largest standard deviation in their `percentile_ranking` value?**

Because we are using a table that is a subset from a population (ids that only contains 6 months or higher versus all ids), we will use a sample standard deviation for our calculation.

```SQL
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
```

<img width="533" height="161" alt="3" src="https://github.com/user-attachments/assets/4b1f1fb4-7b2a-4a92-b179-5b2bc42d48bf" /><br>

Techies has the largest standard deviation of 30.18, meaning it has the highest variability and widest spread of values around its mean compared to all other groups.
                                                                                                                                
                                                                                                                            
**C4. For the 5 interests found in the previous question - what was minimum and maximum `percentile_ranking` values for each interest and its corresponding `year_month` value? Can you describe what is happening for these 5 interests?**

Use ROW_NUMBER() to assign unique row numbers to every `interest_id` based on both their minimum and maximum `percentile_ranking`. Then filter the results so it not only returns the minimum and maximum percentile ranking, but also the minimum and maximum months linked to those rankings.

```SQL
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
```

<img width="1020" height="160" alt="4" src="https://github.com/user-attachments/assets/9390e256-66ec-4bdb-ac77-23ef46f8323e" /><br>
This further shows why Techies has a large standard deviation of 30.18 since it's minimum value is 7.92 and maximum value is 86.69. 


**C5. How would you describe our customers in this segment based off their composition and ranking values? What sort of products or services should we show to these customers and what should we avoid?**

Using our previous query that looks at the top 10 based off their composition (C1), we can see that some repeat multiple times such as Work Comes First Travelers. To understand customers better, we'll explore every unique interest and their summary that appear in the top 10 based on composition.

```SQL
SELECT * FROM interest_map WHERE id IN (21057, 6284, 39, 77, 12133);
```

<img width="1790" height="164" alt="5" src="https://github.com/user-attachments/assets/005d4ece-fe69-4592-a172-39b2df1f69fd" /><br>
Interest ids with a high composition value seems to follow a trend of luxury items. Suggesting customers are more interested in luxury items and travel experiences.

We'll do the same for the top 5 with the lowest ranking values (C2).

```SQL
SELECT * FROM interest_map WHERE id IN (41548, 42203, 115, 171, 6206);
```

<img width="1790" height="164" alt="5" src="https://github.com/user-attachments/assets/9c3d04c9-36a5-4017-8f5a-80aab7432969" /><br>
Interest ids with low average ranking appears to follow a trend of clothing items, suggesting customers don't typical engage in apparel.

Therefore, it's recommended that we continue to show customers high luxury items and hotels for business or vacation trips while keeping clothings to customers at a minimum.

</details>

### D. Index Analysis

<details>
  <summary>View Solution</summary><br>

  The `index_value` is a measure which can be used to reverse calculate the average composition for Fresh Segments’ clients.

Average composition can be calculated by dividing the `composition` column by the `index_value` column rounded to 2 decimal places.

**D1. What is the top 10 interests by the average composition for each month?**

Calculate the average composition by diving the `composition` over the `index_value`. Create a CTE that uses ROW_NUMBER() to rank the average composition for every interest id within each month. Then ORDER BY in descending order so that the highest value is at the top and LIMIT to the top 10. 

```SQL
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
```

<img width="808" height="278" alt="1" src="https://github.com/user-attachments/assets/5eb2706a-9e87-4a58-9153-358afab8524d" /><br>
*Not all outputs are shown, only showing the top 10 for July 2018*


**D2. For all of these top 10 interests - which interest appears the most often?**

To find which interest ids appear the most often, add to the query from the pervious question (D1). Specifically, add COUNT() and GROUP BY interest id, then ORDER BY in descending order so that the most frequent interest ids are at the top.

```SQL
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
```

<img width="661" height="276" alt="2" src="https://github.com/user-attachments/assets/1afb1e72-3ac2-485f-b5dc-5fbbd3f00839" /><br>
*Not all outputs are shown, only showing the top 10 rows*

Luxury Bedding Shoppers, Alabama Trip Planners and Solar Energy Researchers are the most frequent ids in the top 10 with a high average composition, appearing with a total of 10 times.


**D3. What is the average of the average composition for the top 10 interests for each month?**

Use the same query as the previous question (D1), but simply add the AVG() function.

```SQL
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
```

<img width="842" height="276" alt="3" src="https://github.com/user-attachments/assets/d0124362-f5bc-4065-a88a-b2f1800dfd0e" /><br>
*Not all outputs are shown, only the top 10 for July 2018*


**D4. What is the 3 month rolling average of the max average composition value from September 2018 to August 2019 and include the previous top ranking interests in the same output shown below.**

First create a CTE that uses ROW_NUMBER() to rank the average composition for every interest id within each month. Then create another CTE that calculates the moving average. This is achieved by using an AVG()OVER(... ROWS BETWEEN 2 PRECEDING AND CURRENT ROW) on the average composition, extracting information from the last two rows. Use a LAG() on interest id and a CONCAT to string together the name of the interest and it's average composition from the a specific month. Filter results so that all the rows are between September 2018 and August 2019.

```SQL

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
```

<img width="1267" height="326" alt="4" src="https://github.com/user-attachments/assets/2cbb508e-4bcc-41c6-9257-3a7df830fbf9" /><br>


**D5. Provide a possible reason why the max average composition might change from month to month? Could it signal something is not quite right with the overall business model for Fresh Segments?**

It's possible that the max average composition changes from month to month due to seasonality and events. Interests tied to holidays, travel seasons, or events (like "Alabama Trip Planners" or "Solar Energy Researchers") rise and fall through the year, so a different interest can take the top spot each month.

</details>

## Key Takeaways
### Buisness Insights
- 1,194 rows (8.37%) have a NULL month_year, and 7 interest ids exist in interest_map but never appear in interest_metrics.
- 188 rows have a month_year earlier than created_at, but they are still valid. month_year is stored as the first of every month, and created_at falls in the same month or later.
- Only 480 of 1,202 interest ids appear in all 14 months.
- Interests with fewer than 6 months of data make up about 10% of interests but just 400 rows (2.80% of the data), so removing them costs very little. The remaining interests have enough history to give more trustworthy averages.
- Work Comes First Travelers and other luxury and travel interests dominate the highest composition values, at roughly 18 to 21, while clothing and apparel interests had the lowest average ranking values. Therefore, it's best to focus on luxury, travel, and hotel content.
- Techies is the most volatile interest. Its percentile ranking swung from 7.92 to 86.69, with a standard deviation of 30.18, so it is a poor fit for long-term campaigns. This suggests we should use steady interests for long-term strategy and treat volatile ones like Techies as short-term opportunities.
- Luxury Bedding Shoppers, Alabama Trip Planners, and Solar Energy Researchers were the most frequent interests in the monthly top 10 (10 times each), making them the most consistently strong interests.
- Keep monitoring the monthly top interest to see whether engagement is concentrating or spreading out.

### Technical Skills
- Used ROWS BETWEEN 2 PRECEDING AND CURRENT ROW to calculate a 3-month rolling average, which smooths out month-to-month swings in the top interest's composition.
- Compared STDDEV_SAMP vs STDDEV_POP. I used STDDEV_SAMP to measure how much each interest's percentile ranking varies across the months available, since each interest only has a sample of up to 14 months.

## Challenges
- Parts A and B were challenging because the questions were open-ended. Instead of following a set of instructions, I had to decide for myself how to handle the data. This wasn't technically difficult, but it required me to think carefully about what was best for producing quality analysis.
- Part D (Index Analysis) was technically challenging because I had to use ROW_NUMBER() to rank interest ids by average composition within each month.
