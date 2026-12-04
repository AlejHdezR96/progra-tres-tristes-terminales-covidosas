# progra-tres-tristes-terminales-covidosas

Producto de datos reproducible sobre la evolución de la COVID-19 en México entre 2020 y 2023, por entidad federativa. El proyecto descarga los datos abiertos de casos diarios, los organiza en una base DuckDB con tres capas (`raw`, `clean` y `model`), los analiza en notebooks de Python y comunica los hallazgos en un reporte de Quarto. El análisis se puede reproducir de dos formas: con las herramientas instaladas en la computadora o con Docker.

Proyecto final de Introducción a la Programación para Políticas Públicas, construido sobre la Tarea 4. Los cambios respecto a esa entrega están en [`CHANGELOG.md`](CHANGELOG.md).

**Reporte publicado:** <https://alejhdezr96.github.io/progra-tres-tristes-terminales-covidosas/>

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

## Estructura del repositorio

```text
.
├── .github/workflows/
│   └── pages.yml             # publica el sitio en GitHub Pages
├── data/
│   ├── raw/                  # CSV descargados (no se versionan)
│   └── db/                   # base covid.duckdb (no se versiona)
├── pipelines/
│   ├── t01_download_data.sh  # descarga los cuatro CSV
│   └── t02_build_db.sh       # construye las capas raw, clean y model
├── sql/
│   ├── t01_raw.sql
│   ├── t02_clean.sql
│   └── t03_model.sql
├── src/progra/db/
│   ├── mydb.py               # conexión a la base
│   └── consultas.py          # consultas que usan los notebooks
├── notebooks/
│   ├── nb01_estructura_perfilado.ipynb
│   ├── nb02_preguntas_visualizaciones.ipynb
│   └── nb03_exploracion_visualizaciones_pruebas.ipynb
├── evidencias/               # capturas de la verificación en las dos modalidades
├── docs/
│   ├── reporte.qmd           # reporte en Quarto
│   └── imgs/                 # figuras del reporte (se versionan)
├── Dockerfile
├── docker-compose.yml
├── .dockerignore
├── .envrc                    # variable DB y ambiente virtual (sin secretos)
├── _quarto.yml               # configuración del sitio de Quarto
├── index.qmd                 # página de inicio del sitio
├── pyproject.toml
├── uv.lock
├── CHANGELOG.md
└── README.md
```

Los datos y la base no están en el repositorio: se generan con los scripts de `pipelines/`. El notebook 3 guarda las gráficas que se probaron antes de elegir las del análisis; no es necesario correrlo para reproducir el reporte.

## Unidad de observación y capas

En los archivos originales, cada fila es una entidad y cada columna un día. En el análisis, cada fila es una entidad en un día.

| Capa | Script | Qué hace | Tablas y filas |
|---|---|---|---|
| `raw` | `sql/t01_raw.sql` | Carga los cuatro CSV tal como vienen, todo como texto (`all_varchar = true`), lo que conserva el cero a la izquierda de `cve_ent`. | 4 tablas de 33 filas |
| `clean` | `sql/t02_clean.sql` | Nombres de entidad en minúsculas y con guion bajo, población y conteos a `INTEGER`. Sigue en formato ancho. | 4 tablas de 33 filas |
| `model` | `sql/t03_model.sql` | Pasa las cuatro tablas a formato largo (una fila por entidad y día) y las une en `model.covid_diario`. | 1 tabla de 40,704 filas |

## Decisiones de limpieza y advertencias

- **Nombres:** `DISTRITO FEDERAL` pasa a `ciudad_de_mexico` y `MEXICO` a `estado_de_mexico`.
- **Días sin registro:** las cuatro bases no cubren los mismos días. Un día que una base no registró queda vacío (`NULL`), no en cero.
- **Fila nacional:** se excluye de `model`, porque es la suma de las 32 entidades; si se queda, cualquier suma cuenta el país dos veces.
- **Revisión de calidad:** no hay entidades ni días duplicados, celdas vacías, valores no numéricos ni negativos. Los ceros son días sin casos y se conservan.
- **Advertencia:** los casos y las defunciones son los registrados. Dependen de cuántas pruebas se hacían en cada estado y momento, y de si la muerte quedó registrada como COVID.

