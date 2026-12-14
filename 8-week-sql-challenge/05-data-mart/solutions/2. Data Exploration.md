# 2. Data Exploration

**Q1. What day of the week is used for each `week_date` value?**
- Use DISTINCT to get each unique week from `week_date`
- Use TO_CHAR to turn the `week_date` into the week name

```SQL
SELECT
    DISTINCT (week_date) as dates,
    TO_CHAR(week_date, 'fmDay') AS week_name
FROM clean_weekly_sales
GROUP BY dates;
```

**Result**:

<img width="264" height="156" alt="1" src="https://github.com/user-attachments/assets/dcc648b5-1432-474f-986e-a05c9de55fe4" />

*Only showing the first 5 rows*

- Each `week_date` starts on a Monday.


**Q2. What range of week numbers are missing from the dataset?**
- Use MIN() to find the earliest date in `week_date` and use MAX() to find the maximum number of weeks
- Create a week bucket using INTERVAL '7 days' to get the beginning date and ending date of that missing week
- Filter results so it only returns missing weeks from `clean_weekly_sales`

```SQL
WITH date_bounds AS(
    SELECT
        MIN(week_date)::DATE AS min_date,
        MAX(week_number) AS max_week
    FROM clean_weekly_sales
),
bucketed AS(
    SELECT
        gs.week_number,
        (d.min_date + (gs.week_number - 1) * INTERVAL '7 days')::DATE AS week_start,
        (d.min_date + (gs.week_number * INTERVAL '7 days') - INTERVAL '1 day')::DATE AS week_end
    FROM date_bounds d
    CROSS JOIN LATERAL GENERATE_SERIES(1, max_week) AS gs(week_number)
)
SELECT
    b.week_number AS missing_week_number,
    b.week_start,
    b.week_end
FROM bucketed b
LEFT JOIN clean_weekly_sales c 
    ON b.week_number = c.week_number
WHERE c.week_number IS NULL
ORDER BY b.week_number;
```

**Result**:

<img width="490" height="155" alt="2" src="https://github.com/user-attachments/assets/12dfe14e-6e49-45d9-8e35-62e2ca6a0a33" />

*Only showing the first 5 out of 56 rows of missing week number*<br>

**Q3. How many total transactions were there for each year in the dataset?**
- Use COUNT() to count the number of transactions in `clean_weekly_sales` and GROUP BY year

```SQL
SELECT 
    calendar_number AS year,
    COUNT(transactions) AS transaction_count
FROM clean_weekly_sales
GROUP BY calendar_number
ORDER BY calendar_number;
```

**Result**:

<img width="315" height="116" alt="3" src="https://github.com/user-attachments/assets/28ffe45d-53cc-43f7-b55a-48eae2489906" /><br>
- 2020 has the highest transaction count of 5,711 compared to 2018 with the lowest count of 5,698.

**Q4. What is the total sales for each region for each month?**
- Use TO_CHAR() to get the month names
- SUM() sales and GROUP BY region and month names

```SQL
SELECT 
    TO_CHAR(week_date, 'MM - MONTH') AS month_name,
    region,
    SUM(sales) AS sales_count
FROM clean_weekly_sales
GROUP BY month_name, region
ORDER BY month_name, region;
```

**Result**:

<img width="416" height="203" alt="4" src="https://github.com/user-attachments/assets/c8a5518b-ad52-41de-b74c-70c6e4723426" /><br>

*Only showing the month of March*<br>


**Q5. What is the total count of transactions for each platform?**
- Use COUNT() to count the number of transactions in `clean_weekly_sales` and GROUP BY platform

```SQL
SELECT 
    platform,
    COUNT(transactions) AS transaction_count
FROM clean_weekly_sales
GROUP BY platform;
```

**Result**:

<img width="345" height="91" alt="5" src="https://github.com/user-attachments/assets/655113b1-83c6-42e1-963c-8fa9fd081c86" /><br>
- Retail has the highest transaction count of 8,568 compared to Shopify with 8,549.


**Q6. What is the percentage of sales for Retail vs Shopify for each month?**
- Turn `month_number` into the month names using TO_CHAR()
- SUM() the sales to get the total sales and use SUM() + CASE to add up the sales for both Retail and Shopify platforms 
- Individually divide both platforms from the total to get the percentage and use a NULLIF() to avoid zero division
- GROUP BY month

```SQL
WITH total_cte AS(
    SELECT
        month_number,
        TO_CHAR(TO_DATE(month_number::TEXT, 'MM'), 'FMMonth') AS month,
        SUM(CASE WHEN platform = 'Retail' THEN sales ELSE 0 END) AS retail_total,
        SUM(CASE WHEN platform = 'Shopify' THEN sales ELSE 0 END) AS shopify_total,
        SUM(sales) AS total
    FROM clean_weekly_sales
    GROUP BY month_number
)
SELECT
    month,
    ROUND((retail_total * 100.0/ NULLIF(total, 0)), 2) AS retail_pct,
    ROUND((shopify_total * 100.0/ NULLIF(total, 0)), 2) AS shopify_pct
FROM total_cte
ORDER BY month_number;
```

**Result**:

