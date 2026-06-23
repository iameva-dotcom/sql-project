-- SQL projekt: Analýza mezd, cen potravin a HDP
-- Autor: Eva Malaníková

-- Vytvoření primární tabulky

DROP TABLE IF EXISTS t_eva_malanikova_project_SQL_primary_final;

CREATE TABLE t_eva_malanikova_project_SQL_primary_final AS
WITH payroll AS (
    SELECT
        cp.payroll_year AS year,
        cp.industry_branch_code,
        cpib.name AS industry_name,
        ROUND(AVG(cp.value)::numeric, 2) AS avg_wage
    FROM czechia_payroll cp
    JOIN czechia_payroll_industry_branch cpib
        ON cp.industry_branch_code = cpib.code
    WHERE cp.value_type_code = 5958
      AND cp.calculation_code = 200
      AND cp.industry_branch_code IS NOT NULL
      AND cp.value IS NOT NULL
      AND cp.payroll_year BETWEEN 2006 AND 2018
    GROUP BY
        cp.payroll_year,
        cp.industry_branch_code,
        cpib.name
),
prices AS (
    SELECT
        EXTRACT(YEAR FROM cpr.date_from)::int AS year,
        cpr.category_code,
        cpc.name AS food_category,
        cpc.price_value,
        cpc.price_unit,
        ROUND(AVG(cpr.value)::numeric, 2) AS avg_price
    FROM czechia_price cpr
    JOIN czechia_price_category cpc
        ON cpr.category_code = cpc.code
    WHERE cpr.value IS NOT NULL
      AND EXTRACT(YEAR FROM cpr.date_from)::int BETWEEN 2006 AND 2018
    GROUP BY
        EXTRACT(YEAR FROM cpr.date_from)::int,
        cpr.category_code,
        cpc.name,
        cpc.price_value,
        cpc.price_unit
)
SELECT
    p.year,
    p.industry_branch_code,
    p.industry_name,
    p.avg_wage,
    pr.category_code,
    pr.food_category,
    pr.price_value,
    pr.price_unit,
    pr.avg_price
FROM payroll p
JOIN prices pr
    ON p.year = pr.year;

SELECT COUNT(*)
FROM t_eva_malanikova_project_SQL_primary_final;

-- 2. Vytvoření sekundární tabulky

DROP TABLE IF EXISTS t_eva_malanikova_project_SQL_secondary_final;

CREATE TABLE t_eva_malanikova_project_SQL_secondary_final AS
SELECT DISTINCT
    c.country,
    c.continent,
    c.region_in_world,
    e.year,
    e.gdp,
    e.population,
    e.gini,
    e.taxes,
    e.fertility,
    e.mortaliy_under5
FROM countries c
JOIN economies e
    ON c.country = e.country
WHERE c.continent = 'Europe'
  AND e.year BETWEEN 2006 AND 2018;

SELECT COUNT(*)
FROM t_eva_malanikova_project_SQL_secondary_final;

SELECT
    COUNT(*) AS row_count,
    COUNT(DISTINCT country) AS countries_count,
    MIN(year) AS first_year,
    MAX(year) AS last_year
FROM t_eva_malanikova_project_SQL_secondary_final;

--Otázka č. 1:
--Rostou v průběhu let mzdy ve všech odvětvích, 
--nebo v některých klesají?

WITH wages AS (
    SELECT DISTINCT
        year,
        industry_name,
        avg_wage
    FROM t_eva_malanikova_project_SQL_primary_final
),
comparison AS (
    SELECT
        year,
        industry_name,
        avg_wage,
        LAG(avg_wage) OVER (
            PARTITION BY industry_name
            ORDER BY year
        ) AS previous_wage
    FROM wages
)
SELECT *
FROM comparison
WHERE avg_wage < previous_wage
ORDER BY industry_name, year;



--Výsledek: 
--Bylo nalezeno 25 případů meziročního poklesu mezd.