## Requisitos y versiones

El proyecto se desarrolló y se probó en Ubuntu (WSL2) con estas versiones:

| Herramienta | Versión | Para qué se usa | Modalidad |
|---|---|---|---|
| Bash y `curl` | 5.3 y 8.18 | Correr los scripts y descargar los datos | Sin Docker |
| `uv` | 0.13.1 | Instalar Python y las dependencias del proyecto | Sin Docker |
| Python | 3.12 | Notebooks y paquete `progra` | Sin Docker |
| DuckDB CLI | 2.0.1 | Construir la base de datos | Sin Docker |
| `direnv` | 2.37.1 | Cargar la variable `DB` y el ambiente virtual al entrar al repositorio | Sin Docker |
| Docker y Docker Compose | 29.9 y 5.7 | Construir la imagen y levantar JupyterLab | Con Docker |
| Quarto | 1.11.9 | Renderizar el reporte | Fuera del contenedor, en las dos modalidades |

La CLI de DuckDB debe ser de la misma versión que el paquete `duckdb` de Python (2.0.1), para que la base que construyen los scripts se pueda leer desde los notebooks. El paquete de Python no incluye la CLI: se instala aparte con `curl https://install.duckdb.org | bash`.

Las bibliotecas de Python están fijadas en `uv.lock`.

El `Dockerfile` fija las mismas versiones dentro del contenedor: Python 3.12.15, uv 0.13.1 y DuckDB CLI 2.0.1.

## Cómo reproducir el proyecto

El análisis se puede reproducir de dos formas, con los mismos scripts, notebooks y funciones: con las herramientas instaladas en la computadora (opción A) o con Docker (opción B). Todos los comandos se corren **desde la raíz del repositorio**. Si se corren desde otra carpeta, los scripts no encuentran los archivos SQL.

### Opción A: sin Docker

Requiere las herramientas de *Requisitos y versiones*: `uv`, la CLI de DuckDB, Bash, `curl`, `direnv` y, para el reporte, Quarto.

1. Clonar el repositorio y entrar a él

```bash
git clone git@github.com:AlejHdezR96/progra-tres-tristes-terminales-covidosas.git
cd progra-tres-tristes-terminales-covidosas
```

2. Instalar las dependencias de Python. `--locked` instala exactamente las versiones de `uv.lock`, incluido JupyterLab:

```bash
uv sync --locked
```

3. Instalar la CLI de DuckDB, si no se tiene. El paquete `duckdb` de Python no la incluye:

```bash
curl https://install.duckdb.org | bash
```

4. Configurar el ambiente

```bash
direnv allow
```

`direnv allow` autoriza el `.envrc`, que define la variable `DB` (la ruta de la base, `data/db/covid.duckdb`) y activa el ambiente virtual. Desde ese momento, `direnv` carga ambas cosas cada vez que se entra a la carpeta del repositorio. Sin `direnv`, se puede cargar a mano con `source .envrc`.

5. Descargar los datos y construir la base

```bash
bash pipelines/t01_download_data.sh
bash pipelines/t02_build_db.sh
```

El primer script crea `data/raw` y descarga los cuatro CSV con `curl`. El segundo corre `sql/t01_raw.sql`, `sql/t02_clean.sql` y `sql/t03_model.sql`, en ese orden, sobre la base que indica `DB`, y termina con el mensaje `Base de datos construida correctamente`. Se puede correr sobre una base vacía o repetirse: cada script reemplaza sus tablas.

Para revisar la base, por ejemplo cuántas filas tiene `model` (deben ser 40,704):

