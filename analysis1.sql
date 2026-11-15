USE myprojects

SELECT * FROM hdhi

SELECT * FROM table_heading


-- DATA CLEANING 


--CREATING A VIEW TO STORE DATA
CREATE VIEW clean_hdhi AS 
-- CHECKING FOR DUPLICATES
WITH duplicates AS(
	SELECT *,
	ROW_NUMBER()  OVER(PARTITION BY MRD_no, D_O_A, D_O_D,month_year ORDER BY mrd_no) AS rownumber
	FROM hdhi
)
-- SELECTING NON DUPLICATES 
SELECT * 
FROM duplicates
WHERE rownumber = 1 AND mrd_no IS NOT NULL

SELECT * FROM clean_hdhi


--ANALYSIS

--TOTAL DISCHARGES

SELECT COUNT(*) AS total_discharges
FROM clean_hdhi
WHERE OUTCOME LIKE 'DISCHARGE'

-- OUR TOTAL DISCHARGES IS 12608


-- AVERGAE DAILY DISCHARGE RATE(the total discharge rate divided by the total lenght of stay)

SELECT * FROM clean_hdhi

SELECT CONVERT(DECIMAL(10,2),
		CONVERT(DECIMAL (10,2),discharge_rate) / CONVERT(DECIMAL(10,2), total_lenght_of_stay)) * 100 
		AS average_daily_discharge_rate
FROM(
	select SUM(Duration_of_stay) AS total_lenght_of_stay,
	SUM(CASE WHEN outcome like 'DISCHARGE' then 1 else 0 end) AS discharge_rate
	FROM clean_hdhi ) s
-- the average daily discharge rate is 14%


-- Q3 WHAT IS THE AVERAGE LENGHT OF STAY (the total lenght of stay divided by the total discharges)

SELECT 
	ROUND(CONVERT(DECIMAL(10,2),
		 CONVERT(DECIMAL(10,2),total_lenght_of_stay) / CONVERT(DECIMAL (10,2),discharge_rate)), 0)
		AS average_lenght_of_stay
FROM(
	select SUM(Duration_of_stay) AS total_lenght_of_stay,
	SUM(CASE WHEN outcome like 'DISCHARGE' then 1 else 0 end) AS discharge_rate
	FROM clean_hdhi ) s
-- the average lenght of stay is 7 days

-- Q4 DISTRIBUTION OF DISCHARGES BY AGE GROUP
-- child 0-18
-- young adult 19-35
-- adult 35- 60
--senior 60+
select * from clean_hdhi

SELECT  age_group, COUNT(*) AS total_frequency
FROM ( SELECT
		CASE
			WHEN age <= 18 THEN 'child'
			WHEN age <=35 THEN 'young_adult'
			WHEN age <= 60 THEN 'adult'
			WHEN age > 60 THEN 'senior'
			END AS age_group
		FROM clean_hdhi
		WHERE outcome like 'DISCHARGE' ) S
GROUP BY age_group
ORDER BY COUNT(*) DESC
--more adults and senior are being discharged compared to the young adults and child

--DISTRIBUTION OF DISCHARGES BY GENDER

SELECT gender, count(*) AS gender_distribution
FROM clean_hdhi
WHERE outcome like 'DISCHARGE'
GROUP BY GENDER
ORDER BY count(*)DESC
-- males are the most discharged

--Q6 DISTRIBUTION OF DISCHARGE BY DAY OF THE WEEK

SELECT * FROM clean_hdhi

SELECT FORMAT(d_o_d,'dddddd') AS  days_of_the_week ,
COUNT(*) AS day_distribution
FROM clean_hdhi
WHERE outcome like 'DISCHARGE' AND FORMAT(d_o_d,'dddddd') IS NOT NULL
GROUP BY  FORMAT(d_o_d,'dddddd')
ORDER BY COUNT(*) DESC

-- wednesday is the day with the most discharges followed by friday and thursday while sunday has the least followed by sunday and tuesday
