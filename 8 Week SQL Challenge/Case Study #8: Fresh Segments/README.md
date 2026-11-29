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

### A. Data Exploration and Cleansing

<details>
  <summary>View Solution</summary><br>

  **1. Update the `fresh_segments.interest_metrics` table by modifying the `month_year` column to be a date data type with the start of the month**
- CAST `_month`, `_year` into the proper INT data types
- Use TO_DATE to convert `month_year` into a date with a 'MM/YYYY' format

```SQL
ALTER TABLE interest_metrics
ALTER COLUMN _month TYPE INTEGER USING _month::INT,
ALTER COLUMN _year TYPE INTEGER USING _year::INT,
ALTER COLUMN month_year TYPE DATE USING TO_DATE(month_year, 'MM/YY');
```

<img width="1100" height="158" alt="Screenshot 2026-11-28 at 8 51 09 PM" src="https://github.com/user-attachments/assets/56d57946-6ae3-4ba1-b6d2-84b5819dcd00" /><br>
*Not all outputs are shown, only the top 5 rows*

**2. What is count of records in the `fresh_segments.interest_metrics` for each `month_year` value sorted in chronological order (earliest to latest) with the null values appearing first?**
- Use COUNT() to count the number of rows and GROUP BY `month_years` to find the number for every unique date
- Add NULLS FIRST to ORDER BY to ensure NULL is at the top

```SQL
SELECT
    month_year,
    COUNT(*) AS monthly_count
FROM interest_metrics
GROUP BY month_year
ORDER BY month_year NULLS FIRST;
```

<img width="331" height="401" alt="Screenshot 2026-11-28 at 8 49 29 PM" src="https://github.com/user-attachments/assets/62e88e4c-dce6-4f7f-a03e-9ecb03708ca6" /><br>
- A majority of our data has a missing `month_year` since NULL has the largest count (1,194) than any dates.
- August 2019 has the second largest count of records with 1,149 while July 2018 has the lowest count of 729.
- There is a steady growth as seen in the table. In the beginning, from August to October 2018 numbers were ranging from the 700s and 600s, then peaked to the 900s and 1000s during November 2018 to April 2019, and eventually evened out to the 800s after May 2019 but seems to be picking up yet again in August 2019. 


**3. What do you think we should do with these null values in the `fresh_segments.interest_metrics`**
- Before determining our next step of action, we should explore the NULLS in our dataset. I decided to count the total of interest ids who has a NULL in `month_year` along with the percentage split.

```SQL
SELECT 
    COUNT(*) FILTER (WHERE month_year IS NULL) AS null_count,
    COUNT (*) AS total_count,
    ROUND(COUNT(*) FILTER (WHERE month_year IS NULL) * 100.0 / COUNT(*), 2) AS null_pct 
FROM interest_metrics;
```

<img width="431" height="65" alt="Screenshot 2026-11-28 at 8 48 32 PM" src="https://github.com/user-attachments/assets/46d234ae-473c-4496-97e2-51fe8f7f7fee" /><br>
- There is 1,194 rows where `month_year` is NULL, this takes up 8.37% of our dataset. We can remove these rows if we believe they don't provide any additional information.

**4. How many `interest_id` values exist in the `fresh_segments.interest_metrics` table but not in the `fresh_segments.interest_map` table? What about the other way around?**
- Use COUNT() to count the total of unique interest ids in both `interest_metrics` and `interest_maps` using a CROSS JOIN

```SQL
SELECT 
    COUNT(DISTINCT m.interest_id) AS metrics_count,
    COUNT(DISTINCT map.id) AS map_count
FROM interest_metrics m
CROSS JOIN interest_map map;
```

<img width="321" height="68" alt="4 1" src="https://github.com/user-attachments/assets/f1524981-2dfd-49fb-8cb5-e571bb9b9724" /><br>
- From this, we can see there are 7 ids in  `interest_map` that are not present in  `interest_metrics`. I wanted to further explore this and learn what were the 7 missing ids.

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
- It seems that a common theme that is overlooked in metrics but in maps such as video game interests along with wrestling, astronomy, Doctor Who fans, and Israel trip planning. It's possible that clicks were not documented for the missing ids or there is a lack of interest.


