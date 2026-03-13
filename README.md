# E-Commerce-Customer-Behavior-Revenue-Analysis


## Project Overview

This project analyzes customer interaction data from an e-commerce platform using **PostgreSQL and Python** to understand user behavior, marketing effectiveness, and revenue trends.

The goal of this analysis is to identify **high-performing marketing channels, customer conversion patterns, and monthly sales performance** to support data-driven business decisions.

The analysis focuses on answering the following key questions:

* Which marketing channel converts visitors into buyers most effectively?
* How does revenue change over time?
* Which traffic sources contribute most to customer acquisition?
* What insights can improve marketing ROI and sales performance?

---

## Dataset Description

The dataset contains event-level customer interaction data from an e-commerce website.

### Main Columns

| Column         | Description                                                |
| -------------- | ---------------------------------------------------------- |
| user_id        | Unique identifier for each user                            |
| event_type     | User activity (page_view, add_to_cart, checkout, purchase) |
| event_date     | Timestamp of user interaction                              |
| traffic_source | Marketing channel that brought the user                    |
| amount         | Purchase value for completed transactions                  |

---

## Technologies Used

**Database & Querying**

* PostgreSQL
* SQL (CTEs, Window Functions, Aggregations)

**Data Analysis & Visualization**

* Python
* Pandas
* Matplotlib
* Seaborn

---

## Analysis Performed

### 1 Customer Funnel Analysis

Evaluated user progression through the purchase funnel:

```
Page View → Add to Cart → Checkout → Purchase
```

This analysis helps identify **where users drop off in the buying process**.

---

### 2 Conversion Rate Analysis by Traffic Source

| Traffic Source | Visitors | Buyers | Conversion Rate |
| -------------- | -------- | ------ | --------------- |
| Email          | 522      | 177    | **33.91%**      |
| Paid Ads       | 968      | 204    | 21.07%          |
| Organic        | 2038     | 343    | 16.83%          |
| Social         | 1472     | 102    | 6.93%           |

**Insight**

Email marketing significantly outperforms other channels with the highest conversion rate.

---

### 3 Monthly Revenue Trend Analysis

| Month    | Revenue     | Orders | Avg Order Value |
| -------- | ----------- | ------ | --------------- |
| Dec 2025 | $3,920      | 41     | $95.61          |
| Jan 2026 | **$78,710** | 728    | $108.12         |
| Feb 2026 | $5,344      | 57     | $93.77          |

**Insight**

A major revenue spike occurred in **January**, indicating the impact of a marketing campaign or seasonal promotion.

---

## Visualizations

The analysis results were visualized using Python.

Charts include:

* Customer funnel visualization
* Monthly revenue trend
* Revenue by marketing channel

Example dashboard output:

```
Funnel Analysis | Revenue Trend | Traffic Source Revenue
```

---

## Key Business Insights

### Email Marketing is the Most Effective Channel

Email campaigns produce the **highest conversion rate (33.9%)**, indicating strong purchase intent.

Recommendation:

* Increase email marketing campaigns
* Implement personalized email promotions

---

### Social Media Generates Traffic but Low Conversions

Social traffic converts poorly (6.9%).

Recommendation:

* Improve ad targeting
* Optimize landing pages

---

### January Sales Surge Indicates Campaign Success

Revenue increased dramatically in January compared to December.

Recommendation:

* Analyze January campaign strategy
* Replicate successful promotional tactics

---

## Project Workflow

Dataset
   ↓
PostgreSQL Data Analysis
   ↓
SQL Queries (CTE, Aggregations, Window Functions)
   ↓
Python Data Extraction (Pandas)
   ↓
Visualization (Matplotlib & Seaborn)
   ↓
Business Insights


## Skills Demonstrated

* SQL Data Analysis
* PostgreSQL Query Optimization
* Marketing Analytics
* Conversion Rate Analysis
* Revenue Trend Analysis
* Data Visualization with Python
* Business Intelligence & Insights



