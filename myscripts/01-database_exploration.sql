/*
===============================================================================
Database Exploration
===============================================================================
Purpose:
    - To explore the structure of the database, including the list of tables and their schemas.
    - To inspect the columns and metadata for specific tables.

Table Used:
    - INFORMATION_SCHEMA.TABLES
    - INFORMATION_SCHEMA.COLUMNS
===============================================================================
*/

/*1 - Explore all objects in the database*/
SELECT * FROM INFORMATION_SCHEMA.TABLES

/*2 - Explore all columns in the database*/
SELECT * FROM INFORMATION_SCHEMA.COLUMNS
WHERE TABLE_NAME = 'dim_customers'
--WHERE TABLE_NAME = 'dim_products'
--WHERE TABLE_NAME = 'fact_sales'