<img width="412" height="209" alt="6" src="https://github.com/user-attachments/assets/7d5f1c84-d7a8-4d3f-a02e-ca2a1a84d9b6" /><br>
- Retails holds a high percentage of sales that is about 97% across all months (March to September). This is significantly higher than Shopify sales which is only about 2% of sales across all months. 

**Q7. What is the percentage of sales by demographic for each year in the dataset?**
- Use SUM() + CASE to get the total sales for each demographic: families, couples and unknown
- Calculate the percentage for each demographic and GROUP BY year

```SQL
WITH total_cte AS(
	SELECT
		calendar_number,
		SUM(CASE WHEN demographic = 'Families' THEN sales ELSE 0 END) AS families_sales,
		SUM(CASE WHEN demographic = 'Couples' THEN sales ELSE 0 END) AS couples_sales,
		SUM(CASE WHEN demographic = 'unknown' THEN sales ELSE 0 END) AS unknown_sales,
		SUM(sales) AS total
	FROM clean_weekly_sales
	GROUP BY calendar_number
)
SELECT
	calendar_number AS year,
	ROUND((families_sales * 100.0/ NULLIF(total, 0)), 2) AS families_pct,
	ROUND((couples_sales * 100.0/ NULLIF(total, 0)), 2) AS couples_pct,
	ROUND((unknown_sales * 100.0/ NULLIF(total, 0)), 2) AS unknown_pct
FROM total_cte
ORDER BY calendar_number;
```

**Result**:

<img width="564" height="112" alt="7" src="https://github.com/user-attachments/assets/9063c7a2-e9af-440d-8506-bef9cf91d9b5" /><br>
- Families and couples have a steady growth over the years compared to unknown who experiences a slight decline. As seen, families in 2018 were 31.99% of sales which then jumped to 32.73% in 2020. Similarly, couples in 2018 were 26.38% of sales which then jumped to 28.72% in 2020. However, unknown declined from 41.63% of sales in 2018 to 38.55% in 2020. It's possible over the years, unknown has become identified and have shifted to either families or couples accordingly.

**Q8. Which `age_band` and `demographic` values contribute the most to Retail sales?**
- Filter results so it only returns for retail sales across `age_band`, `demographic` and `segment`
- Use a SUM(SUM(sales))OVER to get the grand total of sales across the grouped rows
- ORDER BY total percentage in descending order to get the highest percentage at the top and the lowest at the bottom

```SQL
WITH retail_cte AS(
    SELECT 
        segment,
        age_band,
        demographic,
        SUM(sales) AS total_sales,
        ROUND(SUM(sales) * 100 / SUM(SUM(sales))OVER(), 2) AS pct_of_total
    FROM clean_weekly_sales
    WHERE platform = 'Retail'
    GROUP BY age_band, demographic, segment
)
SELECT
    segment,
    age_band,
    demographic,
    pct_of_total
FROM retail_cte
ORDER BY pct_of_total DESC;
```

**Result**:

<img width="611" height="234" alt="8" src="https://github.com/user-attachments/assets/f3ad9529-b65a-4c2c-a5fc-30c409b8b2ed" /><br>
- Unknown leads with the highest percentage of 40.52% and the second highest being retirees with families (F3) of 16.73%. Young adults with families (F1) returned with the lowest percentage total of 4.47%.

**Q9. Can we use the `avg_transaction` column to find the average transaction size for each year for Retail vs Shopify? If not - how would you calculate it instead?**
- No, we can't because `avg_transaction` divides sales value from the transactions value. To find the transaction size, you will need to divide the sum of transaction from the transaction count. Hence, we will do the following to calculate for the transaction size.
  - Use SUM() to get the total value of transactions and divide it by the number of transactions using COUNT(), then use AVG() to average the transaction size
  - Use a subquery to filter results for retail
  - FULL JOIN and use another subquery to filter results for shopify

```SQL
WITH transaction_cte AS(
    SELECT
        platform,
        calendar_number AS year,
        SUM(transactions) AS transaction_total,
        COUNT(transactions) AS transaction_count
    FROM clean_weekly_sales
    GROUP BY platform, year
)
SELECT
    r.year,
    r.retail_avg_transaction_size,
    s.shopify_avg_transaction_size
FROM (
    SELECT
        year,
        ROUND(AVG(transaction_total/transaction_count),2) AS retail_avg_transaction_size
    FROM transaction_cte 
    WHERE platform = 'Retail'
    GROUP BY year
) AS r
FULL JOIN (
    SELECT
        year,
        ROUND(AVG(transaction_total/transaction_count),2) AS shopify_avg_transaction_size
    FROM transaction_cte 
    WHERE platform = 'Shopify'
    GROUP BY year
) AS s
    ON r.year = s.year;
```

**Result**:

<img width="652" height="114" alt="9" src="https://github.com/user-attachments/assets/5107cb4b-8b63-42e7-b2b6-44069c8e0bc9" /><br>
- The average Retail and Shopify transaction size steadily increases over the years. For instance, the average transaction size for Retail was 120,770 in 2018 then 130,698 in 2020. Similarly to Shopify, who had an average transaction size of 523 in 2018 and 889 in 2020. However as it's seen, Retail has a overwhelming demand than Shopify.
