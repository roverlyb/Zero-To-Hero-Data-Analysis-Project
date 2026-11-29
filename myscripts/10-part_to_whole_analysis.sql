/*
===============================================================================
Part-to-Whole Analysis
===============================================================================
Purpose:
    - To compare performance or metrics across dimensions or time periods.
    - To evaluate differences between categories.
    - Useful for A/B testing or regional comparisons.

SQL Functions Used:
    - SUM(), AVG(): Aggregates values for comparison.
    - Window Functions: SUM() OVER() for total calculations.
===============================================================================
*/

/*Which categories contribute the most to overall sales?*/

WITH category_sales AS (
SELECT
dim.category,
SUM(fac.sales_amount) AS total_sales
FROM goldproject.fact_sales AS fac
LEFT JOIN goldproject.dim_products AS dim
ON fac.product_key = dim.product_key
GROUP BY dim.category
)
SELECT
category,
total_sales,
SUM(total_sales) OVER () AS overall_sales,
CONCAT(ROUND((CAST(total_sales AS FLOAT)/SUM(total_sales) OVER ())* 100, 2), '%') AS total_percentage_of_sales
FROM category_sales
ORDER BY total_sales DESC
