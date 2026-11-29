/*
===========================================================================
Product Report: "VIEW" Function
===========================================================================
*/

/*This is the "view" of the product report with the removal of the code
so that the report can be used to make dashboards or queries very easily.*/

SELECT * FROM goldproject.product_report;

--Example Query: Data Segmentation
SELECT 
product_performance,
COUNT(product_key) AS total_products,
SUM(total_profit) AS total_profit
FROM goldproject.product_report
GROUP BY product_performance;