```bash
duckdb "$DB" -c "SELECT COUNT(*) FROM model.covid_diario"
```

Si se abre una sesión interactiva con `duckdb "$DB"`, hay que salir con `.quit` antes de abrir los notebooks, para que no haya dos programas usando la base.

6. Abrir JupyterLab y correr los notebooks

```bash
uv run jupyter lab
```

JupyterLab se abre en el navegador. Dentro de `notebooks/`, correr completos (*Run* > *Run All Cells*), en este orden:

   1. `nb01_estructura_perfilado.ipynb`
   2. `nb02_preguntas_visualizaciones.ipynb`

El notebook 2 vuelve a generar las figuras del reporte en `docs/imgs/` (PNG y, para las preguntas 6 y 7, HTML). El notebook 3 es opcional: guarda las gráficas que se probaron antes de elegir las del análisis. Para cerrar JupyterLab, `Ctrl+C` en la terminal.

### Opción B: con Docker

Solo requiere Docker con Docker Compose y una copia del repositorio. No hace falta instalar Python, `uv`, DuckDB ni JupyterLab: la imagen los trae. Docker Desktop debe estar encendido.

1. Clonar el repositorio y entrar a él (igual que en la opción A)

```bash
git clone git@github.com:AlejHdezR96/progra-tres-tristes-terminales-covidosas.git
cd progra-tres-tristes-terminales-covidosas
```

2. Construir la imagen e iniciar el servicio

```bash
docker compose build
docker compose up -d
```

Si cambian las dependencias o el `Dockerfile`, hay que volver a correr `docker compose build`.

3. Descargar los datos y construir la base, con los mismos scripts de la opción A

```bash
docker compose exec analysis bash pipelines/t01_download_data.sh
docker compose exec analysis bash pipelines/t02_build_db.sh
```

Dentro del contenedor no se usa el `.envrc`: la variable `DB` la define `docker-compose.yml`.

Para revisar la base desde el contenedor:

```bash
docker compose exec analysis bash -c 'duckdb "$DB" -c "SELECT COUNT(*) FROM model.covid_diario"'
```

Las comillas simples hacen que `$DB` se lea dentro del contenedor y no en la computadora.

4. Abrir JupyterLab y correr los notebooks

```bash
docker compose logs analysis
```

En los logs aparece una dirección como `http://127.0.0.1:8888/lab?token=...`. Se abre en el navegador; el token es la contraseña de esa sesión y no se comparte. Ahí se corren los mismos notebooks y en el mismo orden que en la opción A. Las figuras que genera el notebook 2 aparecen en `docs/imgs/` de la computadora. Si el puerto 8888 está ocupado, se puede cambiar el de la computadora en `docker-compose.yml` (por ejemplo, `127.0.0.1:8889:8888`).

5. Detener el servicio

```bash
docker compose down
```

El contenedor usa su propio ambiente de Python, en `/opt/venv`, y no el `.venv` local, aunque este se vea dentro de `/app` por el montaje. No hay que abrir la base desde los dos ambientes a la vez: antes de pasar de una opción a la otra, hay que cerrar los kernels y la sesión de `duckdb`.

### Ver el reporte

El reporte está publicado en <https://alejhdezr96.github.io/progra-tres-tristes-terminales-covidosas/>. Cada vez que se integran cambios del reporte o de sus figuras a `main`, GitHub Actions vuelve a generar el sitio y lo publica en GitHub Pages; no corre los notebooks, usa las figuras ya guardadas en `docs/imgs/`.

Para verlo en la computadora (requiere Quarto, fuera de Docker en las dos opciones):

```bash
quarto preview . --port 13002
```

Arma el sitio, con la página de inicio y el reporte, y lo abre en `http://localhost:13002`. Para generarlo sin abrirlo:

```bash
quarto render .
```

El resultado queda en `_site/`, que no se sube al repositorio.

