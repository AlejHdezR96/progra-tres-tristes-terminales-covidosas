#!/usr/bin/env bash
set -e

mkdir -p data/raw

curl -fL --retry 3 \
    "https://datos.covid-19.conacyt.mx/Downloads/Files/Casos_Diarios_Estado_Nacional_Confirmados_20230625.csv" \
    -o data/raw/covid_confirmados.csv
curl -fL --retry 3 \
    "https://datos.covid-19.conacyt.mx/Downloads/Files/Casos_Diarios_Estado_Nacional_Defunciones_20230625.csv" \
    -o data/raw/covid_defunciones.csv

curl -fL --retry 3 \
    "https://datos.covid-19.conacyt.mx/Downloads/Files/Casos_Diarios_Estado_Nacional_Negativos_20230625.csv" \
    -o data/raw/covid_negativos.csv

curl -fL --retry 3 \
    "https://datos.covid-19.conacyt.mx/Downloads/Files/Casos_Diarios_Estado_Nacional_Sospechosos_20230625.csv" \
    -o data/raw/covid_sospechosos.csv   