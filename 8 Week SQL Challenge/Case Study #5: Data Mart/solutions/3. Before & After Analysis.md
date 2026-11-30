# 3. Before & After Analysis

This technique is usually used when we inspect an important event and want to inspect the impact before and after a certain point in time.

Taking the `week_date` value of `2020-06-15` as the baseline week where the Data Mart sustainable packaging changes came into effect.

We would include all `week_date` values for `2020-06-15` as the start of the period after the change and the previous `week_date` values would be before

Using this analysis approach - answer the following questions:

**Q1. What is the total sales for the 4 weeks before and after `2020-06-15`? What is the growth or reduction rate in actual values and percentage of sales?**

- Calculate the total sales using SUM()
- Use SUM() + CASE to get the total sales 4 weeks before the baseline date. Use BETWEEN the earliest 4 weeks from '2020-06-15' AND a day before '2020-06-15'
- Use another SUM() + CASE to get the total sales 4 weeks after the baseline date. Use BETWEEN '2020-06-15' and the latest 4 weeks from '2020-06-15'
- Calculate the percentage before and after 4 weeks, along with the growth rate
  
```SQL
WITH sales_cte AS(
    SELECT
        SUM(sales) AS total_sales,
        SUM(CASE 
            WHEN week_date BETWEEN '2020-06-15'::DATE - INTERVAL '4 weeks' AND '2020-06-15'::DATE - INTERVAL '1 day' 
            THEN sales ELSE 0
        END) AS sales_weeks_before,
        SUM(CASE 
            WHEN week_date BETWEEN '2020-06-15'::DATE AND '2020-06-15'::DATE + INTERVAL '4 weeks' 
            THEN sales ELSE 0
        END) AS sales_weeks_after
    FROM clean_weekly_sales
)
SELECT
    sales_weeks_before AS sales_before,
    ROUND(sales_weeks_before * 100.0 / total_sales, 2) AS before_pct,
    sales_weeks_after AS sales_after,
    ROUND(sales_weeks_after * 100.0 / total_sales , 2) AS after_pct,
    ROUND((sales_weeks_after - sales_weeks_before) * 100.0 / sales_weeks_before, 2) AS growth_rate
FROM sales_cte;
```

**Result**:

<img width="731" height="63" alt="1" src="https://github.com/user-attachments/assets/4ca388d1-ad91-445e-83f6-58dbf6c9f4ed" /><br>
- 4 weeks before the baseline date, sales were at 5.75%. 4 weeks after the baseline date, sales jumped to 7.13%. The overall growth rate is 23.83%, demonstrating that the sustainable packing was successful in the early launch week.

**Q2. What about the entire 12 weeks before and after?**

- Use the same method as Q1, but change INTERVAL '4 weeks' to '12 weeks'

```SQL
WITH sales_cte AS(
    SELECT
        SUM(sales) AS total_sales,
        SUM(CASE 
            WHEN week_date BETWEEN '2020-06-15'::DATE - INTERVAL '12 weeks' AND '2020-06-15'::DATE - INTERVAL '1 day' 
            THEN sales ELSE 0
        END) AS sales_weeks_before,
        SUM(CASE 
            WHEN week_date BETWEEN '2020-06-15'::DATE AND '2020-06-15'::DATE + INTERVAL '12 weeks' 
            THEN sales ELSE 0
        END) AS sales_weeks_after
    FROM clean_weekly_sales
)
SELECT
    sales_weeks_before AS sales_before,
    ROUND(sales_weeks_before * 100.0 / total_sales, 2) AS before_pct,
    sales_weeks_after AS sales_after,
    ROUND(sales_weeks_after * 100.0 / total_sales , 2) AS after_pct,
    ROUND((sales_weeks_after - sales_weeks_before) * 100.0 / sales_weeks_before, 2) AS growth_rate
FROM sales_cte;
```

**Result**:

<img width="728" height="64" alt="2" src="https://github.com/user-attachments/assets/f28884e0-6682-4c1c-a97e-b0f7a329e55a" /><br>
- 12 weeks before the baseline date, sales were at 17.49%. 12 weeks after the baseline date, sales dropped to 17.12%. The growth rate is -2.14%, showing a slight decline in sales over the weeks. It's possible the attraction of a new sustainable packing lost it's excitement or possible defects were found which turned customers away, an investigation is needed to understand why the decline in sales.


