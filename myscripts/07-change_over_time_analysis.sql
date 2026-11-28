/*
===============================================================================
Change Over Time Analysis
===============================================================================
Purpose:
    - To track trends, growth, and changes in key metrics over time.
    - For time-series analysis and identifying seasonality.
    - To measure growth or decline over specific periods.

SQL Functions Used:
    - Date Functions: DATEPART(), DATETRUNC(), FORMAT()
    - Aggregate Functions: SUM(), COUNT(), AVG()
===============================================================================
*/

/*Analyze Sales Performance Over Time.*/
SELECT
YEAR(order_date) AS order_year,
MONTH(order_date) AS order_month,
DATENAME(month, order_date) AS month_names,
SUM(sales_amount) AS total_sales,
COUNT(DISTINCT customer_key) AS total_customers,
SUM(quantity) AS total_quantity
FROM goldproject.fact_sales
WHERE order_date IS NOT NULL
GROUP BY YEAR(order_date), MONTH(order_date), DATENAME(month, order_date)
HAVING YEAR(order_date) = 2011 --choose 2010, 2011, 2012, 2013 or 2014
ORDER BY YEAR(order_date), MONTH(order_date), DATENAME(month, order_date)
