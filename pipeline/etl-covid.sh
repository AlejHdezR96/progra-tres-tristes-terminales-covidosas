#!/bin/bash

# Preparación de estructura de carpetas
mkdir -p data/raw data/db docs/imgs notebooks sql

# Pipeline de descarga de datos

# 1. Primero descargamos los datos
curl -L https://datos.covid-19.conacyt.mx/Downloads/Files/Casos_Diarios_Estado_Nacional_Confirmados_20230625.csv > data/raw/covid_confirmados.csv
curl -L https://datos.covid-19.conacyt.mx/Downloads/Files/Casos_Diarios_Estado_Nacional_Defunciones_20230625.csv > data/raw/covid_defunciones.csv
curl -L https://datos.covid-19.conacyt.mx/Downloads/Files/Casos_Diarios_Estado_Nacional_Negativos_20230625.csv > data/raw/covid_negativos.csv
curl -L https://datos.covid-19.conacyt.mx/Downloads/Files/Casos_Diarios_Estado_Nacional_Sospechosos_20230625.csv > data/raw/covid_sospechosos.csv

# 2. Crea el esquema raw dentro de duckdb
duckdb data/db/covid.duckdb -f sql/01_raw.sql

# 3. Crea el esquema clean dentro de duckdb
duckdb data/db/covid.duckdb -f sql/02_clean.sql

# 4. Crea el modelo dentro dentro de duckdb
duckdb data/db/covid.duckdb -f sql/03_model.sql

