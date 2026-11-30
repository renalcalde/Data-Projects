# 🍜 Case Study #1: Danny's Diner

<p align="center">
  <img src="png/dannys_diner.png" alt="Danny's Diner Poster" width="500"><br>
  <strong>Source:</strong> <a href="https://8weeksqlchallenge.com/case-study-1/">8 Week SQL Challenge: Case Study #1 - Danny's Diner</a>
</p>

## Table of Contents
- [Objective](#objective)
- [Entity Relationship Diagram](#entity-relationship-diagram)
- [Question & Solution](#question-and-solution)
- [Key Takeaways](#key-takeaways)
- [Challenges](#challenges)

## Objective
Danny runs a small Japanese restaurant and wants to use customer data to understand visiting patterns, spending, and favorite menu items. This case study aims to answer his questions using SQL to help him gain customer insights and decide whether to expand the existing loyalty program.

## Entity Relationship Diagram
Danny has shared 3 key datasets for this case study:
- `sales` : shows all `customer_id` purchases with the corresponding `order_date` and `product_id` information for when and what menu item was ordered.
- `menu` : maps `product_id` to the actual `product_name` and `price` of each menu item.
- `members` : shows the `join_date` when a `customer_id` joined the beta version of the Danny's Diner loyalty program. 
   
<p align="center">
<img src="png/entity_relationship_diagram.png" alt="Entity Relationship Diagram" width="600">
</p>

## Question and Solution

View the [full code](https://github.com/renalcalde/Data-Projects/blob/main/8%20Week%20SQL%20Challenge/Case%20Study%20%231%3A%20Danny's%20Diner/solutions/dannys_diner.sql)

### Case Study Questions
<details>
  <summary>View Solution</summary><br>

**1. What is the total amount each customer spent at the restaurant?**

- JOIN `sales` and `menu` on `product_id` to get the price of each ordered item
- Use SUM() to find the total spending for each customer and GROUP BY `customer_id`

```SQL
SELECT sales.customer_id, SUM(menu.price) as total_spending FROM sales
INNER JOIN menu
    ON sales.product_id = menu.product_id
GROUP BY sales.customer_id
ORDER BY sales.customer_id ASC;
```
  
**Result:**
| customer_id | total_spending |
| --------------- | --------------- |
| A | 76 |
| B | 74 |
| C | 36 |

- Customer A has the highest spendings ($76) while Customer C has the lowest spendings ($36).

**2. How many days has each customer visited the restaurant?**

- Use COUNT() + DISTINCT on `order_date` and GROUP BY on `customer_id` to count for every day each unique customer visits

```SQL
SELECT customer_id, COUNT(DISTINCT order_date) FROM sales
GROUP BY customer_id
ORDER BY customer_id ASC;
```
  
**Result:**
| customer_id | count |
| --------------- | --------------- |
| A   | 4   |
| B   | 6   |
| C   | 2   |

- Customer B visits the restaurant the most with a total of 6 visists.

**3. What was the first item from the menu purchased by each customer?**

- Create a CTE called `first_purchase` and inside, use a DENSE_RANK() to rank each customer's order by the `order_date`
- JOIN `sales` to `menu` on `product_id` to get the product name
- Filter results to return each customer's first purchased product

```SQL
WITH first_purchase AS (
    SELECT 
        s.customer_id, 
        s.order_date, 
        m.product_name,
        DENSE_RANK() OVER (
            PARTITION BY s.customer_id
            ORDER BY s.order_date ASC, s.customer_id ASC
        ) as purchase_rank
    FROM sales s
    INNER JOIN menu m
        ON s.product_id = m.product_id
    GROUP BY s.customer_id, m.product_name, s.order_date
    ORDER BY s.customer_id
)

SELECT customer_id, order_date, product_name FROM first_purchase 
WHERE purchase_rank = 1;
```
  
**Result:**
| customer_id | order_date | product_name |
| --------------- | --------------- | --------------- |
| A   | 2021-01-01   | curry   |
| A   | 2021-01-01   | sushi   |
| B   | 2021-01-01   | curry   |
| C   | 2021-01-01   | ramen   |

**4. What is the most purchased item on the menu and how many times was it purchased by all customers?**

- Use COUNT() on `product_id` and GROUP BY to get the number of times each item was purchased
- ORDER BY the count in descending order and use LIMIT to return only the top purchased item

```SQL
SELECT menu.product_name, COUNT(sales.product_id) FROM sales
INNER JOIN menu
    ON sales.product_id = menu.product_id
GROUP BY menu.product_name
ORDER BY COUNT(sales.product_id) DESC
LIMIT 1;
```
  
**Result:**
| product_name | count   |
| --------------- | --------------- |
| ramen   | 8   |

- Ramen is the most popular product with a total of 8 purchases.

**5. Which item was the most popular for each customer?**

- Create a CTE called `first_purchase`, that uses JOIN to count each item per customer 
- Use DENSE_RANK() to rank each customer by their item count in descending order so that customer's top item ranks 1 and ties are kept

```SQL
WITH first_pruchase AS (
    SELECT 
        s.customer_id, 
        COUNT(s.product_id) AS order_count, 
        m.product_name,
        DENSE_RANK() OVER (
            PARTITION BY s.customer_id
            ORDER BY COUNT(s.product_id) DESC
        ) as purchase_rank
    FROM sales s
    INNER JOIN menu m
        ON s.product_id = m.product_id
    GROUP BY s.customer_id, m.product_name
    ORDER BY s.customer_id
)
SELECT customer_id, order_count, product_name FROM first_pruchase 
WHERE purchase_rank = 1;
```

**Result:**
| customer_id | order_count | product_name |
| --------------- | --------------- | --------------- |
| A   | 3   | ramen   |
| B   | 2   | sushi   |
| B   | 2   | curry   |
| B   | 2   | ramen   |
| C   | 3   | ramen   |

- Ramen was the most popular item for Customer A and Customer C who ordered the product 3 times. Customer B ordered every item on the menu twice.

**6. Which item was purchased first by the customer after they became a member?**

- Create a CTE that uses JOIN and filters results to only keep orders after a customer becomes a member
- Use DENSE_RANK() so each customer's order is ranked by their order date from earliest to latest and set rank = 1 to get the top item

```SQL
WITH first_purchase AS(
    SELECT
        mb.customer_id,
        mb.join_date,
        s.order_date,
        m.product_name,
        DENSE_RANK() OVER(
            PARTITION BY mb.customer_id
            ORDER BY s.order_date, mb.customer_id
        ) as purchase_rank
    FROM members mb 
    INNER JOIN sales s
        ON mb.customer_id = s.customer_id
    INNER JOIN menu m 
        ON m.product_id = s.product_id
    WHERE s.order_date > mb.join_date
    ORDER BY mb.customer_id, s.order_date
)

SELECT customer_id, join_date, order_date, product_name FROM first_purchase
WHERE purchase_rank = 1;
```

**Result:**
| customer_id | join_date | order_date | product_name |
| --------------- | --------------- | --------------- | --------------- |
| A   | 2021-01-07   | 2021-01-10   | ramen   |
| B   | 2021-01-09   | 2021-01-11   | sushi   |

- Customer A and B are current members. Customer A's first purchase after becoming a member was ramen while Customer B's first purchase was sushi.

**7. Which item was purchased just before the customer became a member?**

- Use the same CTE from Q6, but filter results to orders before the `join_date`
- Use DENSE_RANK() to rank customer orders by their date in descending order, so each customer's most recent order is at the top


```SQL
WITH latest_purchase AS(
    SELECT
        mb.customer_id,
        mb.join_date,
        s.order_date,
        m.product_name,
        DENSE_RANK() OVER(
            PARTITION BY mb.customer_id
            ORDER BY s.order_date DESC, mb.customer_id
        ) as purchase_rank
    FROM members mb 
    INNER JOIN sales s
        ON mb.customer_id = s.customer_id
    INNER JOIN menu m 
        ON m.product_id = s.product_id
    WHERE s.order_date < mb.join_date
    ORDER BY mb.customer_id, s.order_date
)

SELECT customer_id, join_date, order_date, product_name FROM latest_purchase
WHERE purchase_rank = 1;
```

**Result:**
| customer_id | join_date | order_date | product_name |
| --------------- | --------------- | --------------- | --------------- |
| A   | 2021-01-07   | 2021-01-01   | sushi   |
| A   | 2021-01-07   | 2021-01-01   | curry   |
| B   | 2021-01-09   | 2021-01-04   | sushi   |

- Before becoming a member, Customer A ordered sushi and curry and Customer B ordered sushi.

**8. What is the total items and amount spent for each member before they became a member?**

- JOIN all three tables: `members`, `sales`, `menu` so each order has a price and a join date
- Filter results to only keep orders before a customer becomes a member
- Use COUNT() to get the total items and SUM() to get the total spending amount for every customer using GROUP BY

```SQL
SELECT mb.customer_id, COUNT(s.product_id) AS order_count, SUM(m.price) AS total_spend FROM members mb
INNER JOIN sales s
    ON mb.customer_id = s.customer_id
INNER JOIN menu m 
    ON m.product_id = s.product_id
WHERE mb.join_date > s.order_date
GROUP BY mb.customer_id, s.customer_id
ORDER BY s.customer_id;
```

**Result:**
| customer_id | order_count | total_spend |
| --------------- | --------------- | --------------- |
| A   | 2   | 25   |
| B   | 3   | 40   |

- Customer A has ordered a total of 2 times, spending a total amount of $25 before becoming a member. While Customer B ordered 3 times, spending a total amount of $40.

**9. If each $1 spent equates to 10 points and sushi has a 2x points multiplier - how many points would each customer have?**

- Use SUM() + CASE to keep track of the total points earned:
  - Every dollar spent is 10 points
  - If a customer orders sushi, they earn double the points (20 points)
- GROUP BY `customer_id`

```SQL
SELECT
    s.customer_id,
    SUM(
        CASE
            WHEN m.product_name = 'sushi' THEN m.price * 20
            ELSE m.price * 10
        END
    ) AS total_points_earned
FROM sales s 
INNER JOIN menu m ON s.product_id = m.product_id
GROUP BY s.customer_id
ORDER BY customer_id;
```
  
**Result:**
| customer_id | total_points_earned   |
| --------------- | --------------- |
| A   | 860   |
| B   | 940   |
| C   | 360   |

- Customer B would have the highest points earned, totaling to 940 points. Followed by Customer A with 860 points, then Customer C with 360 points.

**10. In the first week after a customer joins the program (including their join date) they earn 2x points on all items, not just sushi - how many points do customer A and B have at the end of January?**

- Using the same point tracker as Q9, add an additional CASE statement that uses + INTERVAL '6 days' so that when a customer orders in the first week they became a member, they earn double the points (20 points)
- Filter results using EXTRACT() to get orders from the first month of the year

```SQL
SELECT
    mb.customer_id,
    SUM(
        CASE
            WHEN s.order_date BETWEEN mb.join_date AND mb.join_date + INTERVAL '6 days' THEN m.price * 20
            WHEN m.product_name = 'sushi' THEN m.price * 20
            ELSE m.price * 10
        END
    ) AS total_points_earned
FROM members mb 
INNER JOIN sales s ON mb.customer_id = s.customer_id
INNER JOIN menu m ON s.product_id = m.product_id
WHERE EXTRACT(MONTH FROM s.order_date) = 1
GROUP BY mb.customer_id
ORDER BY customer_id;
```
  
**Result:**
| customer_id | total_points_earned   |
| --------------- | --------------- |
| A   | 1370   |
| B   | 820   |

- After becoming a member, Customer A has a total of 1,370 points compared to Customer B with 820 points.

</details>

### Bonus Questions

<details>
  <summary>View Solution</summary><br>

**1. Join all the things**

- Use FULL JOIN on all tables so non-members aren't dropped from the data
- Use a CASE statement to create a membership status for every purchase, 'Y' if `order_date` was on or after `join_date` and 'N' if not a member
  
```SQL
SELECT 
    s.customer_id,
    s.order_date,
    m.product_name,
    m.price,
    CASE
        WHEN mb.join_date <= s.order_date THEN 'Y'
        ELSE 'N'
    END AS member
FROM members mb
FULL JOIN sales s ON mb.customer_id = s.customer_id 
FULL JOIN menu m ON s.product_id = m.product_id
ORDER BY s.customer_id, s.order_date;
```

**Result:**
| customer_id | order_date | product_name | price | member |
| ----------- | ---------- | ------------ | ----- | ------ |
| A | 2021-01-01 | curry | 15 | N |
| A | 2021-01-01 | sushi | 10 | N |
| A | 2021-01-07 | curry | 15 | Y |
| A | 2021-01-10 | ramen | 12 | Y |
| A | 2021-01-11 | ramen | 12 | Y |
| A | 2021-01-11 | ramen | 12 | Y |
| B | 2021-01-01 | curry | 15 | N |
| B | 2021-01-02 | curry | 15 | N |
| B | 2021-01-04 | sushi | 10 | N |
| B | 2021-01-11 | sushi | 10 | Y |
| B | 2021-01-16 | ramen | 12 | Y |
| B | 2021-02-01 | ramen | 12 | Y |
| C | 2021-01-01 | ramen | 12 | N |
| C | 2021-01-01 | ramen | 12 | N |
| C | 2021-01-07 | ramen | 12 | N |

**2. Rank all the things**

- Create a CTE called `membership_status` that uses the same structure as Q1 
- Create a second CTE called `ranking_status` that uses a CASE statement to rank all purchase items by their order date for every member and returns NULLs for non-members

```SQL
WITH member_status AS (
    SELECT 
        s.customer_id,
        s.order_date,
        m.product_name,
        m.price,
        CASE
            WHEN mb.join_date <= s.order_date THEN 'Y'
            ELSE 'N'
        END AS member
    FROM members mb
    FULL JOIN sales s ON mb.customer_id = s.customer_id 
    FULL JOIN menu m ON s.product_id = m.product_id
    ORDER BY s.customer_id, s.order_date
),
ranking_status AS (
    SELECT
        customer_id,
        order_date,
        product_name,
        price,
        member,
        CASE
            WHEN member = 'Y' THEN 
            RANK() OVER(
                PARTITION BY customer_id, member
                ORDER BY order_date
            )
            ELSE NULL
        END AS ranking
    FROM member_status
)

SELECT customer_id, order_date, product_name, price, member, ranking FROM ranking_status;
```

**Result:**
| customer_id | order_date | product_name | price | member | ranking |
| ----------- | ---------- | ------------ | ----- | ------ | ------- |
| A | 2021-01-01 | curry | 15 | N | NULL |
| A | 2021-01-01 | sushi | 10 | N | NULL |
| A | 2021-01-07 | curry | 15 | Y | 1 |
| A | 2021-01-10 | ramen | 12 | Y | 2 |
| A | 2021-01-11 | ramen | 12 | Y | 3 |
| A | 2021-01-11 | ramen | 12 | Y | 3 |
| B | 2021-01-01 | curry | 15 | N | NULL |
| B | 2021-01-02 | curry | 15 | N | NULL |
| B | 2021-01-04 | sushi | 10 | N | NULL |
| B | 2021-01-11 | sushi | 10 | Y | 1 |
| B | 2021-01-16 | ramen | 12 | Y | 2 |
| B | 2021-02-01 | ramen | 12 | Y | 3 |
| C | 2021-01-01 | ramen | 12 | N | NULL |
| C | 2021-01-01 | ramen | 12 | N | NULL |
| C | 2021-01-07 | ramen | 12 | N | NULL |
  
</details>

## Key Takeaways

### Business Insights

- Customer A spent the most overall ($76), followed by Customer B ($74), while Customer C spent the least ($36)
- Ramen is the most popular item with 8 purchases
- Customer B visited the most often (6 days), which suggests they're the most loyal even though A spent more
- Both members ordered heavily in the days right after joining, so the loyalty program appears to drive early engagement

### Technical Skills
- Used CTE and window functions (`DENSE_RANK`, `RANK`) to rank orders within each customer
- Applied CASE statements to build conditional logic for membership status and points
- Combined multiple tables using JOIN to analyze data across the tables
  
## Challenges
- For Q2 in Case Study Questions, I previously made the error of counting all visits (so a person who ordered twice would be considered as two separate visits) which resulted in misinformed data. I went back and included COUNT() + DISTINCT so each day is counted once.
- For Q10 in Case Study Questions, my first CASE statement gave the wrong totals because the first-week bonus and the sushi rule weren't ordered correctly. I fix this by putting the first-week condition first so it replaces the sushi rule, then limited the results to January with a date filter.
