-- COVID-19 Worldwide 2020-2023: 8 SQL queries
-- Run in DB Browser for SQLite or sqlite3 against owid-covid.db

-- Query 1: Deaths and cases by continent
-- How did regions compare?
SELECT c.continent, ROUND(SUM(d.new_cases)/1e6,1) AS cases_m, ROUND(SUM(d.new_deaths)/1e6,2) AS deaths_m, ROUND(100.0*SUM(d.new_deaths)/SUM(d.new_cases),2) AS crude_cfr_pct
 FROM daily d JOIN countries c USING(iso_code) WHERE c.continent IS NOT NULL GROUP BY c.continent ORDER BY deaths_m DESC;

-- Query 2: Deaths per million by country (population above 10M)
-- Which large countries lost the most per capita?
SELECT c.country, ROUND(1e6*SUM(d.new_deaths)/c.population,0) AS deaths_per_million, ROUND(SUM(d.new_deaths),0) AS deaths
 FROM daily d JOIN countries c USING(iso_code) WHERE c.population>10e6 GROUP BY c.iso_code ORDER BY deaths_per_million DESC LIMIT 10;

-- Query 3: Global monthly cases
-- What did the waves look like?
SELECT month, ROUND(SUM(new_cases)/1e6,2) AS cases_m, ROUND(SUM(new_deaths)/1e3,0) AS deaths_k FROM daily GROUP BY month ORDER BY month;

-- Query 4: Peak month per continent (window)
-- When did each continent peak?
WITH m AS (SELECT c.continent, d.month, SUM(d.new_cases) AS cases FROM daily d JOIN countries c USING(iso_code) WHERE c.continent IS NOT NULL GROUP BY 1,2),
 r AS (SELECT *, ROW_NUMBER() OVER (PARTITION BY continent ORDER BY cases DESC) AS rn FROM m)
 SELECT continent, month AS peak_month, ROUND(cases/1e6,2) AS cases_m FROM r WHERE rn=1 ORDER BY peak_month;

-- Query 5: Egypt and neighbours monthly deaths
-- How does Egypt compare with nearby countries?
SELECT country, ROUND(SUM(new_cases),0) AS cases, ROUND(SUM(new_deaths),0) AS deaths FROM daily WHERE country IN ('Egypt','Saudi Arabia','Morocco','Turkey','Jordan','Tunisia','Libya','Sudan') GROUP BY country ORDER BY deaths DESC;

-- Query 6: Vaccination vs deaths per million by wealth band
-- Do richer countries differ?
WITH l AS (SELECT iso_code, MAX(vax_pct) AS vax, MAX(total_deaths) AS deaths FROM daily GROUP BY iso_code)
 SELECT CASE WHEN c.gdp_per_capita<5000 THEN '1. under 5k' WHEN c.gdp_per_capita<15000 THEN '2. 5k-15k' WHEN c.gdp_per_capita<40000 THEN '3. 15k-40k' ELSE '4. over 40k' END AS gdp_band,
 COUNT(*) AS countries, ROUND(AVG(l.vax),1) AS avg_fully_vaccinated_pct, ROUND(AVG(1e6*l.deaths/c.population),0) AS avg_deaths_per_million
 FROM l JOIN countries c USING(iso_code) WHERE c.gdp_per_capita IS NOT NULL AND l.vax IS NOT NULL AND l.deaths IS NOT NULL GROUP BY gdp_band ORDER BY gdp_band;

-- Query 7: Countries ranked by days to 1,000 cases
-- Who hit 1,000 cases first? (CTE + MIN)
WITH f AS (SELECT iso_code, MIN(date) AS d1000 FROM daily WHERE total_cases>=1000 GROUP BY iso_code)
 SELECT c.country, f.d1000, RANK() OVER (ORDER BY f.d1000) AS rnk FROM f JOIN countries c USING(iso_code) ORDER BY f.d1000, c.country LIMIT 10;

-- Query 8: Median age and crude fatality rate
-- Do older populations show higher fatality?
SELECT CASE WHEN c.median_age<20 THEN '1. under 20' WHEN c.median_age<30 THEN '2. 20-29' WHEN c.median_age<40 THEN '3. 30-39' ELSE '4. 40+' END AS median_age_band, COUNT(*) AS countries,
 ROUND(100.0*SUM(d.new_deaths)/SUM(d.new_cases),2) AS crude_cfr_pct FROM daily d JOIN countries c USING(iso_code) WHERE c.median_age IS NOT NULL GROUP BY median_age_band ORDER BY median_age_band;

