/*
===========================================================================
Customer Report
===========================================================================

Purpose: This report consolidates key customer metrics and behaviors


Highlights:
1. Gathers essential fields such as names, ages, and transaction details.
2. Aggregates customer-level metrics:
	- total orders
	- total sales
	- total quantity purchased
	- total products
	- lifespan (in months)
3. Segments customers into categories (VIP, Regular, New) and age groups.
4. Calculates valuable KPIs:
	- recency (months since last order)
	- average order value
	- average monthly spend

===========================================================================
	*/

CREATE VIEW goldproject.customer_report AS
WITH base_query AS (
/*
====================
1. Gathers essential fields such as names, ages, and transaction details.
====================
*/
SELECT
f.order_number,
f.product_key,
f.order_date,
f.sales_amount,
f.quantity,
f.price,
c.customer_number,
c.customer_key,
CONCAT(c.first_name, ' ', c.last_name) AS customer_name,
DATEDIFF(year, birthdate, GETDATE()) AS age
FROM goldproject.fact_sales AS f
LEFT JOIN goldproject.dim_customers AS c
ON f.customer_key = c.customer_key
WHERE order_date IS NOT NULL
)

, customer_aggregation AS (
/*
======================================
2. Aggregates customer-level metrics:
	- total orders
	- total sales
	- total quantity purchased
	- total products
	- lifespan (in months)
======================================
*/
SELECT 
customer_number,
customer_key,
customer_name,
age,
COUNT(DISTINCT order_number) AS total_orders,
SUM(sales_amount) AS total_sales,
SUM(quantity) AS total_quantity,
COUNT(DISTINCT product_key) AS total_products,
MIN(order_date) AS first_order_date,
MAX(order_date) AS last_order_date,
DATEDIFF(month, MIN(order_date), MAX(order_date)) AS lifespan
FROM base_query
GROUP BY 
	customer_number, 
	customer_key, 
	customer_name, 
	age
)
SELECT
--customer details
customer_number, 
customer_key, 
customer_name, 
age,
/*
============================================
3. Segments customers into categories (VIP, Regular, New) and age groups.
============================================
*/
CASE WHEN age < 20 THEN 'Under 20'
     WHEN age BETWEEN 20 AND 29 THEN '20-29'
	 WHEN age BETWEEN 30 AND 39 THEN '30-39'
	 WHEN age BETWEEN 40 AND 49 THEN '40-49'
     ELSE '50+'
END AS age_group,
CASE WHEN lifespan >= 12 AND total_sales > 5000 THEN 'VIP'
     WHEN lifespan >= 12 AND total_sales <= 5000 THEN 'Regular'
     ELSE 'New'
END AS customer_type,
--customer aggregations
total_orders,
total_sales,
total_quantity,
total_products,
lifespan,
first_order_date,
last_order_date,
/*
============================================
4. Calculates valuable KPIs:
	- recency (months since last order)
	- average order value
	- average monthly spending
============================================
*/
--Compute Recency (last order since current date, Nov 22, 2026)
DATEDIFF(month, last_order_date, GETDATE()) AS recency,
--Compute Average Order Value (AVO)
CASE WHEN total_orders = 0 THEN 0
	 ELSE total_sales / total_orders
END AS avg_order_value,
--Compute Average Monthly Spending
CASE WHEN lifespan = 0 THEN total_sales
     ELSE total_sales / lifespan
END AS avg_monthly_spending
FROM customer_aggregation