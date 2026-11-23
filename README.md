# progra-tres-tristes-terminales-covidosas

Repositorio de la Tarea 4 de Introducción a la Programación para Políticas Públicas: de datos crudos a un reporte reproducible sobre COVID-19 en México.

**Equipo:** Lesli Álvarez, Manuel Patiño y Carlos Hernández.

## Fuente de datos

- **Nombre:** casos diarios de COVID-19 por estado (confirmados, defunciones, pruebas negativas y casos sospechosos).
- **Fuente:** portal de datos COVID-19 de la SECIHTI, antes CONACYT y CONAHCYT (https://datos.covid-19.conacyt.mx/), con datos de la Dirección General de Epidemiología (DGE) de la Secretaría de Salud; corte final del 25 de junio de 2023. Las series consideran el lugar de residencia de los casos.
- **Enlace:** `https://datos.covid-19.conacyt.mx/Downloads/Files/Casos_Diarios_Estado_Nacional_<Tipo>_20230625.csv`, donde `<Tipo>` es `Confirmados`, `Defunciones`, `Negativos` o `Sospechosos`.
- **Condiciones de uso:** el portal no publica una licencia específica para sus archivos; remite a los términos y condiciones generales de gob.mx, que autorizan visualizar y descargar los materiales para uso personal y no comercial. Este proyecto es académico y no redistribuye los datos: los archivos no se incluyen en el repositorio y se descargan directamente de la fuente con el pipeline.
- **Cobertura:** 32 entidades federativas. Confirmados del 26 de febrero de 2020 al 24 de junio de 2023; defunciones del 17 de marzo de 2020 al 23 de junio de 2023; negativos y sospechosos del 31 de diciembre de 2019 al 24 de junio de 2023.
- **Variables principales:**
  - `cve_ent`: clave de la entidad (`01` a `32`; `000` es el total nacional).
  - `entidad`: nombre del estado.
  - `poblacion`: población de la entidad (un solo valor para todo el periodo).
  - `fecha`: día del registro.
  - `confirmados`, `defunciones`, `negativos`, `sospechosos`: personas registradas ese día en cada categoría.

Como es el corte final del portal, los archivos no cambian al volver a descargarlos.

## Pregunta central y alcance

**Pregunta central:** ¿Cómo evolucionaron los casos confirmados y las defunciones por COVID-19 en México entre 2020 y 2023, y cómo variaron entre entidades federativas?

**Alcance:** las 32 entidades federativas, de febrero de 2020 a junio de 2023. Las columnas que más se usan son `fecha`, `entidad`, `poblacion`, `confirmados` y `defunciones`; `negativos` se usa para estimar cuántas pruebas se hicieron.

## Unidad de observación y capas

En los archivos originales, cada fila es una entidad y cada columna un día. En el análisis, cada fila es una entidad en un día.

| Capa | Script | Qué hace | Tablas y filas |
|---|---|---|---|
| `raw` | `sql/01_raw.sql` | Carga los cuatro CSV tal como vienen, todo como texto (`all_varchar = true`), lo que conserva el cero a la izquierda de `cve_ent`. | 4 tablas de 33 filas |
| `clean` | `sql/02_clean.sql` | Nombres de entidad en minúsculas y con guion bajo, población y conteos a `INTEGER`. Sigue en formato ancho. | 4 tablas de 33 filas |
| `model` | `sql/03_model.sql` | Pasa las cuatro tablas a formato largo (una fila por entidad y día) y las une en `model.covid_diario`. | 1 tabla de 40,704 filas |

## Decisiones de limpieza y advertencias

- **Nombres:** `DISTRITO FEDERAL` pasa a `ciudad_de_mexico` y `MEXICO` a `estado_de_mexico`.
- **Días sin registro:** las cuatro bases no cubren los mismos días. Un día que una base no registró queda vacío (`NULL`), no en cero.
- **Fila nacional:** se excluye de `model`, porque es la suma de las 32 entidades; si se queda, cualquier suma cuenta el país dos veces.
- **Revisión de calidad:** no hay entidades ni días duplicados, celdas vacías, valores no numéricos ni negativos. Los ceros son días sin casos y se conservan.
- **Advertencia:** los casos y las defunciones son los registrados. Dependen de cuántas pruebas se hacían en cada estado y momento, y de si la muerte quedó registrada como COVID.

## Cómo reproducir el proyecto

Todos los comandos se corren **desde la raíz del repositorio**. Si se corren desde otra carpeta, el pipeline no encuentra los archivos SQL.

1. Clonar el repositorio y entrar a él

```bash
git clone git@github.com:AlejHdezR96/progra-tres-tristes-terminales-covidosas.git
cd progra-tres-tristes-terminales-covidosas
```

2. Instalar las dependencias de Python (requiere `uv`)

```bash
uv sync
```

3. Instalar la CLI de DuckDB, si no se tiene. El paquete `duckdb` de Python no la incluye:

```bash
curl https://install.duckdb.org | bash
```

4. Descargar los datos y construir la base

```bash
bash pipeline/etl-covid.sh
```

El script crea las carpetas `data/raw` y `data/db`, descarga los cuatro CSV con `curl` y corre `sql/01_raw.sql`, `sql/02_clean.sql` y `sql/03_model.sql`, en ese orden, sobre `data/db/covid.duckdb`. Se puede correr sobre una base vacía o repetirse: cada script reemplaza sus tablas.

Para recuperar solo un CSV original, por ejemplo el de confirmados:

```bash
curl -L https://datos.covid-19.conacyt.mx/Downloads/Files/Casos_Diarios_Estado_Nacional_Confirmados_20230625.csv > data/raw/covid_confirmados.csv
```

5. Correr los notebooks, en este orden:

   1. `notebooks/nb01_estructura_perfilado.ipynb`
   2. `notebooks/nb02_preguntas_visualizaciones.ipynb`

   Abrirlos en VS Code con el kernel del proyecto (`.venv`) y correrlos completos con *Run All*. El notebook 2 vuelve a generar las figuras en `docs/imgs/` cada vez que se corre.

6. Renderizar el reporte (requiere Quarto)

```bash
quarto render docs/reporte.qmd
```

Esto genera `docs/reporte.html` (no se sube al repositorio).

Para verlo en el navegador (en `http://localhost:13002`) se utiliza:

```bash
quarto preview docs/reporte.qmd --port 13002
```

## Reporte

El reporte está en `docs/reporte.qmd`.

- **Audiencia:** tomadores de decisiones y personas interesadas en políticas de salud pública que quieran entender cómo se comportó la pandemia en el tiempo y en el territorio.
- **Hallazgos principales:**
  - Los contagios y las muertes no llegaron al mismo tiempo: el día con más casos confirmados fue el 17 de enero de 2022, mientras que las defunciones alcanzaron su máximo en enero de 2021.
  - Ajustar por población cambia el mapa: por cada 100 mil habitantes, los estados con más casos fueron la Ciudad de México, Baja California Sur y Colima.
  - Con el tiempo, la pandemia se sincronizó entre estados: en la ola de enero de 2022, los 32 estados tuvieron su pico en las mismas semanas.
- **Figuras del reporte,** en `docs/imgs/`:
  - `P1_Casos_Diarios.png`: casos, defunciones, pruebas negativas y sospechosos por día.
  - `P3_Casos_100k_Estado.png`: casos por cada 100 mil habitantes, por estado.
  - `P5_picos.png`: casos y defunciones por estado y semana, por cada 100 mil habitantes.

- **Otras figuras del notebook 2,** también en `docs/imgs/`: `P2_Confirmados_Estado.png` y `P2_Defunciones_Estado.png` (totales por estado), `P4_Olas_Conf_Letal.png` (casos y letalidad por ola) y `P6_Pruebas_Muertes.png` (pruebas contra muertes por estado).

## Reflexión

**¿Qué fue lo más difícil?** Decidir dónde empieza y termina una ola: no hay una definición única, y cualquier criterio necesitaba un número de corte que tuvimos que justificar con los propios datos para que no fuera arbitrario. También fue difícil separar lo que pasó de lo que se midió: los casos y las muertes registradas dependen de cuántas pruebas se hacían, y eso cambió entre estados y a lo largo del tiempo, así que varias diferencias que parecían claras podían deberse a la forma de medir.

**¿Qué hallazgo es más sólido y cuál más frágil?** El más sólido es el momento en que ocurrieron los picos: que en enero de 2022 los 32 estados tuvieran su pico en las mismas semanas, y que el máximo de defunciones llegara un año antes que el de casos. La falta de pruebas afecta sobre todo cuántos casos se registran, no cuándo suben y bajan, así que las fechas resisten mejor ese problema. El más frágil es el orden de los estados por casos por cada 100 mil habitantes: depende mucho de cuántas pruebas hacía cada uno (la Ciudad de México hizo casi 25 veces más que Chiapas por habitante), así que una tasa alta puede reflejar más contagios o simplemente mejor medición.

**¿Qué cambiaríamos con más tiempo?** Cruzaríamos esta base con otras fuentes: los datos abiertos de la Secretaría de Salud, con información de cada caso, como edad y comorbilidades; los registros de instituciones de salud como el IMSS y el ISSSTE; y las estadísticas de defunciones y la información demográfica del INEGI. Con eso podríamos explicar mejor las diferencias entre estados e incluso construir un modelo propio para estimar cuántos contagios y muertes no quedaron registrados.

## Declaración de uso de IA

Los scripts `sql/02_clean.sql` y `sql/03_model.sql` se elaboraron con apoyo de la IA (Claude). El equipo definió qué debía hacer cada capa y tomó las decisiones de diseño: dejar `clean` en formato ancho con tipos y nombres estandarizados, pasar a formato largo en `model`, registrar como `NULL` los días sin levantamiento en lugar de ponerlos en cero, y excluir la fila nacional para no contar el país dos veces. Con esas indicaciones, la IA propuso el código; el equipo lo revisó, lo probó y verificó sus resultados (conteos por capa, ausencia de duplicados y que los totales coincidieran con la fila nacional).

Recurrimos a este apoyo porque la transformación que necesitaban estos datos requería herramientas de SQL que todavía no habíamos trabajado a fondo en el curso, como `UNPIVOT`, la selección de columnas con `COLUMNS(...)`, la conversión de fechas con `strptime` y las consultas con `WITH`. Esto nos permitió avanzar con el análisis y, a la vez, entender cómo funcionan estas herramientas.
