/*
===========================================================================
Customer Report: "VIEW" Function
===========================================================================
*/

/*This is the "view" of the customer report with the removal of the code
so that the report can be used to make dashboards or queries very easily.*/

SELECT * FROM goldproject.customer_report;

--Example Query Data Segmentation 1
SELECT 
age_group,
COUNT(customer_number) AS total_customers,
SUM(total_sales) AS total_sales
FROM goldproject.customer_report
GROUP BY age_group;

--Example Query Data Segmentation 2
SELECT 
customer_type,
COUNT(customer_number) AS total_customers,
SUM(total_sales) AS total_sales
FROM goldproject.customer_report
GROUP BY customer_type;