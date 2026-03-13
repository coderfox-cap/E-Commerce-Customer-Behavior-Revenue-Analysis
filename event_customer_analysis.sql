CREATE TABLE events (
    event_id BIGINT PRIMARY KEY,
    user_id BIGINT,
    event_type VARCHAR(255),
    event_date TIMESTAMP,
    product_id BIGINT,
    amount DECIMAL(10, 2),
    traffic_source VARCHAR(255)
);

SELECT * FROM 	events; 

WITH funnel_stages AS (
	SELECT
	COUNT(DISTINCT CASE WHEN event_type ='page_view' THEN event_id END ) AS stage_1_view,
	COUNT(DISTINCT CASE WHEN event_type ='add_to_cart' THEN event_id END ) AS stage_2_cart,
	COUNT(DISTINCT CASE WHEN event_type ='checkout_start' THEN event_id END ) AS stage_3_checkout,
	COUNT(DISTINCT CASE WHEN event_type ='payment_info' THEN event_id END ) AS stage_4_payment,
	COUNT(DISTINCT CASE WHEN event_type ='purchase' THEN event_id END ) AS stage_5_purchase

FROM events
WHERE event_date >= '2026-02-03'::DATE - INTERVAL '30 days'
)
SELECT * FROM funnel_stages;


--CONVERSION RATE 
WITH funnel_stages AS (
	SELECT
	COUNT(DISTINCT CASE WHEN event_type ='page_view' THEN event_id END ) AS stage_1_view,
	COUNT(DISTINCT CASE WHEN event_type ='add_to_cart' THEN event_id END ) AS stage_2_cart,
	COUNT(DISTINCT CASE WHEN event_type ='checkout_start' THEN event_id END ) AS stage_3_checkout,
	COUNT(DISTINCT CASE WHEN event_type ='payment_info' THEN event_id END ) AS stage_4_payment,
	COUNT(DISTINCT CASE WHEN event_type ='purchase' THEN event_id END ) AS stage_5_purchase

FROM events
WHERE event_date >= '2026-02-03'::DATE - INTERVAL '30 days'
)
SELECT 
stage_1_view,
stage_2_cart,
ROUND(stage_2_cart * 100 /  stage_1_view,1) AS view_to_cart_rate ,

stage_3_checkout,
ROUND(stage_3_checkout * 100 / stage_2_cart,1 ) AS cart_to_checkout_rate,

stage_4_payment,
ROUND(stage_4_payment * 100 / stage_3_checkout,1 ) AS checkout_to_payment_rate,

stage_5_purchase,
ROUND(stage_5_purchase * 100 / stage_4_payment,1 ) AS payment_to_purchase_rate

FROM funnel_stages;


WITH source AS(
SELECT 
	traffic_source,
	COUNT(DISTINCT CASE WHEN event_type ='page_view' THEN event_id END ) AS view,
	COUNT(DISTINCT CASE WHEN event_type ='add_to_cart' THEN event_id END ) AS cart,
	COUNT(DISTINCT CASE WHEN event_type ='purchase' THEN event_id END ) AS purchase
FROM events
WHERE event_date >= '2026-02-03'::DATE - INTERVAL '30 days'
GROUP BY traffic_source
)
SELECT
traffic_source,
view,
cart,
purchase,
ROUND( cart * 100 / view,1 ) AS cart_conversion_rate,
ROUND( purchase * 100 / view,1 ) AS purchase_conversion_rate,
ROUND( purchase * 100 / cart,1 ) AS cart_purchase_conversion_rate
FROM source
ORDER BY purchase DESC

--time to conversion analysis

WITH user_journey AS(
SELECT 
	user_id,
	MIN( CASE WHEN event_type ='page_view' THEN event_date END ) AS view_time,
	MIN( CASE WHEN event_type ='add_to_cart' THEN event_date END ) AS cart_time,
	MIN( CASE WHEN event_type ='purchase' THEN event_date END ) AS purchase_time
FROM events
WHERE event_date >= '2026-02-03'::DATE - INTERVAL '30 days'
GROUP BY user_id
HAVING  MIN( CASE WHEN event_type ='purchase' THEN event_date END ) IS NOT NULL
)
SELECT 
    COUNT(*) AS converted_users,
    ROUND(AVG(EXTRACT(EPOCH FROM (cart_time - view_time)) / 60)::numeric, 2) AS avg_view_to_cart_minutes,
    ROUND(AVG(EXTRACT(EPOCH FROM (purchase_time - cart_time)) / 60)::numeric, 2) AS avg_cart_to_purchase_minutes,
    ROUND(AVG(EXTRACT(EPOCH FROM (purchase_time - view_time)) / 60)::numeric, 2) AS avg_total_minutes
