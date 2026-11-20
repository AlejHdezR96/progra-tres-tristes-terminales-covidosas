CREATE SCHEMA IF NOT EXISTS raw;

CREATE OR REPLACE TABLE raw.covid_confirmados AS
SELECT *
FROM read_csv('data/raw/covid_confirmados.csv', all_varchar = true);