--Otázka č. 2: 
--Kolik je možné si koupit litrů mléka a kilogramů chleba za první a poslední 
--srovnatelné období v dostupných datech cen a mezd?

WITH avg_wages AS (
    SELECT
        year,
        ROUND(AVG(avg_wage), 2) AS avg_wage
    FROM (
        SELECT DISTINCT
            year,
            industry_name,
            avg_wage
        FROM t_eva_malanikova_project_SQL_primary_final
    ) wages
    GROUP BY year
),
selected_prices AS (
    SELECT DISTINCT
        year,
        category_code,
        food_category,
        price_value,
        price_unit,
        avg_price
    FROM t_eva_malanikova_project_SQL_primary_final
    WHERE category_code IN (111301, 114201)
)
SELECT
    p.year,
    p.food_category,
    p.price_value,
    p.price_unit,
    w.avg_wage,
    p.avg_price,
    ROUND(w.avg_wage / p.avg_price, 2) AS amount_can_buy
FROM selected_prices p
JOIN avg_wages w
    ON p.year = w.year
WHERE p.year IN (
    SELECT MIN(year)
    FROM t_eva_malanikova_project_SQL_primary_final

    UNION

    SELECT MAX(year)
    FROM t_eva_malanikova_project_SQL_primary_final
)
ORDER BY p.year, p.food_category;

-- Otázka č. 3
-- Která kategorie potravin zdražuje nejpomaleji 
--(je u ní nejnižší procentuální meziroční nárůst)?

WITH yearly_prices AS (
    SELECT DISTINCT
        year,
        category_code,
        food_category,
        avg_price
    FROM t_eva_malanikova_project_SQL_primary_final
),
price_growth AS (
    SELECT
        year,
        category_code,
        food_category,
        avg_price,
        LAG(avg_price) OVER (
            PARTITION BY category_code
            ORDER BY year
        ) AS previous_price
    FROM yearly_prices
)
SELECT
    category_code,
    food_category,
    ROUND(
        AVG(
            ((avg_price - previous_price) / previous_price) * 100
        ),
        2
    ) AS avg_yearly_growth_percent
FROM price_growth
WHERE previous_price IS NOT NULL
GROUP BY
    category_code,
    food_category
ORDER BY avg_yearly_growth_percent;

--Odpověď:
-- 2 položky dokonce zlevnily: cukr krystalový (-1,92 %), rajská jablka červená kulatá (-0,74 %)
-- Položky s nejnižším růstem ceny jsou banány žluté (0,81 %),
-- vepřová pečeně s kostí (0,99 %) a přírodní minerální voda uhličitá (1,02 %).

--Otázka č. 4:
--Existuje rok, ve kterém byl meziroční nárůst cen potravin výrazně 
--vyšší než růst mezd (větší než 10 %)?
WITH wages_by_year AS (
    SELECT
        year,
        ROUND(AVG(avg_wage), 2) AS avg_wage
    FROM (
        SELECT DISTINCT
            year,
            industry_name,
            avg_wage
        FROM t_eva_malanikova_project_SQL_primary_final
    ) AS wages_distinct
    GROUP BY year
),
wage_growth AS (
    SELECT
        year,
        avg_wage,
        LAG(avg_wage) OVER (ORDER BY year) AS previous_wage
    FROM wages_by_year
),
prices_by_year AS (
    SELECT
        year,
        ROUND(AVG(avg_price), 2) AS avg_price
    FROM (
        SELECT DISTINCT
            year,
            category_code,
            avg_price
        FROM t_eva_malanikova_project_SQL_primary_final
    ) AS prices_distinct
    GROUP BY year
),
price_growth AS (
    SELECT
        year,
        avg_price,
        LAG(avg_price) OVER (ORDER BY year) AS previous_price
    FROM prices_by_year
)
SELECT
    wg.year,
    ROUND(((wg.avg_wage - wg.previous_wage) / wg.previous_wage) * 100, 2) AS wage_growth_percent,
    ROUND(((pg.avg_price - pg.previous_price) / pg.previous_price) * 100, 2) AS price_growth_percent,
    ROUND(
        (((pg.avg_price - pg.previous_price) / pg.previous_price) * 100)
        -
        (((wg.avg_wage - wg.previous_wage) / wg.previous_wage) * 100),
        2
    ) AS difference_percent