FROM user_journey;


--REVENUE FUNNEL ANALYSIS

WITH revenue AS(
SELECT 
	COUNT( DISTINCT CASE WHEN event_type ='page_view' THEN user_id END ) AS total_visitors,
	COUNT( DISTINCT CASE WHEN event_type ='purchase' THEN user_id END ) AS total_buyers,
	SUM ( CASE WHEN event_type ='purchase' THEN amount END ) AS total_revenue,
	COUNT( DISTINCT CASE WHEN event_type ='purchase' THEN 1 END ) AS total_order
FROM events
WHERE event_date >= '2026-02-03'::DATE - INTERVAL '30 days'
)
SELECT 
	total_visitors,
	total_buyers,
	total_revenue,
	total_order,
	ROUND(total_revenue / total_order,1) AS avg_orde_value,
	ROUND(total_revenue / total_buyers,1) AS revenue_per_buyer,
	ROUND(total_revenue / total_visitors,1) AS revenue_per_visitor
FROM revenue

--Cohort Analysis 
SELECT
    user_id,
    MIN(event_date) AS first_visit
FROM events
GROUP BY user_id;


SELECT 
user_id,
DATE_TRUNC('month', MIN(event_date)) AS Cohort_month
FROM events
GROUP BY user_id 
ORDER BY Cohort_month


WITH user_cohorts AS (
    SELECT
        user_id,
        DATE_TRUNC('month', MIN(event_date)) AS cohort_month
    FROM events
    GROUP BY user_id
)

SELECT
    e.user_id,
    e.event_date,
    c.cohort_month
FROM events e
JOIN user_cohorts c
ON e.user_id = c.user_id;

WITH user_cohorts AS (
    SELECT
        user_id,
        DATE_TRUNC('month', MIN(event_date)) AS cohort_month
    FROM events
    GROUP BY user_id
)

SELECT
    cohort_month,
    DATE_TRUNC('month', event_date) AS activity_month,
    COUNT(DISTINCT e.user_id) AS active_users
FROM events e
JOIN user_cohorts c
ON e.user_id = c.user_id
GROUP BY cohort_month, activity_month
ORDER BY cohort_month, activity_month;

--REVENUE BY TRAFFIC_SOURCE
SELECT 	
	traffic_source ,
	COUNT(DISTINCT user_id) AS buyers ,
	ROUND(AVG(amount),2) AS avg_revenue,
	SUM(amount) AS revenue
FROM events 
WHERE event_type = 'purchase'
GROUP BY traffic_source
ORDER BY revenue DESC

--CONVERSION RATE
WITH visitors AS (
SELECT
	traffic_source,
	COUNT(DISTINCT user_id) AS visitors
FROM events
WHERE event_type = 'page_view'
GROUP BY traffic_source
),
buyers AS(
SELECT
traffic_source,
COUNT(DISTINCT user_id) AS buyers
FROM events
WHERE event_type = 'purchase'
GROUP BY traffic_source
)
SELECT 
	v.traffic_source,
	v.visitors,
	b.buyers,
	ROUND((b.buyers::DECIMAL / v.visitors) * 100,2) AS conversion_rate 
FROM visitors v 
JOIN buyers b 
ON v.traffic_source = b.traffic_source
ORDER BY  conversion_rate DESC;

--CUSTOMER SEGMENTATION
SELECT
	user_id,
	SUM(amount) AS lifetime_value,
CASE
	WHEN SUM(amount) > 200 THEN 'High Value'
	WHEN SUM(amount) BETWEEN 100 AND 200 THEN 'Medium Value'
	ELSE 'Low Value'
END AS customer_segment
FROM events
WHERE event_type = 'purchase'
GROUP BY user_id;

--Monthly Revenue Trend Analysis.

SELECT
DATE_TRUNC('month', event_date) AS revenue_month,
SUM(amount) AS total_revenue,
SUM(amount) - LAG(SUM(amount)) OVER (ORDER BY DATE_TRUNC('month', event_date)) AS revenue_change,
COUNT(*) AS total_orders,
ROUND(AVG(amount),2) AS avg_order_value
FROM events
WHERE event_type = 'purchase'
GROUP BY revenue_month
ORDER BY revenue_month;



