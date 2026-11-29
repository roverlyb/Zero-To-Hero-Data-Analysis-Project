/*
===============================================================================
Data Segmentation Analysis
===============================================================================
Purpose:
    - To group data into meaningful categories for targeted insights.
    - For customer segmentation, product categorization, or regional analysis.

SQL Functions Used:
    - CASE: Defines custom segmentation logic.
    - GROUP BY: Groups data into segments.
===============================================================================
*/

/*1 - Segment products into cost ranges and 
count how many products fall into each segment*/

WITH product_segments AS (
SELECT
product_id,
product_name,
cost,
CASE WHEN cost < 100 THEN 'Below 100'
     WHEN cost BETWEEN 100 AND 500 THEN '100-500'
     WHEN cost BETWEEN 500 AND 1000 THEN '500-1000'
     ELSE 'Above 1000'
END cost_range
FROM goldproject.dim_products
)

SELECT 
cost_range,
COUNT(product_id) AS total_products
FROM product_segments
GROUP BY cost_range
ORDER BY total_products;


/*2 - Group customers into three segments based on their spending behavior:
        - VIP: Customers with at least 12 months of history and spending more than 5000 USD.
        - Regular: Customers with at least 12 months of history but spending 5000 USD or less.
        - New: Customers with a lifespan less than 12 months.
And find the total number of customers by each group*/


--Joining the tables
WITH customer_spending AS (
SELECT
dim.customer_key,
SUM(fac.sales_amount) AS total_spending,
MIN(order_date) AS first_order,
MAX(order_date) AS last_order,
DATEDIFF(month, MIN(order_date), MAX(order_date)) AS lifespan
FROM goldproject.fact_sales AS fac
LEFT JOIN goldproject.dim_customers AS dim
ON fac.customer_key = dim.customer_key
GROUP BY dim.customer_key),

--Data segmentation
customer_segmentation AS (
SELECT
customer_key,
total_spending,
lifespan,
CASE WHEN lifespan >= 12 AND total_spending > 5000 THEN 'VIP Customer'
     WHEN lifespan >= 12 AND total_spending <= 5000 THEN 'Regular Customer'
     ELSE 'New Customer'
END customer_type
FROM customer_spending
)

--Selection of the required columns for the answer.
SELECT 
customer_type,
COUNT(customer_key) AS total_customers
FROM customer_segmentation
GROUP BY customer_type
ORDER BY total_customers DESC;
