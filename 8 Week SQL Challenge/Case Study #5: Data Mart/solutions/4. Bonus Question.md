# 4. Bonus Question
<strong>
Which areas of the business have the highest negative impact in sales metrics performance in 2020 for the 12 week before and after period?
    
- region
  
- platform
  
- age_band
  
- demographic
  
- customer_type
</strong>

---

To answer this question, we must do the following steps:

1. Use the GROUPING() function to return the `region`, `platform`, `age_band`, `demographic`, and `customer_type` columns into a single column

```SQL
SELECT 
    CASE 
      WHEN GROUPING(region) = 0 THEN 'region'
      WHEN GROUPING(platform) = 0 THEN 'platform'
      WHEN GROUPING(age_band) = 0 THEN 'age_band'
      WHEN GROUPING(demographic) = 0 THEN 'demographic'
      WHEN GROUPING(customer_type) = 0 THEN 'customer_type'
    END AS category
FROM clean_weekly_sales
GROUP BY GROUPING SETS (
    (region),
    (platform),
    (age_band),
    (demographic),
    (customer_type)
)
```

2. Use COALESCE() to return the subcategory for each category

```SQL
SELECT 
    CASE 
      WHEN GROUPING(region) = 0 THEN 'region'
      WHEN GROUPING(platform) = 0 THEN 'platform'
      WHEN GROUPING(age_band) = 0 THEN 'age_band'
      WHEN GROUPING(demographic) = 0 THEN 'demographic'
      WHEN GROUPING(customer_type) = 0 THEN 'customer_type'
    END AS category,
    COALESCE(region, platform, age_band, demographic, customer_type) AS subcategory
FROM clean_weekly_sales
GROUP BY GROUPING SETS (
    (region),
    (platform),
    (age_band),
    (demographic),
    (customer_type)
)
```

3. Using the same logic as Part 3, use BETWEEN..AND... with an +/- INTERVAL '12 weeks' to count from the baseline date 12 weeks before and after

```SQL
WITH sales_cte AS (
  SELECT 
    CASE 
      WHEN GROUPING(region) = 0 THEN 'region'
      WHEN GROUPING(platform) = 0 THEN 'platform'
      WHEN GROUPING(age_band) = 0 THEN 'age_band'
      WHEN GROUPING(demographic) = 0 THEN 'demographic'
      WHEN GROUPING(customer_type) = 0 THEN 'customer_type'
    END AS category,
    COALESCE(region, platform, age_band, demographic, customer_type) AS subcategory,
    SUM(CASE 
        WHEN TO_CHAR(week_date, 'MM-DD') BETWEEN 
             TO_CHAR(DATE '2020-06-15' - INTERVAL '12 weeks', 'MM-DD') 
         AND TO_CHAR(DATE '2020-06-15' - INTERVAL '1 day', 'MM-DD') 
         THEN sales ELSE 0 
    END) AS sales_before,
    SUM(CASE 
      WHEN TO_CHAR(week_date, 'MM-DD') BETWEEN 
           TO_CHAR(DATE '2020-06-15', 'MM-DD') 
       AND TO_CHAR(DATE '2020-06-15' + INTERVAL '12 weeks', 'MM-DD') 
       THEN sales ELSE 0 
    END) AS sales_after
  FROM clean_weekly_sales
  GROUP BY GROUPING SETS (
    (region),
    (platform),
    (age_band),
    (demographic),
    (customer_type)
  )
)
SELECT 
  category,
  subcategory,
  sales_before,
  sales_after
FROM sales_cte
```

4. Calculate and ORDER BY the growth rate in ascending order so that the highest negative values are at top

```SQL
WITH sales_cte AS (
  SELECT 
    CASE 
      WHEN GROUPING(region) = 0 THEN 'region'
      WHEN GROUPING(platform) = 0 THEN 'platform'
      WHEN GROUPING(age_band) = 0 THEN 'age_band'
      WHEN GROUPING(demographic) = 0 THEN 'demographic'
      WHEN GROUPING(customer_type) = 0 THEN 'customer_type'
    END AS category,
    COALESCE(region, platform, age_band, demographic, customer_type) AS subcategory,
    SUM(CASE 
        WHEN TO_CHAR(week_date, 'MM-DD') BETWEEN 
             TO_CHAR(DATE '2020-06-15' - INTERVAL '12 weeks', 'MM-DD') 
         AND TO_CHAR(DATE '2020-06-15' - INTERVAL '1 day', 'MM-DD') 
         THEN sales ELSE 0 
    END) AS sales_before,
    SUM(CASE 
      WHEN TO_CHAR(week_date, 'MM-DD') BETWEEN 
           TO_CHAR(DATE '2020-06-15', 'MM-DD') 
       AND TO_CHAR(DATE '2020-06-15' + INTERVAL '12 weeks', 'MM-DD') 
       THEN sales ELSE 0 
    END) AS sales_after
  FROM clean_weekly_sales
  GROUP BY GROUPING SETS (
    (region),
    (platform),
    (age_band),
    (demographic),
    (customer_type)
  )
)
SELECT 
  category,
  subcategory,
  sales_before,
  sales_after,
  ROUND((sales_after - sales_before) * 100.0 / NULLIF(sales_before, 0), 2) AS growth_rate
FROM sales_cte
ORDER BY growth_rate;
```

**Result**:

<img width="729" height="495" alt="1" src="https://github.com/user-attachments/assets/be41d03f-9f5b-4ed3-8022-d35dee53b613" /><br>

- Region leads with the top 3 highest negative growth rates with Asia (-1.33%), Oceania (-0.87%), and Canada(-0.85%).
- Retail has the highest sum of sales for both before and after 12 weeks, but it's growth rate is -0.59%.
- New customers growth rate increased to 0.69%.
- Shopify experienced the highest growth rate of 9.35%.


**Do you have any further recommendations for Danny’s team at Data Mart or any interesting insights based off this analysis?**

Data Mart's new sustainable packages attracted many new customers (0.69%) who appear supportive of the new change. However, this change doesn't seem popular with existing customers whose growth rate experienced a decline (-0.51%). It's possible that loyal customers aren't happy with this new change because they either preferred our previous packaging methods which is why they keep on returning or the new method doesn't hold up to standards and we're unaware of the issues. Further investigation is needed to understand why current customer's growth rate is experiencing a heavy decline in the last 12 weeks. 

I suggest Data Mart sends out a questionnare after every completed order asking guest to rate their delivery, asking specific question (i.e. How long did your delivery take from submitting the order to receiving it? What was the condition you received your items upon arrival? What specifically influenced your overall satisfaction rating? etc.). This will allow us to understand the growth rate behind both new and existing customers.
