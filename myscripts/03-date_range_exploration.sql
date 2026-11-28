/*
===============================================================================
Date Range Exploration 
===============================================================================
Purpose:
    - To determine the temporal boundaries of key data points.
    - To understand the range of historical data.

SQL Functions Used:
    - MIN(), MAX(), DATEDIFF()
===============================================================================
*/

/*1 – Find the date of the first & last order.*/
SELECT 
MIN(order_date) AS first_order_date,
MAX(order_date) AS last_order_date
FROM goldproject.fact_sales;

--Ans: Dec 29, 2010-Jan 28, 2014

--==================================

/*2 – Find the exact timespan of sales.*/
SELECT 
MIN(order_date) AS first_order_date,
MAX(order_date) AS last_order_date
DATEDIFF(year, MIN(order_date), MAX(order_date)) AS order_range_years
DATEDIFF(month, MIN(order_date), MAX(order_date)) AS order_range_months
DATEDIFF(day, MIN(order_date), MAX(order_date)) AS order_range_days
FROM goldproject.fact_sales;

--Ans: Dec 29, 2010-Jan 28, 2014
--Ans: 4 years, 37 months, 1126 days.

--===================================

/*3 – Find the youngest and oldest customer*/
SELECT
MIN(birthdate) AS oldest_customer,
MAX(birthdate) AS youngest_customer
FROM goldproject.dim_customers;

--Ans: Oldest customer is born in Feb 10, 1916 & youngest customer is born in June 25, 1986.

--===================================

/*4 – What’s their age?*/
SELECT
MIN(birthdate) AS oldest_customer,
DATEDIFF(year, MIN(birthdate), GETDATE()) AS oldest_age, --Find age
MAX(birthdate) AS youngest_customer,
DATEDIFF(year, MAX(birthdate), GETDATE()) AS youngest_age --Find age
FROM goldproject.dim_customers;

--Ans: Oldest customer is 110 years old & youngest customer is 40 years old.