/*
===============================================================================
Product Report
===============================================================================
Purpose:
    - This report consolidates key product metrics and behaviors.

Highlights:
    1. Gathers essential fields such as product name, category, subcategory, and cost.
    2. Segments products by revenue to identify High-Performers, Mid-Range, or Low-Performers.
    3. Aggregates product-level metrics:
       - total orders
       - total sales
       - total quantity sold
       - total customers (unique)
       - lifespan (in months)
    4. Calculates valuable KPIs:
       - recency (months since last sale)
       - average order revenue (AOR)
       - average monthly revenue
===============================================================================
*/


CREATE VIEW goldproject.product_report AS
WITH base_query AS (
/*
====================
1. Gathers essential fields such as product name, category, subcategory and cost.
====================
*/
SELECT
f.order_number,
f.customer_key,
f.order_date,
f.sales_amount,
f.quantity,
f.price,
p.product_key,
p.product_name,
p.category,
p.subcategory,
p.cost
FROM goldproject.fact_sales AS f
LEFT JOIN goldproject.dim_products AS p
ON f.product_key = p.product_key
WHERE order_date IS NOT NULL
)

, product_aggregation AS (
/*
======================================
2. Aggregates product-level metrics:
	- total orders
	- total sales
	- total quantity purchased
	- total customers (unique)
	- lifespan (in months)
======================================
*/
SELECT 
product_key,
product_name,
category,
subcategory,
cost,
COUNT(DISTINCT order_number) AS total_orders,
SUM(sales_amount) AS total_sales,
SUM(quantity) AS total_quantity,
SUM(sales_amount) - (cost * SUM(quantity)) AS total_profit,
COUNT(DISTINCT customer_key) AS total_customers,
MIN(order_date) AS first_order_date,
MAX(order_date) AS last_order_date,
DATEDIFF(month, MIN(order_date), MAX(order_date)) AS lifespan,
ROUND(AVG(CAST(sales_amount AS FLOAT) / NULLIF(quantity, 0)),1) AS avg_selling_price
FROM base_query
GROUP BY 
	product_key,
	product_name,
	category,
	subcategory,
	cost
)
SELECT
--product details
product_key,
product_name,
category,
subcategory,
/*
============================================
3. Segments products by revenue (profit) to identify high-performers, mid-range or low-performers.
============================================
*/
CASE WHEN total_profit < 50000 THEN 'Low-Performers'
     WHEN total_profit BETWEEN 50000 AND 100000 THEN 'Mid-Performers'
	 ELSE 'High-Perfomers'
END AS product_performance,
--product aggregations (outside cost)
total_customers,
total_orders,
total_quantity,
cost,
total_sales,
total_profit,
lifespan,
first_order_date,
last_order_date,
/*
============================================
4. Calculates valuable KPIs:
	- recency (months since last order)
	- average order revenue
	- average monthly revenue
============================================
*/
--Compute Recency (last order since current date, Nov 22, 2026)
DATEDIFF(month, last_order_date, GETDATE()) AS recency,
--Avg Selling Price (Already Computed)
avg_selling_price,
--Compute Average Order Revenue (AOR)
CASE WHEN total_orders = 0 THEN 0
	 ELSE total_sales / total_orders
END AS avg_order_revenue,
--Compute Average Monthly Revenue
CASE WHEN lifespan = 0 THEN total_sales
     ELSE total_sales / lifespan
END AS avg_monthly_revenue
FROM product_aggregation