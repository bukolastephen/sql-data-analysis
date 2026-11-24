SELECT * FROM retail

-- DATA CLEANING

-- CHECKING FOR DUPLICATES
SELECT *
FROM(
	SELECT *,
		ROW_NUMBER() OVER(PARTITION BY transactions_id, 
		customer_id,sale_date,sale_time
		ORDER BY sale_date) AS rownumber
		FROM retail
		) s
WHERE rownumber > 1

-- NO DUPLICATES FOUND

-- FIXING cogs DATATYPE
ALTER TABLE retail
ALTER COLUMN cogs DECIMAL(10,2)


-- FIXING SALE TIME
SELECT CONCAT(FORMAT(sale_time,'hh'), ':', FORMAT(sale_time,'mm')  )
FROM retail

-- CHECKING FOR WHITE SPACES

SELECT DISTINCT  LEN(gender) AS gender, LEN(TRIM(gender)) AS trimmed_gender
FROM retail
-- NO WHITE SPACE FOUND IN gender


SELECT DISTINCT LEN(category) AS category, LEN(TRIM(category)) AS trimmed_category
FROM Retail
-- NO WHITE SPACES FOUND IN CATEGORY

-- CHECKING FOR NULLS

SELECT SUM(CASE WHEN transactions_id IS NULL THEN 1 ELSE 0 END ) AS transactions_id,
		SUM(CASE WHEN sale_date IS NULL THEN 1 ELSE 0 END ) AS sale_date,
		SUM(CASE WHEN sale_time IS NULL THEN 1 ELSE 0 END ) AS sale_time,
		SUM(CASE WHEN customer_id IS NULL THEN 1 ELSE 0 END ) AS customer_id,
		SUM(CASE WHEN gender IS NULL THEN 1 ELSE 0 END ) AS gender,
		SUM(CASE WHEN age IS NULL THEN 1 ELSE 0 END ) AS age,
		SUM(CASE WHEN category IS NULL THEN 1 ELSE 0 END ) AS category,
		SUM(CASE WHEN quantiy IS NULL THEN 1 ELSE 0 END ) AS quantity,
		SUM(CASE WHEN price_per_unit IS NULL THEN 1 ELSE 0 END ) AS priceperunit,
		SUM(CASE WHEN cogs IS NULL THEN 1 ELSE 0 END ) AS cogs,
		SUM(CASE WHEN total_sale IS NULL THEN 1 ELSE 0 END ) AS total_sale
FROM Retail
-- NULLS FIUND IN AGE,QUANTITY,COGS AND TOTAL_SALE


-- CHECING THE MIN AND MAX VALUES

SELECT MIN(age) as min_age, MAX(age) as max_age,
		MIN(quantiy) as mibn_quantity, MAX(quantiy) as max_quantity,
		MIN(price_per_unit) as min_ppU, MAX(price_per_unit) as max_ppU,
		MIN(cogs) as min_cogs, MAX(cogs) as max_cogs,
		MIN(total_sale) as min_total_sale, MAX(total_sale) as max_toral_sale
FROM Retail

-- COMBINING INTO A CTE AND VIEW
CREATE VIEW clean_retail AS 
WITH nulls AS (
	SELECT transactions_id,customer_id,sale_date,
	sale_time,gender,age,category,quantiy as quantity, 
	price_per_unit,cogs,total_sale
	FROM Retail
	WHERE age IS NOT NULL AND quantiy IS NOT NULL
				AND cogs IS NOT NULL AND total_sale  IS NOT NULL
),
sales_time AS(
	SELECT transactions_id,customer_id,sale_date,
	CONCAT(FORMAT(sale_time,'hh'), ':', FORMAT(sale_time,'mm')  ) as sale_time,
	gender,age,category,quantity, 
	price_per_unit,cogs,total_sale

FROM nulls 
)
SELECT *
FROM sales_time
		

SELECT * FROM clean_retail

-- ANALYSIS --


-- WHICH CUSTOMERS BUY THE MOST PRODUCT

SELECT TOP 5 customer_id, SUM(quantity) AS total_quantity_bought
FROM clean_retail
GROUP BY customer_id
ORDER BY SUM(quantity) DESC


-- WHICH DATE HAS THE HIGHEST NUMBER OF PURCHASE

SELECT TOP 5 sale_date, COUNT(*) AS total_number_of_sales
FROM clean_retail
GROUP BY sale_date
ORDER BY COUNT(*) DESC

-- WHICH DAY OF THE WEEK DO CUSTOMERS MAKE THE MOST PURCASHES

SELECT FORMAT(sale_date, 'ddddddd') AS day_of_week, 
COUNT(*) AS total_number_of_PURCHASES
FROM clean_retail
GROUP BY FORMAT(sale_date, 'ddddddd')
ORDER BY COUNT(*) DESC

-- WHICH CATEGORY OF PRODUCTS DO CUSTOMERS BUY THE MOST IN QUANTITY

SELECT category, 
SUM(quantity) AS total_quantity
FROM clean_retail
GROUP BY category
ORDER BY SUM(quantity) DESC

-- WHICH DAY OF THE WEEK DO THE STORE MAKES THE MOST SALES

SELECT FORMAT(sale_date, 'ddddddd') AS day_of_week, 
SUM(total_sale) AS total_sales_price , AVG(total_sale) AS average_sales_price
FROM clean_retail
GROUP BY FORMAT(sale_date, 'ddddddd')
ORDER  BY SUM(total_sale) DESC