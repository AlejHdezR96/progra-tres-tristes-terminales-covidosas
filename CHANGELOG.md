# Changelog

Correcciones al proyecto de la Tarea 4 a partir de la retroalimentación de la profesora y de lo que pide el proyecto final.

| Retroalimentación | Cambio realizado |
|---|---|
| La gráfica de casos diarios mostraba caídas que distraían de la tendencia. | Se agregó la media móvil de 7 días sobre el valor diario, lo que suaviza las caídas de los días sin registro, y una segunda gráfica con los cuatro indicadores en escala logarítmica para comparar sus olas. |
| Faltaba un notebook con los gráficos de prueba. | Se agregó `nb03_exploracion_visualizaciones_pruebas.ipynb`, que une en un solo notebook los gráficos que Carlos y Lesli probaron antes de elegir los del análisis. |
| Las gráficas de confirmados y defunciones por estado estaban separadas. | Se combinaron en una sola gráfica de barras por estado con los cuatro indicadores, en tasa por cada 100 mil habitantes y con la tasa nacional de referencia. |
| En la dispersión de pruebas contra muertes por estado, las etiquetas se enciman y no se entiende. | Se rehízo con plotly: muestra el nombre del estado al pasar el cursor, el tamaño del punto indica la población y se incluye en el reporte como figura interactiva. |
| Los notebooks repetían el código de conexión a la base. | Se creó el paquete `src/progra/db/` con la conexión (`mydb.py`) y las consultas (`consultas.py`: `cargar_modelo` y `cargar_tabla`). Los tres notebooks las importan y ya no abren la base por su cuenta. |
| El proyecto final pide no limitarse a cinco preguntas ni a gráficas univariadas. | El notebook 2 pasó a siete preguntas, con comparaciones entre variables: los cuatro indicadores por estado, el lugar de cada estado en cada tasa, pruebas contra defunciones y el peso de cada estado en el total contra su tasa por habitante (treemaps). |
| El reporte debe usar las figuras de la versión final del análisis. | El reporte incluye las nueve figuras del notebook 2, con resumen ejecutivo, conclusiones y limitaciones actualizados, y se borraron de `docs/imgs/` las figuras que ya no se generan. |

## Uso de inteligencia artificial

El equipo redactó este registro a partir de la retroalimentación de la profesora. Después se le pidió a la IA (Claude) pasarlo a formato de tabla; el equipo revisó la versión final.