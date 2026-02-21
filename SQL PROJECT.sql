CREATE DATABASE energy_consumption;
USE energy_consumption;
-- 1. country table
CREATE TABLE country (
    CID VARCHAR(10) PRIMARY KEY,
    Country VARCHAR(100) UNIQUE
);



-- 2. emission_3 table
CREATE TABLE emission_3 (
    country VARCHAR(100),
    energy_type VARCHAR(50),
    year INT,
    emission INT,
    per_capita_emission DOUBLE,
    FOREIGN KEY (country) REFERENCES country(Country)
);




-- 3. population table
CREATE TABLE population (
    countries VARCHAR(100),
    year INT,
    Value DOUBLE,
    FOREIGN KEY (countries) REFERENCES country(Country)
);



-- 4. production table
CREATE TABLE production (
    country VARCHAR(100),
    energy VARCHAR(50),
    year INT,
    production INT,
    FOREIGN KEY (country) REFERENCES country(Country)
);




-- 5. gdp_3 table
CREATE TABLE gdp_3 (
    Country VARCHAR(100),
    year INT,
    Value DOUBLE,
    FOREIGN KEY (Country) REFERENCES country(Country)
);



-- 6. consumption table
CREATE TABLE consumption (
    country VARCHAR(100),
    energy VARCHAR(50),
    year INT,
    consumption INT,
    FOREIGN KEY (country) REFERENCES country(Country)
);
SELECT*FROM country;
SELECT*FROM emission_3;
SELECT*FROM population;
SELECT*FROM production;
SELECT*FROM gdp_3;
SELECT*FROM consumption;

-- 1.  What is the total emission per country for the most recent year available?

SELECT country,sum(emission) FROM emission_3 
WHERE year=2023
group by country ;

-- 2. What are the top 5 countries by GDP in the most recent year?
SELECT Country,Value FROM gdp_3
WHERE year=2023
ORDER BY value DESC LIMIT 5;

-- 3.Compare energy production and consumption by country and year.
SELECT 
    production.country, 
    production.year, 
    SUM(production.production) AS total_production, 
    SUM(consumption.consumption) AS total_consumption
FROM 
    production
JOIN 
    consumption 
    ON consumption.country = production.country 
    AND consumption.year = production.year
GROUP BY 
    production.country, production.year
ORDER BY 
    production.country, production.year;
    
-- 4. Which energy types contribute most to emissions across all countries?


SELECT energy_type,SUM(emission) as  total_emission from emission_3
GROUP BY energy_type
order by total_emission desc
limit 1;
-- 4  Trend Analysis Over Time
-- How have global emissions changed year over year?
SELECT year,SUM(emission) AS total_emission FROM emission_3
GROUP BY year
ORDER BY year ASC;


-- 5 What is the trend in GDP for each country over the given years?
SELECT country,year,SUM(value) AS gdp  FROM gdp_3
GROUP BY country,year
ORDER BY year ASC;

-- 6  How has population growth affected total emissions in each country?
SELECT 
    e.country,
    e.year,
    SUM(e.emission) AS total_emissions,
    SUM(p.value) AS population,
    ROUND(SUM(e.emission) / NULLIF(SUM(p.Value), 0), 4) AS emissions_per_capita
FROM 
    emission_3 e
JOIN 
    population p 
    ON e.country = p.countries AND e.year = p.year
GROUP BY 
    e.country, e.year
ORDER BY 
    e.country, e.year;




-- 7 Has energy consumption increased or decreased over the years for major economies?
SELECT year,SUM(consumption) as total_energy_consumption
FROM consumption 
GROUP BY year;

-- 8 What is the average yearly change in emissions per capita for each country?
select country,year,avg(per_capita_emission) as Average_per_capita_emission from emission_3
group by country,year;

-- 9  What is the emission-to-GDP ratio for each country by year?
SELECT 
    e.country,
    e.year,
    e.emission AS total_emission,
    g.value AS gdp,
    ROUND(e.emission / NULLIF(g.value, 0), 6) AS emission_to_gdp_ratio
FROM 
    emission_3 e
JOIN 
    gdp_3 g 
    ON e.country = g.country AND e.year = g.year
ORDER BY 
    e.country, e.year;



-- 10 What is the energy consumption per capita for each country over the last decade?
SELECT 
    c.country,
    c.year,
    ROUND(SUM(c.consumption) / NULLIF(SUM(p.Value), 0), 4) AS consumption_per_capita
FROM 
    consumption c
JOIN 
    population p 
    ON c.country = p.countries AND c.year = p.year
WHERE 
    c.year >= (SELECT MAX(year) FROM consumption) - 9
GROUP BY 
    c.country, c.year
ORDER BY 
    c.country, c.year;



--  Global Comparisons

-- What are the top 10 countries by population and how do their emissions compare?

SELECT 
    p.countries,
    p.value AS total_population,
    e.emission AS total_emission,
    ROUND(e.emission / NULLIF(p.value, 0), 6) AS emission_per_capita
FROM 
    population p
JOIN 
    emission_3 e 
    ON p.countries = e.country AND p.year = e.year
WHERE 
    p.year = 2023   -- Use the latest available year
ORDER BY 
    total_population DESC
LIMIT 10;



-- Global Share (%) of Emissions by Country

SELECT 
    country,
    ROUND(SUM(emission) * 100 / (SELECT SUM(emission) FROM emission_3), 2) AS emission_share_percent
FROM 
    emission_3
GROUP BY 
    country
ORDER BY 
    emission_share_percent DESC
LIMIT 1000;

-- What is the global average GDP, emission, and population by year?

SELECT 
    e.year,
    ROUND(SUM(g.value) / COUNT(DISTINCT g.country), 2) AS avg_gdp,
    ROUND(SUM(e.emission) / COUNT(DISTINCT e.country), 4) AS avg_emission,
    ROUND(SUM(p.value) / COUNT(DISTINCT p.countries), 0) AS avg_population
FROM 
    emission_3 e
JOIN 
    gdp_3 g ON e.country = g.country AND e.year = g.year
JOIN 
    population p ON e.country = p.countries AND e.year = p.year
GROUP BY 
    e.year
ORDER BY 
    e.year;
