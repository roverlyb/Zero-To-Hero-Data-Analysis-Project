/*
===============================================================================
Ranking Analysis
===============================================================================
Purpose:
    - To rank items (e.g., products, customers) based on performance or other metrics.
    - To identify top performers or laggards.

SQL Functions Used:
    - Window Ranking Functions: RANK(), DENSE_RANK(), ROW_NUMBER(), TOP
    - Clauses: GROUP BY, ORDER BY
===============================================================================
*/

/*1 – Which 5 products generate the highest revenue?*/

--Top 5 products
SELECT TOP (5)
dim.category,
dim.subcategory,
dim.product_name,
fac.product_key,
SUM(fac.sales_amount) AS top_5_revenue
FROM goldproject.fact_sales AS fac
LEFT JOIN goldproject.dim_products AS dim
ON fac.product_key = dim.product_key
GROUP BY fac.product_key, dim.category, dim.subcategory, dim.product_name
ORDER BY top_5_revenue DESC;

--To check the top 5 subcategories
SELECT TOP (5)
dim.subcategory,
dim.category,
SUM(fac.sales_amount) AS top_5_revenue
FROM goldproject.fact_sales AS fac
LEFT JOIN goldproject.dim_products AS dim
ON fac.product_key = dim.product_key
GROUP BY dim.subcategory, dim.category
ORDER BY top_5_revenue DESC;

--=====================================================================

/*2 – Which are the 5 worst-performing products in terms of sales?*/

--Bottom 5 Products
SELECT TOP (5)
dim.category,
dim.subcategory,
dim.product_name,
fac.product_key,
SUM(fac.sales_amount) AS bottom_5_revenue
FROM goldproject.fact_sales AS fac
LEFT JOIN goldproject.dim_products AS dim
ON fac.product_key = dim.product_key
GROUP BY fac.product_key, dim.category, dim.subcategory, dim.product_name
ORDER BY bottom_5_revenue;

--Bottom 5 subcategories
SELECT TOP (5)
dim.subcategory,
dim.category,
SUM(fac.sales_amount) AS top_5_revenue
FROM goldproject.fact_sales AS fac
LEFT JOIN goldproject.dim_products AS dim
ON fac.product_key = dim.product_key
GROUP BY dim.subcategory, dim.category
ORDER BY top_5_revenue;

--=====================================================================

/*Note: Use window functions to rank for more flexibility & complex queries with extra detail.*/


/*1 – Which 5 products generate the highest revenue?*/

--Step 1: Window Function
SELECT
dim.category,
dim.subcategory,
dim.product_name,
fac.product_key,
SUM(fac.sales_amount) AS top_5_revenue,
ROW_NUMBER() OVER (ORDER BY SUM(fac.sales_amount) DESC) AS rank_products
FROM goldproject.fact_sales AS fac
LEFT JOIN goldproject.dim_products AS dim
ON fac.product_key = dim.product_key
GROUP BY fac.product_key, dim.category, dim.subcategory, dim.product_name; 



--Step 2: Subquery + Add WHERE clause
SELECT *
FROM (
	SELECT
	dim.category,
	dim.subcategory,
	dim.product_name,
	fac.product_key,
	SUM(fac.sales_amount) AS top_5_revenue,
	ROW_NUMBER() OVER (ORDER BY SUM(fac.sales_amount) DESC) AS rank_products
	FROM goldproject.fact_sales AS fac
	LEFT JOIN goldproject.dim_products AS dim
	ON fac.product_key = dim.product_key
	GROUP BY fac.product_key, dim.category, dim.subcategory, dim.product_name)t
WHERE rank_products <= 5;

/*The “WHERE” clause filters the subquery up to 5 from the window function.
t at the end of a subquery is an alias for "table". Common thing. Since the query was simple, 
there is no issue using the simplified TOP & GROUP BY functions.
Remove the DESC in the window function and you’ll get the bottom 5 products being sold.*/


--=====================================================================

/* 3 - Find the top 10 customers who have generated the highest revenue*/

--Without window functions, just add the TOP function.
SELECT TOP (10)
dim.customer_number,
dim.first_name,
dim.last_name,
SUM(fac.sales_amount) AS total_revenue
FROM goldproject.fact_sales AS fac
LEFT JOIN goldproject.dim_customers AS dim
ON fac.customer_key = dim.customer_key
GROUP BY dim.customer_number, dim.first_name, dim.last_name
ORDER BY total_revenue DESC;

--With window functions
SELECT * FROM
(	SELECT
	dim.customer_number,
	dim.first_name,
	dim.last_name,
	SUM(fac.sales_amount) AS total_revenue,
	ROW_NUMBER() OVER (ORDER BY SUM(fac.sales_amount) DESC) AS top_10_customers
	FROM goldproject.fact_sales AS fac
	LEFT JOIN goldproject.dim_customers AS dim
	ON fac.customer_key = dim.customer_key
	GROUP BY dim.customer_number, dim.first_name, dim.last_name)t
WHERE top_10_customers <= 10;

--=====================================================================

/*4a - Find 3 customers with the highest orders (Without Window Functions)*/

SELECT TOP (14)
dim.customer_number,
dim.first_name,
dim.last_name,
COUNT(DISTINCT fac.order_number) AS total_orders
FROM goldproject.fact_sales AS fac
LEFT JOIN goldproject.dim_customers AS dim
ON fac.customer_key = dim.customer_key
GROUP BY dim.customer_number, dim.first_name, dim.last_name
ORDER BY total_orders DESC;

/*TOP (14) because there are multiple people that are 1st & 2nd. This is why the window functions are required. 
The fewest orders are even worse!*/

/*4b - Find 3 customers with the fewest orders (With Window Functions)*/

SELECT * FROM
(	SELECT
	dim.customer_number,
	dim.first_name,
	dim.last_name,
	COUNT(DISTINCT fac.order_number) AS total_orders,
	DENSE_RANK() OVER (ORDER BY COUNT(DISTINCT fac.order_number)) AS bottom_ranked_orders
	FROM goldproject.fact_sales AS fac
	LEFT JOIN goldproject.dim_customers AS dim
	ON fac.customer_key = dim.customer_key
	GROUP BY dim.customer_number, dim.first_name, dim.last_name)t
WHERE bottom_ranked_orders <= 3;

/*Ans: There are 18 484 total customers in total. The query selected 18 239 rows. Only 245 customers have above 3 orders!
Side note: There are only 35 people above 10+ orders (that thing jumps straight from 7 to 16 orders) 
when searching for the top ranked customers using DENSE_RANK() and adjusting the WHERE clause.*/
