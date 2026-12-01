# Changelog

Correcciones al proyecto de la Tarea 4 a partir de la retroalimentación de la profesora.

- **Retroalimentación:** la gráfica de casos diarios mostraba caídas que distraían de la tendencia.
  - **Cambio:** se agruparon los casos por semana, lo que suaviza las caídas de los días sin registro.
  - **Estado:** pendiente (Lesli).

- **Retroalimentación:** faltaba un notebook con los gráficos de prueba.
  - **Cambio:** cada integrante agregó un notebook de exploración (`nb03_exploracion_visualizaciones_<nombre>.ipynb`) con los gráficos que se probaron antes de elegir los del análisis. Posteriormente todos se integrarán en un mismo documento con un pull request.
  - **Estado:** pendiente (los tres).

- **Retroalimentación:** las gráficas de confirmados y defunciones por estado estaban separadas.
  - **Cambio:** se combinaron en una sola gráfica de barras por estado, con confirmados y defunciones en la misma barra.
  - **Estado:** pendiente (Lesli).

- **Retroalimentación:** en la dispersión de pruebas contra muertes por estado las etiquetas se enciman y no se entiende.
  - **Cambio:** se rehízo con plotly, que muestra el nombre del estado al pasar el cursor en lugar de imprimir todas las etiquetas.
  - **Estado:** pendiente (Carlos).

- **Retroalimentación:** los notebooks repetían el código de conexión a la base.
  - **Cambio:** se creó en `src/` una función que se conecta a `covid.duckdb` y devuelve un DataFrame; el `nb01` y el `nb02` la importan en lugar de repetir el bloque `with duckdb.connect(...)`.
  - **Estado:** pendiente (Manuel).