## Verificación de las dos modalidades

Probamos las dos opciones desde un clon nuevo del repositorio, sin datos ni base de datos previos: primero sin Docker y después con Docker. En la carpeta `evidencias/` están las capturas de pantalla de cada paso en las dos modalidades.

## Reporte

El reporte está en `docs/reporte.qmd`.

- **Audiencia:** tomadores de decisiones y personas interesadas en políticas de salud pública que quieran entender cómo se comportó la pandemia en el tiempo y en el territorio.
- **Hallazgos principales:**
  - Los contagios y las muertes no llegaron al mismo tiempo: el día con más casos confirmados fue el 17 de enero de 2022, mientras que las defunciones alcanzaron su máximo en enero de 2021.
  - Los estados con más casos por habitante (la Ciudad de México, Baja California Sur y Colima) también registraron más pruebas negativas: parte de la diferencia entre estados se debe a cuántas pruebas hizo cada uno.
  - El sur ocupa los últimos lugares en casos y en pruebas por habitante, probablemente por subregistro.
  - La ola más grande, la cuarta, fue de las menos letales: 1.3 defunciones por cada 100 casos, contra 12.2 en la primera.
  - Con el tiempo, la pandemia se sincronizó entre estados: en la ola de enero de 2022, los 32 estados tuvieron su pico en las mismas semanas.
  - Los estados que hicieron más pruebas registraron más muertes por habitante (correlación de 0.73), porque donde se probaba más era más probable registrar una muerte como COVID.
  - Los estados que más pesan en el total no siempre son los más afectados por habitante, como el Estado de México.
- **Figuras del reporte,** en `docs/imgs/`, todas generadas por el notebook 2:
  - `P1_Casos_Diarios_Suavizado.png`: casos, defunciones, pruebas negativas y sospechosos por día, con su media móvil de 7 días.
  - `P1_Casos_Diarios_Log.png`: los cuatro indicadores en una misma gráfica, en escala logarítmica.
  - `P2_Indicadores_Tasa100k.png`: los cuatro indicadores por cada 100 mil habitantes, por estado.
  - `P3_Ranking_100k.png`: lugar de cada estado en la tasa de cada indicador.
  - `P4_Olas_Conf_Letal.png`: casos y letalidad por ola.
  - `P5_picos.png`: casos y defunciones por estado y semana, por cada 100 mil habitantes.
  - `P6_Pruebas_Defunciones.html`: pruebas contra defunciones por estado (interactiva).
  - `P7_Treemap_Confirmados.html` y `P7_Treemap_Defunciones.html`: total contra tasa por habitante, por estado (interactivas).

  Las figuras interactivas se guardan como HTML con `fig.write_html` y se insertan en el reporte con un `iframe`; necesitan conexión a internet para cargar plotly.

## Limitaciones conocidas

Las limitaciones de los datos están en la sección *Limitaciones* del reporte.

Sobre la reproducción del proyecto:

- **La descarga depende del portal.** Los datos no se versionan en el repositorio: el script los baja del portal COVID-19 de la SECIHTI. El corte del 25 de junio de 2023 es el final, así que el contenido no cambia, pero si el portal deja de publicar los archivos, la descarga falla.
- **Quarto queda fuera de Docker.** En las dos modalidades, el reporte se renderiza en la computadora, y GitHub Actions lo publica con las figuras que ya están en `docs/imgs/`. Ni Actions ni Docker vuelven a correr los notebooks.
- **Las figuras interactivas necesitan internet.** Las de las preguntas 6 y 7 cargan la biblioteca plotly desde la red; sin conexión, esas tres figuras no se ven.
- **Los notebooks se corren desde su carpeta.** Usan rutas relativas (`../docs/imgs/`), así que deben abrirse desde `notebooks/`, como lo hacen JupyterLab y VS Code.

## Reflexión