FROM wage_growth AS wg
JOIN price_growth AS pg
    ON wg.year = pg.year
WHERE wg.previous_wage IS NOT NULL
  AND pg.previous_price IS NOT NULL
ORDER BY wg.year;
--Odpověď:  Neexistuje rok, ve kterém byl meziroční růst 
--větší než 10. Maxímální rozdíl byl v roce 2013 a to 6,66 
--procentního bodu.

--Otázka č. 5: Má výška HDP vliv na změny ve mzdách a cenách potravin? Neboli, 
--pokud HDP vzroste výrazněji v jednom roce, projeví se to na cenách potravin či 
--mzdách ve stejném nebo následujícím roce výraznějším růstem?

-- Dotaz porovnává meziroční změny HDP, mezd a cen potravin.
WITH gdp_data AS (
    SELECT
        year,
        AVG(gdp)::numeric AS gdp
    FROM t_eva_malanikova_project_SQL_secondary_final
    WHERE country = 'Czech Republic'
    GROUP BY year
),
gdp_growth AS (
    SELECT
        year,
        gdp,
        LAG(gdp) OVER (ORDER BY year) AS previous_gdp
    FROM gdp_data
),
wages_by_year AS (
    SELECT
        year,
        ROUND(AVG(avg_wage), 2) AS avg_wage
    FROM (
        SELECT DISTINCT
            year,
            industry_name,
            avg_wage
        FROM t_eva_malanikova_project_SQL_primary_final
    ) AS wages_distinct
    GROUP BY year
),
wage_growth AS (
    SELECT
        year,
        avg_wage,
        LAG(avg_wage) OVER (ORDER BY year) AS previous_wage
    FROM wages_by_year
),
prices_by_year AS (
    SELECT
        year,
        ROUND(AVG(avg_price), 2) AS avg_price
    FROM (
        SELECT DISTINCT
            year,
            category_code,
            avg_price
        FROM t_eva_malanikova_project_SQL_primary_final
    ) AS prices_distinct
    GROUP BY year
),
price_growth AS (
    SELECT
        year,
        avg_price,
        LAG(avg_price) OVER (ORDER BY year) AS previous_price
    FROM prices_by_year
)
SELECT
    gg.year,
    ROUND(((gg.gdp - gg.previous_gdp) / gg.previous_gdp) * 100, 2) AS gdp_growth_percent,
    ROUND(((wg.avg_wage - wg.previous_wage) / wg.previous_wage) * 100, 2) AS wage_growth_percent,
    ROUND(((pg.avg_price - pg.previous_price) / pg.previous_price) * 100, 2) AS price_growth_percent
FROM gdp_growth AS gg
JOIN wage_growth AS wg
    ON gg.year = wg.year
JOIN price_growth AS pg
    ON gg.year = pg.year
WHERE gg.previous_gdp IS NOT NULL
  AND wg.previous_wage IS NOT NULL
  AND pg.previous_price IS NOT NULL
ORDER BY gg.year;

--Analýza neprokázala jednoznačnou závislost mezi růstem HDP a růstem
--mezd nebo cen potravin. V některých letech lze pozorovat
--podobný vývoj těchto ukazatelů (například v roce 2017), avšak v jiných
--letech se vyvíjely odlišně. Například v roce 2015 HDP vzrostlo o 5,39 %, 
--zatímco průměrné ceny potravin mírně poklesly. V roce 2009 HDP meziročně 
--kleslo o 4,66 %, přesto mzdy dále rostly. Na základě dostupných dat proto 
--nelze potvrdit jednoznačný vliv růstu HDP na růst mezd ani cen potravin.

