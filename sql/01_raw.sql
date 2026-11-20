-- Confirmados
CREATE SCHEMA IF NOT EXISTS raw;

CREATE OR REPLACE TABLE raw.covid_confirmados AS
SELECT *
FROM read_csv('data/raw/covid_confirmados.csv', all_varchar = true);

-- Defunciones
CREATE SCHEMA IF NOT EXISTS raw;

CREATE OR REPLACE TABLE raw.covid_defunciones AS
SELECT *
FROM read_csv('data/raw/covid_defunciones.csv', all_varchar = true);

-- Negativos
CREATE SCHEMA IF NOT EXISTS raw;

CREATE OR REPLACE TABLE raw.covid_negativos AS
SELECT *
FROM read_csv('data/raw/covid_negativos.csv', all_varchar = true);

-- Sospechosos
CREATE SCHEMA IF NOT EXISTS raw;

CREATE OR REPLACE TABLE raw.covid_sospechosos AS
SELECT *
FROM read_csv('data/raw/covid_sospechosos.csv', all_varchar = true);
