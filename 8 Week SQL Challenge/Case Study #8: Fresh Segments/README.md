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

## Key Takeaways
## Challenges
