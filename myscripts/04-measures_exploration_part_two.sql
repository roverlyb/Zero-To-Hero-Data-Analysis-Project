/*
===============================================================================
Measures Exploration (Key Metrics) Part 2
===============================================================================
Purpose:
    - Generate report that shows all key metrics of the business.
    
===============================================================================
*/

/*8 - Generate report that shows all key metrics of the business.*/


SELECT
'Total Sales' AS measure_name, SUM(sales_amount) AS measure_value FROM goldproject.fact_sales
UNION ALL

SELECT 
'Total Quantity' AS measure_name, SUM(quantity) FROM goldproject.fact_sales
UNION ALL

SELECT 
'Average Price' AS measure_name, AVG(price) FROM goldproject.fact_sales
UNION ALL

SELECT 
'Total Orders' AS measure_name, COUNT(DISTINCT order_number) FROM goldproject.fact_sales
UNION ALL

SELECT 
'Total Products' AS measure_name, COUNT(product_name) FROM goldproject.dim_products
UNION ALL

SELECT 
'Total Products Sold' AS measure_name, COUNT(DISTINCT product_key) FROM goldproject.fact_sales
UNION ALL

SELECT 
'Total Customers' AS measure_name, COUNT(customer_key) FROM goldproject.dim_customers
UNION ALL

SELECT 
'Total Customers Placing An Order' AS measure_name, COUNT(DISTINCT customer_key) FROM goldproject.fact_sales