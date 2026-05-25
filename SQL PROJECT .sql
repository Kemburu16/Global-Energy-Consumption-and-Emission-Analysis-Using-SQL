CREATE DATABASE ENERGY;
USE ENERGY;

SELECT * FROM COUNTRY_3;
SELECT * FROM PRODUCTION_3;
SELECT * FROM CONSUM_3;
SELECT * FROM POPULATION_3;
SELECT * FROM GDP_3;
SELECT * FROM EMISSION_3;

-- What is the total emission per country for the most recent year available?

SELECT COUNTRY , SUM(EMISSION) AS TOTAL_EMISSION FROM EMISSION_3
WHERE YEAR = (SELECT MAX(YEAR) FROM EMISSION_3)
GROUP BY COUNTRY
ORDER BY TOTAL_EMISSION DESC;

-- What are the top 5 countries by GDP in the most recent year?
SELECT * FROM GDP_3;

SELECT COUNTRY, VALUE AS GDP FROM GDP_3
 WHERE (SELECT MAX(year) FROM GDP_3)
 ORDER BY GDP DESC
 LIMIT 5;
 
 -- Compare energy production and consumption by country and year. 
 SELECT * FROM PRODUCTION_3;
 SELECT * FROM CONSUM_3;
SELECT 
    P.COUNTRY,
    P.YEAR,
    P.PRODUCTION AS PRODUCTION_ENERGY,
    C.CONSUMPTION AS CONSUMPTION_ENERGY,
    (P.PRODUCTION - C.CONSUMPTION) AS NET_ENERGY
FROM PRODUCTION_3 P
JOIN CONSUM_3 C
    ON P.COUNTRY = C.COUNTRY
   AND P.YEAR = C.YEAR
ORDER BY P.COUNTRY, P.YEAR;

-- How have global emissions changed year over year?
SELECT * FROM EMISSION_3;

SELECT 
    YEAR,
    TOTAL_EMISSION,
    LAG(TOTAL_EMISSION) OVER (ORDER BY YEAR) AS PREV_YEAR_EMISSION,
    (TOTAL_EMISSION - LAG(TOTAL_EMISSION) OVER (ORDER BY YEAR)) AS YOY_CHANGE,
    ROUND(
        (TOTAL_EMISSION - LAG(TOTAL_EMISSION) OVER (ORDER BY YEAR)) * 100.0 
        / LAG(TOTAL_EMISSION) OVER (ORDER BY YEAR),
        2
    ) AS YOY_PERCENT_CHANGE
FROM (
    SELECT 
        YEAR,
        SUM(EMISSION) AS TOTAL_EMISSION
    FROM EMISSION_3
    GROUP BY YEAR
) T
ORDER BY YEAR;   -- GLOBAL EMISSION DECREASED OVER YEARS


-- What is the trend in GDP for each country over the given years?
SELECT * FROM GDP_3;
SELECT 
    COUNTRY,
    YEAR, VALUE AS GDP
FROM GDP_3
ORDER BY COUNTRY, YEAR;   -- GDP IS FLUCTUATING DURING THE DIFFERENT YEARS


-- How has population growth affected total emissions in each country?
 
 SELECT 
    P.COUNTRIES,
    P.YEAR,
    E.EMISSION
FROM POPULATION_3 P
JOIN EMISSION_3 E
    ON P.COUNTRIES = E.COUNTRY
   AND P.YEAR = E.YEAR
ORDER BY P.COUNTRIES, P.YEAR;



-- Has energy consumption increased or decreased over the years for major economies?
SELECT COUNTRY , YEAR , CONSUMPTION FROM CONSUM_3
ORDER BY COUNTRY , YEAR;   -- ENERGY CONSUMPTION HAS INCREASED OVER THE YEARS FOR MAJOR ECONOMIES

-- Ratio & Per Capita Analysis
-- What is the emission-to-GDP ratio for each country by year?

SELECT 
    E.COUNTRY,
    E.YEAR,
    E.EMISSION,
    G.GDP,
    
    (E.EMISSION * 1.0 / G.GDP) AS EMISSION_TO_GDP_RATIO
FROM EMISSION_3 E
JOIN GDP_3 G
    ON E.COUNTRY = G.COUNTRY
   AND E.YEAR = G.YEAR
ORDER BY E.COUNTRY, E.YEAR; 

USE ENERGY;
--  Energy consumption per captia per country (last decade)
SELECT c.country, c.year,
 ROUND(SUM(c.consumption) / AVG(p.Value), 4) AS consumption_per_capita
 FROM consum_3 c
 JOIN population_3 p ON c.country = p.countries AND c.year = p.year
 WHERE c.year >= (SELECT MAX(year) - 10 FROM consum_3)
 GROUP BY c.country, c.year
 ORDER BY c.country, c.year;
 
 --  Energy production per captia across countries?
 
 SELECT p.country,
 ROUND(SUM(p.production) / AVG(pop.Value), 4) AS production_per_capita
 FROM production_3 p
 JOIN population_3 pop ON p.country = pop.countries AND p.year = pop.year
 GROUP BY p.country
 ORDER BY production_per_capita DESC;
 
 -- Countries with highest energy consumption relative to GDP
 SELECT c.country,
 ROUND(SUM(c.consumption) / AVG(g.Value), 4) AS consumption_per_gdp
 FROM consum_3 c
 JOIN gdp_3 g ON c.country = g.Country AND c.year = g.year
 GROUP BY c.country
 ORDER BY consumption_per_gdp DESC
 LIMIT 10;
 
 -- Correlation between GDP growth and energy production growth
 SELECT country, year, gdp, total_production,
 ROUND((gdp - LAG(gdp) OVER (PARTITION BY country ORDER BY year))
 / LAG(gdp) OVER (PARTITION BY country ORDER BY year) * 100, 2)
 AS gdp_growth_pct
 FROM (
 SELECT g.Country AS country, g.year,
 AVG(g.Value) AS gdp,
 SUM(p.production) AS total_production
 FROM gdp_3 g
 JOIN production_3 p ON g.Country = p.country AND g.year = p.year
 GROUP BY g.Country, g.year
 ) AS base
 ORDER BY country, year;

-- Top 10 countries by population and emission
 SELECT p.countries, p.Value AS population,
 SUM(e.emission) AS total_emission
 FROM population_3 p
 JOIN emission_3 e ON p.countries = e.country AND p.year = e.year
 WHERE p.year = (SELECT MAX(year) FROM population_3)
 GROUP BY p.countries, p.Value
 ORDER BY p.Value DESC;
 
 -- Global share(%) of emission by country
 SELECT country,
 SUM(emission) AS country_emission,
 ROUND(SUM(emission) * 100.0
 / (SELECT SUM(emission) FROM emission_3), 2) AS global_share_pct
 FROM emission_3
 GROUP BY country
 ORDER BY global_share_pct DESC;
 
-- Global average gdp, emission, and population by year
 SELECT g.year,
 ROUND(AVG(g.Value), 2) AS avg_gdp,
 ROUND(AVG(e.emission), 0) AS avg_emission,
 ROUND(AVG(p.Value), 2) AS avg_population
 FROM gdp_3 g
 JOIN emission_3 e ON g.Country = e.country AND g.year = e.year
 JOIN population_3 p ON g.Country = p.countries AND g.year = p.year
 GROUP BY g.year
 ORDER BY g.year;