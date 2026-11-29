/*
===============================================================================
Performance Analysis (Year-over-Year, Month-over-Month)
===============================================================================
Purpose:
    - To measure the performance of products, customers, or regions over time.
    - For benchmarking and identifying high-performing entities.
    - To track yearly trends and growth.

SQL Functions Used:
    - LAG(): Accesses data from previous rows.
    - AVG() OVER(): Computes average values within partitions.
    - CASE: Defines conditional logic for trend analysis.
===============================================================================
*/

/*Analyze the yearly performance of products by comparing their sales 
to both the average sales performance of the product and the previous year's sales.
Do the same analysis for monthly performance.*/

--Full Year-Over-Year Analysis

--First CTE
WITH yearly_product_sales AS (
    SELECT
        YEAR(fac.order_date) AS order_year,
        fac.product_key,
        dim.product_name,
        SUM(fac.sales_amount) AS current_sales
    FROM goldproject.fact_sales AS fac
    LEFT JOIN goldproject.dim_products AS dim
        ON fac.product_key = dim.product_key
    WHERE fac.order_date IS NOT NULL
    GROUP BY
        YEAR(fac.order_date),
        fac.product_key,
        dim.product_name
),

-- Second CTE
product_sales_analysis AS (
    SELECT
        order_year,
        product_key,
        product_name,
        current_sales,

        --Performance Analysis for avg sales
        AVG(current_sales) OVER (PARTITION BY product_name) AS avg_sales,
        current_sales - AVG(current_sales) OVER (PARTITION BY product_name) AS difference_in_avg,

        CASE
            WHEN current_sales - AVG(current_sales) OVER (PARTITION BY product_name) > 0 THEN 'Above Avg'
            WHEN current_sales - AVG(current_sales) OVER (PARTITION BY product_name) < 0 THEN 'Below Avg'
            ELSE 'Avg'
        END AS avg_change,

        --Performance Analysis for previous sales years
        LAG(current_sales) OVER (PARTITION BY product_name ORDER BY order_year) AS previous_year_sales,
        current_sales - LAG(current_sales) OVER (PARTITION BY product_name ORDER BY order_year) AS sales_difference,

        CASE
            WHEN current_sales - LAG(current_sales) OVER (PARTITION BY product_name ORDER BY order_year) > 0 THEN 'Increasing'
            WHEN current_sales - LAG(current_sales) OVER (PARTITION BY product_name ORDER BY order_year) < 0 THEN 'Decreasing'
            ELSE 'No Change'
        END AS previous_year_change

    FROM yearly_product_sales
)

-- Final filtering
SELECT *
FROM product_sales_analysis
--WHERE avg_change = 'Below Avg'
--ORDER BY product_name, order_year
;




--2. Full Month-Over-Month Analysis

-- First CTE
WITH monthly_product_sales AS (
    SELECT
        FORMAT(fac.order_date, 'yyyy-MM') AS order_month,
        fac.product_key,
        dim.product_name,
        SUM(fac.sales_amount) AS current_sales
    FROM goldproject.fact_sales AS fac
    LEFT JOIN goldproject.dim_products AS dim
        ON fac.product_key = dim.product_key
    WHERE fac.order_date IS NOT NULL
    GROUP BY
        FORMAT(fac.order_date, 'yyyy-MM'),
        fac.product_key,
        dim.product_name
),

-- Second CTE
product_sales_analysis AS (
    SELECT
        order_month,
        product_key,
        product_name,
        current_sales,

        --Performance Analysis for avg_sales
        AVG(current_sales) OVER (PARTITION BY product_name) AS avg_sales,
        current_sales - AVG(current_sales) OVER (PARTITION BY product_name) AS difference_in_avg,

        CASE
            WHEN current_sales - AVG(current_sales) OVER (PARTITION BY product_name) > 0 THEN 'Above Avg'
            WHEN current_sales - AVG(current_sales) OVER (PARTITION BY product_name) < 0 THEN 'Below Avg'
            ELSE 'Avg'
        END AS avg_change,

        --Performance Analysis for previous sales months
        LAG(current_sales) OVER (PARTITION BY product_name ORDER BY order_month) AS previous_month_sales,
        current_sales - LAG(current_sales) OVER (PARTITION BY product_name ORDER BY order_month) AS sales_difference,

        CASE
            WHEN LAG(current_sales) OVER (PARTITION BY product_name ORDER BY order_month) IS NULL THEN 'No Previous Month'
            WHEN current_sales - LAG(current_sales) OVER (PARTITION BY product_name ORDER BY order_month) > 0 THEN 'Increasing'
            WHEN current_sales - LAG(current_sales) OVER (PARTITION BY product_name ORDER BY order_month) < 0 THEN 'Decreasing'
            ELSE 'No Change'
        END AS previous_month_change

    FROM monthly_product_sales
)

-- Final filtering
SELECT *
FROM product_sales_analysis
--WHERE product_key = 166
--ORDER BY product_name, order_month
;