**¿Qué fue lo más difícil?** Decidir dónde empieza y termina una ola: no hay una definición única, y cualquier criterio necesitaba un número de corte que tuvimos que justificar con los propios datos para que no fuera arbitrario. También fue difícil separar lo que pasó de lo que se midió: los casos y las muertes registradas dependen de cuántas pruebas se hacían, y eso cambió entre estados y a lo largo del tiempo, así que varias diferencias que parecían claras podían deberse a la forma de medir.

**¿Qué hallazgo es más sólido y cuál más frágil?** El más sólido es el momento en que ocurrieron los picos: que en enero de 2022 los 32 estados tuvieran su pico en las mismas semanas, y que el máximo de defunciones llegara un año antes que el de casos. La falta de pruebas afecta sobre todo cuántos casos se registran, no cuándo suben y bajan, así que las fechas resisten mejor ese problema. El más frágil es el orden de los estados por casos por cada 100 mil habitantes: depende mucho de cuántas pruebas hacía cada uno (la Ciudad de México hizo casi 25 veces más que Chiapas por habitante), así que una tasa alta puede reflejar más contagios o simplemente mejor medición.

**¿Qué cambiaríamos con más tiempo?** Cruzaríamos esta base con otras fuentes: los datos abiertos de la Secretaría de Salud, con información de cada caso, como edad y comorbilidades; los registros de instituciones de salud como el IMSS y el ISSSTE; y las estadísticas de defunciones y la información demográfica del INEGI. Con eso podríamos explicar mejor las diferencias entre estados e incluso construir un modelo propio para estimar cuántos contagios y muertes no quedaron registrados.

## Uso de inteligencia artificial

Los scripts `sql/t02_clean.sql` y `sql/t03_model.sql` se elaboraron con apoyo de la IA (Claude). El equipo definió qué debía hacer cada capa y tomó las decisiones de diseño: dejar `clean` en formato ancho con tipos y nombres estandarizados, pasar a formato largo en `model`, registrar como `NULL` los días sin levantamiento en lugar de ponerlos en cero, y excluir la fila nacional para no contar el país dos veces. Con esas indicaciones, la IA propuso el código; el equipo lo revisó, lo probó y verificó sus resultados (conteos por capa, ausencia de duplicados y que los totales coincidieran con la fila nacional).

De igual forma, se utilizó la IA con la finalidad de completar el documento `consultas.py`, que posteriormente el equipo revisó y probó en los notebooks. 

Recurrimos a este apoyo porque la transformación que necesitaban estos datos requería herramientas de SQL que todavía no habíamos trabajado a fondo en el curso, como `UNPIVOT`, la selección de columnas con `COLUMNS(...)`, la conversión de fechas con `strptime` y las consultas con `WITH`. Esto nos permitió avanzar con el análisis y, a la vez, entender cómo funcionan estas herramientas.

En el proyecto final usamos la misma herramienta. Las gráficas interactivas de plotly no se podían insertar en el reporte como las demás, porque no son imágenes sino páginas que se dibujan en el navegador: guardarlas como PNG requería instalar otras herramientas y les quitaba lo interactivo, y Quarto no lograba mostrarlas a partir de la salida del notebook. Con apoyo de la IA probamos esas opciones y llegamos a la solución: guardar cada gráfica como un archivo HTML con fig.write_html, insertarlo en el reporte con un iframe y agregar una excepción en el .gitignore para que esos archivos se versionen.

También le pedimos a la IA que acomodara la estructura del repositorio de este README con el mismo formato de árbol que usa la profesora en la consigna del proyecto, para que se leyera con más claridad.

Adicionalmente nos apoyamos de Claude para modificar el `Dockerfile` para que nos ayudara a fijar las versiones de Python, uv y la CLI de DuckDB para que fueran las mismas que usamos sin Docker con el fin de asegurar la reproducibilidad.

Por último, usamos la IA para darle formato a este README.