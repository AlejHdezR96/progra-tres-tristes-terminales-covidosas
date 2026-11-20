#!/bin/bash

# Pipeline de descarga de datos para casos confirmados de covid

# 1. Primero descargamos los datos
curl https://datos.covid-19.conacyt.mx/Downloads/Files/Casos_Diarios_Estado_Nacional_Confirmados_20230625.csv > data/raw/covid_confirmados.csv

# 2. Crea el esquema clean dentro de duckdb

duckdb data/db/covid_confirmados.duckdb -f sql/01_raw.sql