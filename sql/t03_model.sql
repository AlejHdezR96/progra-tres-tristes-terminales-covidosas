-- Capa model: tablas pensadas para responder las preguntas del análisis.
--
-- model.covid_diario
--   Qué representa una fila: una entidad en un día.
--   Para qué sirve: es la base de todas las preguntas; las tasas, semanas,
--   olas y comparaciones entre estados se calculan a partir de ella.
--   Decisiones:
--     * Las cuatro tablas de clean pasan a formato largo (tidy): la fecha
--       deja de ser nombre de columna y se vuelve una columna DATE.
--     * Se unen por entidad y fecha. Las bases no cubren los mismos días
--       (confirmados empieza el 26-02-2020, defunciones el 17-03-2020 y
--       termina el 23-06-2023); un día que una base no registra queda en
--       NULL, no en 0, porque no hubo levantamiento de información.
--     * Se excluye la fila Nacional (cve_ent = '000'): es la suma exacta de
--       las 32 entidades y, si se queda, cualquier SUM cuenta el país dos
--       veces. El total nacional se obtiene con SUM sobre las entidades.

CREATE SCHEMA IF NOT EXISTS model;

CREATE OR REPLACE TABLE model.covid_diario AS
WITH
-- 1. Formato largo: una fila por entidad y día en cada base
confirmados AS (
    SELECT * FROM (
        UNPIVOT clean.covid_confirmados
        ON COLUMNS(* EXCLUDE (cve_ent, entidad, poblacion))
        INTO NAME fecha VALUE confirmados
    )
),
defunciones AS (
    SELECT * FROM (
        UNPIVOT clean.covid_defunciones
        ON COLUMNS(* EXCLUDE (cve_ent, entidad, poblacion))
        INTO NAME fecha VALUE defunciones
    )
),
negativos AS (
    SELECT * FROM (
        UNPIVOT clean.covid_negativos
        ON COLUMNS(* EXCLUDE (cve_ent, entidad, poblacion))
        INTO NAME fecha VALUE negativos
    )
),
sospechosos AS (
    SELECT * FROM (
        UNPIVOT clean.covid_sospechosos
        ON COLUMNS(* EXCLUDE (cve_ent, entidad, poblacion))
        INTO NAME fecha VALUE sospechosos
    )
),
-- 2. Todas las combinaciones de entidad y día que aparecen en alguna base
llaves AS (
    SELECT cve_ent, entidad, poblacion, fecha FROM confirmados
    UNION
    SELECT cve_ent, entidad, poblacion, fecha FROM defunciones
    UNION
    SELECT cve_ent, entidad, poblacion, fecha FROM negativos
    UNION
    SELECT cve_ent, entidad, poblacion, fecha FROM sospechosos
)
-- 3. A cada combinación se le pegan los cuatro indicadores
SELECT
    l.cve_ent,
    l.entidad,
    l.poblacion,
    strptime(l.fecha, '%d-%m-%Y')::DATE AS fecha,
    c.confirmados,
    d.defunciones,
    n.negativos,
    s.sospechosos
FROM llaves AS l
LEFT JOIN confirmados AS c ON c.cve_ent = l.cve_ent AND c.fecha = l.fecha
LEFT JOIN defunciones AS d ON d.cve_ent = l.cve_ent AND d.fecha = l.fecha
LEFT JOIN negativos   AS n ON n.cve_ent = l.cve_ent AND n.fecha = l.fecha
LEFT JOIN sospechosos AS s ON s.cve_ent = l.cve_ent AND s.fecha = l.fecha
WHERE l.cve_ent <> '000'
ORDER BY l.cve_ent, fecha;