**5. Summarise the id values in the fresh_segments.interest_map by its total record count in this table**
- This question was a bit confusing as it was unclear what was the main objective. If I were to run a query that counts for every unique ids in maps, I assume that the count per unique id will be 1. So, I decided to check if my logical was correct by checking for any duplicates in `interest_map`.  

```SQL
SELECT 
    id,
    interest_name,
    COUNT(*)
FROM interest_map
GROUP BY id, interest_name
HAVING COUNT(*) > 1; 
```

- The query returned nothing, proving my logic right. Therefore, I decided to take one step further with my analysis and count the total for each id in `interest_metrics`.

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


**6. What sort of table join should we perform for our analysis and why? Check your logic by checking the rows where interest_id = 21246 in your joined output and include all columns from fresh_segments.interest_metrics and all columns from fresh_segments.interest_map except from the id column.**
- Use an INNER JOIN to match the rows metrics and map shares.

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


**7. Are there any records in your joined table where the month_year value is before the created_at value from the fresh_segments.interest_map table? Do you think these values are valid and why?**
- Use COUNT() to count the number of rows and filter results to return the count of those with `month_year` before `created_at`

```SQL
SELECT 
    COUNT(*)
FROM interest_map map
INNER JOIN interest_metrics m
    ON map.id = m.interest_id::INT
WHERE m.month_year < map.created_at;
```

<img width="137" height="70" alt="7" src="https://github.com/user-attachments/assets/1705e3b0-f2e7-43a4-bd29-ba3f4958f15f" /><br>
- There are 188 rows whose `month_year` is greater than `created_at`.
- To check if these values are valid, I checked if the month of `created_at` is the same as or later than the month of `month_year`. Recall, that `month_year` is set to the first of every month. 

<img width="500" height="158" alt="7 2" src="https://github.com/user-attachments/assets/2421ccde-91a1-4fbb-8c61-c4f3d172f53a" /><br>
*Not all outputs are shown, only the top 5 rows*
- Since `created_at` shares the same or later month as `month_year`, this means that the 188 rows are valid.

</details>

### B. Interest Analysis
**1. Which interests have been present in all month_year dates in our dataset?**
- Use COUNT() + DISTINCT to find the total count for every unique date in `month_year` and unique ids in `interest_id`

```SQL
SELECT 
    COUNT(DISTINCT month_year) AS month_year,
    COUNT(DISTINCT interest_id) AS interest_count
FROM interest_metrics;
```

<img width="332" height="66" alt="1" src="https://github.com/user-attachments/assets/af3fe184-e497-4cd9-97d3-c8dc62c6a2fb" /><br>
- There is a total of 14 unique dates in `month_year` and 1,202 unique interest ids.
  
- Create a CTE that counts every unique dates in `month_year` and filter results not to include NULL
- Then use this CTE to count every unique interest id and filter results so it returns the count of ids who has all the unique dates in `month_year`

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
- Only 480 unique ids contain all 14 dates.


**2. Using this same total_months measure - calculate the cumulative percentage of all records starting at 14 months - which total_months value passes the 90% cumulative percentage value?**
- Create a CTE that counts every unique dates in `month_year` and filter results not to include NULL
- Create another CTE that calculates the cumulative percentage by the sum of every unique id by the unique date over the grand total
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
- Interest ids who have 6 months or less have a cumulative percentage of 90% or higher. This means, after 6 months the remaining months only contain 10% of our data because it has the least history. Interest ids with this very little data are hard to trust since the number doesn't explain a real pattern or if it's merely an outlier.

**3. If we were to remove all interest_id values which are lower than the total_months value we found in the previous question - how many total data points would we be removing?**
- Create a CTE that filters results to keep only the interest ids with fewer than 6 months
- Use COUNT() to count all rows from the filtered CTE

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
- 400 data points will be removed.

**4. Does this decision make sense to remove these data points from a business perspective? Use an example where there are all 14 months present to a removed interest example for your arguments - think about what it means to have less months present from a segment perspective.**


**5. After removing these interests - how many unique interests are there for each month?**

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
- While the change isn't drastic and the pattern remains consistent, the only difference is that the dates with high count seems 100 shorter than before. Interestingly enough, NULL seems to be greatly affected by this drop as it was previously (in P1,Q2) 1,194 and now at whopping 1! While I did filter out any `month_year` with NULL, there is a single interest id who contains valuable insight.


## Key Takeaways
## Challenges
