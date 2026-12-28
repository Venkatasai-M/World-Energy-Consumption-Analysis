CREATE DATABASE ENERGYDB2;
USE ENERGYDB2;

CREATE TABLE country (
    CID VARCHAR(10) PRIMARY KEY,
    Country VARCHAR(100) UNIQUE
);

CREATE TABLE emission_3 (
    country VARCHAR(100),
    energy_type VARCHAR(50),
    year INT,
    emission DOUBLE,
    per_capita_emission DOUBLE,
    FOREIGN KEY (country) REFERENCES country(Country)
);

CREATE TABLE population (
    countries VARCHAR(100),
    year INT,
    Value DOUBLE,
    FOREIGN KEY (countries) REFERENCES country(Country)
);

CREATE TABLE production (
    country VARCHAR(100),
    energy VARCHAR(50),
    year INT,
    production DOUBLE,
    FOREIGN KEY (country) REFERENCES country(Country)
);

CREATE TABLE gdp_3 (
    Country VARCHAR(100),
    year INT,
    Value DOUBLE,
    FOREIGN KEY (Country) REFERENCES country(Country)
);

CREATE TABLE consumption (
    country VARCHAR(100),
    energy VARCHAR(50),
    year INT,
    consumption DOUBLE,
    FOREIGN KEY (country) REFERENCES country(Country)
);




-- =====================================================================
-- SECTION 3: DATA ANALYSIS QUERIES
-- =====================================================================

-- ---------------------------------------------------------------------
-- 3.1 GENERAL & COMPARATIVE ANALYSIS
-- ---------------------------------------------------------------------

-- Q1. Total emission per country for the most recent year available
SELECT
    country,
    SUM(emission) AS total_emission
FROM emission_3
WHERE year = (SELECT MAX(year) FROM emission_3)
GROUP BY country
ORDER BY total_emission DESC;

-- Q2. Top 5 countries by GDP in the most recent year
SELECT
    Country,
    Value AS gdp
FROM gdp_3
WHERE year = (SELECT MAX(year) FROM gdp_3)
ORDER BY gdp DESC
LIMIT 5;

-- Q3. Compare energy production and consumption by country and year
SELECT
    p.country,
    p.year,
    SUM(p.production)   AS total_production,
    SUM(c.consumption)  AS total_consumption,
    SUM(p.production) - SUM(c.consumption) AS net_surplus_deficit
FROM production p
JOIN consumption c
    ON p.country = c.country
   AND p.year = c.year
   AND p.energy = c.energy
GROUP BY p.country, p.year
ORDER BY p.country, p.year;

-- Q4. Which energy types contribute most to emissions across all countries
SELECT
    energy_type,
    SUM(emission) AS total_emission,
    ROUND(100 * SUM(emission) / (SELECT SUM(emission) FROM emission_3), 2) AS pct_of_global_emission
FROM emission_3
GROUP BY energy_type
ORDER BY total_emission DESC;
-- ---------------------------------------------------------------------
-- 3.2 TREND ANALYSIS OVER TIME
-- ---------------------------------------------------------------------

-- Q5. How have global emissions changed year over year
SELECT
    year,
    SUM(emission) AS global_emission,
    SUM(emission) - LAG(SUM(emission)) OVER (ORDER BY year) AS yoy_change,
    ROUND(
        100 * (SUM(emission) - LAG(SUM(emission)) OVER (ORDER BY year))
        / LAG(SUM(emission)) OVER (ORDER BY year), 2
    ) AS yoy_pct_change
FROM emission_3
GROUP BY year
ORDER BY year;

-- Q6. Trend in GDP for each country over the given years
SELECT
    Country,
    year,
    Value AS gdp,
    Value - LAG(Value) OVER (PARTITION BY Country ORDER BY year) AS gdp_yoy_change
FROM gdp_3
ORDER BY Country, year;

-- Q7. How has population growth affected total emissions in each country
SELECT
    e.country,
    e.year,
    p.Value AS population,
    SUM(e.emission) AS total_emission,
    SUM(e.emission) / p.Value AS emission_per_person
FROM emission_3 e
JOIN population p
    ON e.country = p.countries
   AND e.year = p.year
GROUP BY e.country, e.year, p.Value
ORDER BY e.country, e.year;

-- Q8. Has energy consumption increased or decreased over the years for
--     major economies (defined here as the top 5 countries by most
--     recent GDP -- reuses the Q2 logic as a subquery)
SELECT
    c.country,
    c.year,
    SUM(c.consumption) AS total_consumption
FROM consumption c
WHERE c.country IN (
    SELECT Country FROM (
        SELECT Country
        FROM gdp_3
        WHERE year = (SELECT MAX(year) FROM gdp_3)
        ORDER BY Value DESC
        LIMIT 5
    ) AS top5
)
GROUP BY c.country, c.year
ORDER BY c.country, c.year;

-- Q9. Average yearly change in emissions per capita for each country
WITH yearly_per_capita AS (
    SELECT
        country,
        year,
        AVG(per_capita_emission) AS avg_per_capita_emission
    FROM emission_3
    GROUP BY country, year
),
yoy AS (
    SELECT
        country,
        year,
        avg_per_capita_emission
            - LAG(avg_per_capita_emission) OVER (PARTITION BY country ORDER BY year)
            AS yearly_change
    FROM yearly_per_capita
)
SELECT
    country,
    ROUND(AVG(yearly_change), 6) AS avg_yearly_change_per_capita
FROM yoy
WHERE yearly_change IS NOT NULL
GROUP BY country
ORDER BY avg_yearly_change_per_capita DESC;
-- ---------------------------------------------------------------------
-- 3.3 RATIO & PER CAPITA ANALYSIS
-- ---------------------------------------------------------------------

