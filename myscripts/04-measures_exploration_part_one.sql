/*
===============================================================================
Measures Exploration (Key Metrics)
===============================================================================
Purpose:
    - To calculate aggregated metrics (e.g., totals, averages) for quick insights.
    - To identify overall trends or spot anomalies.

SQL Functions Used:
    - COUNT(), SUM(), AVG()
===============================================================================
*/


/*0 – Overview*/
SELECT *
FROM goldproject.fact_sales;

SELECT *
FROM goldproject.dim_products;

SELECT *
FROM goldproject.dim_customers;

--===========================================

/*1 - Find the total sales*/
SELECT
SUM(sales_amount) AS total_sales
FROM goldproject.fact_sales;

--Ans: $29 356 250

--===========================================

/*2 - Find how many items are sold*/
SELECT
SUM(quantity) AS total_items
FROM goldproject.fact_sales;

--Ans: 60 423 items sold!

--===========================================

/*3 - Find the average selling price*/
SELECT
AVG(price) AS avg_price
FROM goldproject.fact_sales;

--Ans: $486 is the average selling price.

--===========================================

/*4a - Find the total number of orders (with verification)*/

SELECT
COUNT(order_number), --The total (even repeating orders since some buy multiple things in the same day)
COUNT(DISTINCT order_number) AS total_orders	--Verification if number orders are repeating (correct answer)
FROM goldproject.fact_sales;

--Ans: 60 398 (repeating) orders, 27 659 (actual) orders.

/*4b - Find the total number of orders (correct answer)*/
SELECT
COUNT(DISTINCT order_number) AS total_orders
FROM goldproject.fact_sales;

--Ans: 27 659 total orders!

--============================================

/*5a - Find the total number of products*/
SELECT
COUNT(product_name),
COUNT(DISTINCT product_name) AS total_products
FROM goldproject.dim_products;

--Ans: 295 products (doesn't matter if distinct since all values are unique and inherently cannot be same).

/*5b - Find the total number of products (sold) with verification*/
SELECT
COUNT(product_key),
COUNT(DISTINCT product_key) AS total_products
FROM goldproject.fact_sales;

--Ans: "60 398 products", 130 products (remember, they only have 295 products total in store).

/*5c - Find the total number of products (sold), correct answer*/
SELECT
COUNT(DISTINCT product_key) AS total_products
FROM goldproject.fact_sales;

--Ans: 130 products!

--=============================================

/*6 - Find the total number of customers*/
SELECT
COUNT(customer_key) AS total_customers,
COUNT(DISTINCT customer_key),
COUNT(customer_id),
COUNT(DISTINCT customer_id),
COUNT(customer_number),
COUNT(DISTINCT customer_number)
FROM goldproject.dim_customers;

--Ans: 18 484 customers (regardless). Crazy multi-check just ine case, but pick one of them.

--===============================================

/* 7 - Find the total number of customers that has placed an order*/
SELECT
COUNT(DISTINCT customer_key) AS total_customers_placing_order
FROM goldproject.fact_sales;

--Ans: 18 484 customers. It so happens to be that every customer registered has placed an order!
