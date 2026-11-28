/*
===============================================================================
Dimensions Exploration
===============================================================================
Purpose:
    - To explore the structure of dimension tables.
	
SQL Functions Used:
    - DISTINCT
    - ORDER BY
===============================================================================
*/

/*1 – Explore all countries where our customers come from*/

SELECT DISTINCT
country
FROM goldproject.dim_customers

/*So now we know how many countries are involved in the dataset/business (6 of them). 
Australia, Canada, US, Germany, France, United Kingdom.*/

--===================================


/*2 - Explore all categories (“major divisions”) aka the products they sell.*/

SELECT DISTINCT
category
FROM goldproject.dim_products;

--They sell bikes, accessories, clothing & components (body parts of the bike).

--===================================

/*3 - Explore all categories (“major divisions”) aka the products they sell. + detailed products they specifically sell*/

SELECT DISTINCT
category,
subcategory
FROM goldproject.dim_products;

/*This tells us the specific type of bikes they sell for (ex: mountain bike), 
the specific type clothing (ex: shorts), the specific type of accessory (ex: helmets), 
the specific type of components (ex: wheels).*/


SELECT DISTINCT
category,
subcategory,
product_name
FROM goldproject.dim_products
ORDER BY 1, 2, 3;

/*Now you get for example: the product you sell (bikes), the type of bike (ex: mountain bike), 
the name of the specific “mountain” bike (ex: Mountain 100- Black- 38). 
That’s 4 categories, 36 subcategories (36 types of products), 295 products*/