**Q3. How do the sale metrics for these 2 periods before and after compare with the previous years in 2018 and 2019?**

- Combine the same logic from Q1 and Q2 into the same CTE
- UNION ALL to calculate the percentages for each sales period
- Filter results so it returns the values for each year

```SQL
WITH sales_cte AS(
    SELECT
        calendar_number AS year,
        SUM(sales) AS total_sales,
        -- 4 weeks
        SUM(CASE 
            WHEN TO_CHAR(week_date, 'MM-DD') BETWEEN 
                 TO_CHAR(DATE '2020-06-15' - INTERVAL '4 weeks', 'MM-DD')
             AND TO_CHAR(DATE '2020-06-15' - INTERVAL '1 day', 'MM-DD')
            THEN sales ELSE 0 
        END) AS sales4w_before,
        SUM(CASE 
            WHEN TO_CHAR(week_date, 'MM-DD') BETWEEN 
                 TO_CHAR(DATE '2020-06-15', 'MM-DD')
             AND TO_CHAR(DATE '2020-06-15' + INTERVAL '4 weeks', 'MM-DD')
            THEN sales ELSE 0 
        END) AS sales4w_after,

        -- 12 weeks
        SUM(CASE 
            WHEN TO_CHAR(week_date, 'MM-DD') BETWEEN 
                 TO_CHAR(DATE '2020-06-15' - INTERVAL '12 weeks', 'MM-DD')
             AND TO_CHAR(DATE '2020-06-15' - INTERVAL '1 day', 'MM-DD')
            THEN sales ELSE 0 
        END) AS sales12w_before,
        SUM(CASE 
            WHEN TO_CHAR(week_date, 'MM-DD') BETWEEN 
                 TO_CHAR(DATE '2020-06-15', 'MM-DD')
             AND TO_CHAR(DATE '2020-06-15' + INTERVAL '12 weeks', 'MM-DD')
            THEN sales ELSE 0 
        END) AS sales12w_after
    FROM clean_weekly_sales
    GROUP BY year
)
SELECT
    year,
    '4 weeks' AS sales_period,
    sales4w_before AS sales_before,
    ROUND(sales4w_before * 100.0 / total_sales, 2) AS before_pct,
    sales4w_after AS sales_after,
    ROUND(sales4w_after * 100.0 / total_sales , 2) AS after_pct,
    ROUND((sales4w_after - sales4w_before) * 100.0 / sales4w_before, 2) AS growth_rate
FROM sales_cte
WHERE year IN (2020, 2019, 2018)

UNION ALL

SELECT
    year,
    '12 weeks' AS sales_period,
    sales12w_before AS sales_before,
    ROUND(sales12w_before * 100.0 / total_sales, 2) AS before_pct,
    sales12w_after AS sales_after,
    ROUND(sales12w_after * 100.0 / total_sales , 2) AS after_pct,
    ROUND((sales12w_after - sales12w_before) * 100.0 / sales12w_before, 2) AS growth_rate
FROM sales_cte
WHERE year IN (2020, 2019, 2018)
ORDER BY sales_period DESC, year;
```

**Result**:

<img width="972" height="184" alt="3" src="https://github.com/user-attachments/assets/f48d22fb-795b-4c87-9424-acab0bedc0cf" /><br>
- Looking at the 4 weeks around the baseline date '06-15', we can see there was a sudden increase over the years. In 2018, the growth rate was 0.19% with a slight decline to 0.10% in 2019 but suddenly jumped to 23.83% in 2020.
- In comparison to the 12 weeks around the baseline date '06-15', there was a steady decline over the years. In 2018, the growth rate was 1.63% then gradually declined to -0.30% in 2019 then -2.14% in 2020.
- Since there was a significant dropped from 2019 to 2020 around the 12 weeks, it's possible the cause behind it is the new sustainable package as this is around the time it was released. However, if we look at the overall statistics across the years during the 12 week period, we can see that the total of sales for both before and after increased over the years, in comparison to the growth rate that declines. Is it possible that the decline over the years is because there was a massive increase in sales from 2018 to 2020? A future investigation is needed to understand the decline of sales.

