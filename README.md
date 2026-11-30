# COVID-19 Worldwide: Waves, Regions and Wealth

**Tool:** SQL  |  **Domain:** Public health

A two-table SQLite database from the Our World in Data COVID-19 file: daily country records and a country table. Eight queries compare regions, rank countries, find peaks with window functions and relate outcomes to wealth and age.

## Data

- **Dataset:** Our World in Data COVID-19 dataset
- **Source:** Our World in Data (GitHub)
- **Size used:** 344,473 rows
- **Period:** Jan 2020 to Dec 2023

**Skills:** Joins, ROW_NUMBER partitions, RANK, CTEs, Data cleaning

## Cleaning and preparation

1. Removed 34,124 rows that are regional or income-group aggregates (iso codes starting with OWID) so countries are not double counted.
2. Kept dates up to 2023-12-31 (dropped 50,838 later rows with sparse reporting).
3. Negative daily corrections set to missing so sums are not understated.
4. Country attributes (population, median age, GDP per capita) taken from each country's latest record into a separate table.
5. Crude fatality rate here is deaths divided by reported cases; it depends on testing and reporting and is not a true infection fatality rate.

## Key findings

1. Highest reported deaths among continents: Europe (2.09M).
2. Highest deaths per million among countries above 10M people: Peru (6,476).
3. Global peak month for new cases: 2022-01 (94.7M cases).
4. Egypt reported 516,023 cases and 24,830 deaths in this data.
5. Fully vaccinated share rises from 36% in the poorest band to 80% in the richest.

## Screenshots

![owid-covid-a.png](images/owid-covid-a.png)
![owid-covid-b.png](images/owid-covid-b.png)

## Files

Everything in this folder is the project package (scripts, queries, cleaned data or workbook).

Live write-up: https://islam-abed.pages.dev/projects/owid-covid.html

Practice project on a public dataset. The dataset belongs to its publisher; the source is credited above.

---

Part of my data analytics portfolio: https://islam-abed.pages.dev
