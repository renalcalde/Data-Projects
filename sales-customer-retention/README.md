# 🛍️ Sales and Customer Retention 

## Project Background

This project analyze the Online Retail II dataset, which contains about one million transactions from a UK-based online retailer between December 2009 and December 2011. The company mainly sells unique giftware items and many of their customers are wholesalers.

Python is utilized to identify what drives online sales and which customers to prioritize. With intention to help the company grow their revenue and improve customer retention.

Insights and recommendations are provided based on the following questions:

1. How do online revenue, order volume and average order value (AOV) trend over time? When are the seasonal peaks?
2. Which products and international markets generate the most revenue?
3. Based on RFM segmentation, which customers are most valuable, and which are at risk of churning?
4. What share of customers come back to buy again after their first recorded purchase, and how does this differ across monthly cohorts?
5. How much revenue is lost to order cancellations, and which products and customers account for most of it?

Link to the data source can be found [here](https://archive.ics.uci.edu/dataset/502/online+retail+ii).

The Jupyter notebook that uses Python to inspect, clean, and analyze data can be found [here](sales_customer_retention.ipynb).

## Data Overview & Tools

The data comes from [Online Retail II](https://archive.ics.uci.edu/dataset/502/online+retail+ii) by Daqing Chen in the UCI Machine Learning Repository, licensed under CC BY 4.0, which contains about one million transactions.

**Tools**: Python (pandas, NumPy, Matplotlib)

## Executive Summary

### Overview of Findings

From the December 2009 to 2011, the company generated £18.9M in net revenue from 39.5K orders, with an average order value of £497.10 (gross revenue per order). 14.5% of gross revenue came from outside the UK, 72.4% of customers placed at least two orders, and cancellations amounted to 3.7% of gross revenue.

Sales peak in November and drop sharply in December, while AOV peaks in January. The UK accounts for 85.4% of revenue, and the Regency Cakestand and White Hanging Heart T-Light Holder are the top products. Champions and Loyal customers drive 84.9% of revenue, while At-risk customers (£1.73M in spend) are a win-back opportunity. 46.4% of customers return within 90 days, with holiday cohorts returning least. Cancellations are driven by a few very large orders, most notably a single £168K order for Paper Craft, Little Birdie.

### Seasonality

- Revenue and orders build up around September and peak in November (£1.43M in 2010, £1.45M in 2011), then fall sharply in December and January (about £620K to £775K a month). 

- AOV behaves differently, peaking in January in both years (£583.76 and £620.20) when order volume is low. 

- For January to November, 2011 generated £8.86M in gross revenue, 3.0% more than 2010 (£8.60M). Orders fell 3.7% (17.4K vs. 18.1K), while AOV rose 7.0% (£508.86 vs. £475.61), so the growth came from larger orders and not from more orders.

<p align="center">
<img src="img/seasonality.png" alt="Seasonality">
</p>

### Products and International markets

- The top three products by net revenue are the Regency Cakestand 3 Tier (£314K), White Hanging Heart T-Light Holder (£252K) and Party Bunting (£147K). The Cakestand earns 2.1 to 2.4 times as much as products 3 to 5. 

- The UK generates £16.1M (85.4% of net revenue), as expected for a UK-based retailer. Ireland (£603K), the Netherlands (£545K) and Germany (£375K) lead internationally, with the UK about 26.8 times higher Ireland's revenue.

### RFM Segmentation

- Champions and Loyal make up 45.8% of customers but 84.9% of revenue. 

- At-risk spent £1.73M (10.6% of revenue), but last bought about a year ago on average (379 days), they're worth trying to win back.

<p align="center">
<img src="img/rfm_revenue_pct.png" alt="RFM Revenue Percentage">
</p>

### Customer Returning Rates

- 72.4% of customers placed at least two orders, and 46.4% returned within 90 days of their first purchase. 

- Among cohorts with a full 90 days of data, July and August cohorts returned most often (44.3% and 52.8% in 2010, 55.4% and 49.5% in 2011), while holiday cohorts returned least (34.7% for November 2010, 15.8% for December 2010). This suggests holiday shoppers may be more seasonal, one-off buyers, though the December 2010 cohort is small (76 customers).

<p align="center">
<img src="img/90_day_return.png" alt="90 Days Return Rate">
</p>

### Cancellations

- Cancellations cost about £730K (3.7% of gross revenue). Paper Craft, Little Birdie (£168K) and the Medium Ceramic Top Storage Jar (£77K) account for about a third of that, pointing to a few very large cancelled orders and not cancellations spread across many products.

- Customers with the most cancelled invoices are not the ones who cancel most often. Among customers with at least 10 invoices, the highest rates are 60.0% (customer 15309), 57.1% (16163) and 56.5% (13115). More than half of these customers' invoices were cancellations, though they are small accounts with only 10 to 23 invoices each.

## Recommendation

-  Build stocks prior to peak season (September and November), prioritizing top sellers such as Regency Cakestand and White Hanging Heart T-Light Holder. Additionally, test promotions in December and Janurary to help soften post-holiday drops.

- Test marketing in Ireland, the Netherlands and Germany, which already lead internationally (£375K to £603K each) and may be easier to grow than new markets.

- Protect Champions and Loyal customers, who drive about 85% of revenue, with rewards or early access. Run a win-back campaign for At-risk customers, who last bought about a year ago since they represent £1.73M in spendings.

- Send a follow-up offer within the first 90 days of a first purchase, since 46.4% return in that window. Target holiday shoppers with a post-purchase offer, as they are less likely to return (34.7% for November 2010 and 15.8% for December 2010 cohorts).

## Limitations

- The data starts in December 2009, so 2009 is only a partial year, and December 2011 contains only a few days. Depending on the analysis, I excluded December 2011 from the monthly trend to avoid a misleading drop, and dropped 2009 from the yearly trend.

- I was unfamiliar with many business terms going in, such as RFM (Recency, Frequency, Monetary) segmentation. I researched it and used it to rank customers by how recently they bought, how often they buy, and how much they spend.

## Repository Structure
```
sales-customer-retention/
│
├── data/                                # Supporting files
│   └── non_products.txt
│
├── img/                                 # PNG images
│   ├── 90_return_rate.png
│   ├── rfm_revenue_pct.png
│   └── seasonality.png
|
├── sales_customer_retention.ipynb       # Jupyter notebook for analysis
|
└── README.md                            # Project overview
```