-- Q10. Emission-to-GDP ratio for each country by year
SELECT
    e.country,
    e.year,
    SUM(e.emission)              AS total_emission,
    g.Value                      AS gdp,
    SUM(e.emission) / g.Value    AS emission_to_gdp_ratio
FROM emission_3 e
JOIN gdp_3 g
    ON e.country = g.Country
   AND e.year = g.year
GROUP BY e.country, e.year, g.Value
ORDER BY emission_to_gdp_ratio DESC;

-- Q11. Energy consumption per capita for each country over the last decade
--      (the dataset covers 2015-2022; "last decade" = all years present)
SELECT
    c.country,
    c.year,
    SUM(c.consumption)               AS total_consumption,
    p.Value                          AS population,
    SUM(c.consumption) / p.Value     AS consumption_per_capita
FROM consumption c
JOIN population p
    ON c.country = p.countries
   AND c.year = p.year
GROUP BY c.country, c.year, p.Value
ORDER BY c.country, c.year;

-- Q12. How does energy production per capita vary across countries
SELECT
    pr.country,
    pr.year,
    SUM(pr.production)               AS total_production,
    pop.Value                        AS population,
    SUM(pr.production) / pop.Value   AS production_per_capita
FROM production pr
JOIN population pop
    ON pr.country = pop.countries
   AND pr.year = pop.year
GROUP BY pr.country, pr.year, pop.Value
ORDER BY production_per_capita DESC;

-- Q13. Which countries have the highest energy consumption relative to GDP
SELECT
    c.country,
    SUM(c.consumption)            AS total_consumption,
    AVG(g.Value)                  AS avg_gdp,
    SUM(c.consumption) / AVG(g.Value) AS consumption_to_gdp_ratio
FROM consumption c
JOIN gdp_3 g
    ON c.country = g.Country
   AND c.year = g.year
GROUP BY c.country
ORDER BY consumption_to_gdp_ratio DESC;

-- Q14. Correlation between GDP growth and energy production growth
--      (approximated via Pearson correlation formula, since MySQL has
--      no built-in CORR() function)
WITH yearly AS (
    SELECT
        g.Country AS country,
        g.year,
        g.Value AS gdp,
        pr.total_production
    FROM gdp_3 g
    JOIN (
        SELECT country, year, SUM(production) AS total_production
        FROM production
        GROUP BY country, year
    ) pr
        ON g.Country = pr.country
       AND g.year = pr.year
)
SELECT
    country,
    (
        COUNT(*) * SUM(gdp * total_production) - SUM(gdp) * SUM(total_production)
    ) / (
        SQRT(COUNT(*) * SUM(gdp * gdp) - POW(SUM(gdp), 2))
        * SQRT(COUNT(*) * SUM(total_production * total_production) - POW(SUM(total_production), 2))
    ) AS gdp_production_correlation
FROM yearly
GROUP BY country
ORDER BY gdp_production_correlation DESC;
-- ---------------------------------------------------------------------
-- 3.4 GLOBAL COMPARISONS
-- ---------------------------------------------------------------------

-- Q15. Top 10 countries by population and how their emissions compare
--      (most recent year)
SELECT
    p.countries AS country,
    p.Value AS population,
    e.total_emission
FROM population p
JOIN (
    SELECT country, SUM(emission) AS total_emission
    FROM emission_3
    WHERE year = (SELECT MAX(year) FROM emission_3)
    GROUP BY country
) e ON p.countries = e.country
WHERE p.year = (SELECT MAX(year) FROM population)
ORDER BY p.Value DESC
LIMIT 10;

-- Q16. Countries that improved (reduced) per capita emissions the most
--      over the full period (first year vs. last year available)
WITH first_last AS (
    SELECT
        country,
        MIN(year) AS first_year,
        MAX(year) AS last_year
    FROM emission_3
    GROUP BY country
),
first_val AS (
    SELECT e.country, AVG(e.per_capita_emission) AS first_per_capita
    FROM emission_3 e
    JOIN first_last fl ON e.country = fl.country AND e.year = fl.first_year
    GROUP BY e.country
),
last_val AS (
    SELECT e.country, AVG(e.per_capita_emission) AS last_per_capita
    FROM emission_3 e
    JOIN first_last fl ON e.country = fl.country AND e.year = fl.last_year
    GROUP BY e.country
)
SELECT
    f.country,
    f.first_per_capita,
    l.last_per_capita,
    f.first_per_capita - l.last_per_capita AS improvement
FROM first_val f
JOIN last_val l ON f.country = l.country
ORDER BY improvement DESC;

-- Q17. Global share (%) of emissions by country (most recent year)
SELECT
    country,
    SUM(emission) AS total_emission,
    ROUND(100 * SUM(emission) / (
        SELECT SUM(emission)
        FROM emission_3
        WHERE year = (SELECT MAX(year) FROM emission_3)
    ), 2) AS global_share_pct
FROM emission_3
WHERE year = (SELECT MAX(year) FROM emission_3)
GROUP BY country
ORDER BY global_share_pct DESC;

-- Q18. Global average GDP, emission, and population by year
SELECT
    y.year,
    y.avg_gdp,
    e.avg_emission,
    p.avg_population
FROM (
    SELECT year, AVG(Value) AS avg_gdp FROM gdp_3 GROUP BY year
) y
JOIN (
    SELECT year, AVG(emission) AS avg_emission FROM emission_3 GROUP BY year
) e ON y.year = e.year
JOIN (
    SELECT year, AVG(Value) AS avg_population FROM population GROUP BY year
) p ON y.year = p.year
ORDER BY y.year;
