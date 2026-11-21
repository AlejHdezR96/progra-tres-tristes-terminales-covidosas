-- Capa clean: formatos y tipos, todavía en formato ancho
-- (una fila por entidad y una columna por día).
--   * cve_ent se queda como texto para conservar el cero a la izquierda ('01').
--   * Las entidades van en minúsculas y con guion bajo en lugar de espacios.
--   * DISTRITO FEDERAL pasa a ciudad_de_mexico y MEXICO a estado_de_mexico.
--   * La población y los conteos diarios pasan a INTEGER.
--   * Revisión previa sobre raw (detalle en nb01): sin entidades ni días
--     duplicados, sin celdas vacías ni valores no numéricos. Los ceros son
--     días sin casos y se conservan.

CREATE SCHEMA IF NOT EXISTS clean;

-- Confirmados
CREATE OR REPLACE TABLE clean.covid_confirmados AS
SELECT
    cve_ent,
    CASE lower(replace(trim(nombre), ' ', '_'))
        WHEN 'distrito_federal' THEN 'ciudad_de_mexico'
        WHEN 'mexico' THEN 'estado_de_mexico'
        ELSE lower(replace(trim(nombre), ' ', '_'))
    END AS entidad,
    poblacion::INTEGER AS poblacion,
    COLUMNS(* EXCLUDE (cve_ent, poblacion, nombre))::INTEGER
FROM raw.covid_confirmados;

-- Defunciones
CREATE OR REPLACE TABLE clean.covid_defunciones AS
SELECT
    cve_ent,
    CASE lower(replace(trim(nombre), ' ', '_'))
        WHEN 'distrito_federal' THEN 'ciudad_de_mexico'
        WHEN 'mexico' THEN 'estado_de_mexico'
        ELSE lower(replace(trim(nombre), ' ', '_'))
    END AS entidad,
    poblacion::INTEGER AS poblacion,
    COLUMNS(* EXCLUDE (cve_ent, poblacion, nombre))::INTEGER
FROM raw.covid_defunciones;

-- Negativos
CREATE OR REPLACE TABLE clean.covid_negativos AS
SELECT
    cve_ent,
    CASE lower(replace(trim(nombre), ' ', '_'))
        WHEN 'distrito_federal' THEN 'ciudad_de_mexico'
        WHEN 'mexico' THEN 'estado_de_mexico'
        ELSE lower(replace(trim(nombre), ' ', '_'))
    END AS entidad,
    poblacion::INTEGER AS poblacion,
    COLUMNS(* EXCLUDE (cve_ent, poblacion, nombre))::INTEGER
FROM raw.covid_negativos;

-- Sospechosos
CREATE OR REPLACE TABLE clean.covid_sospechosos AS
SELECT
    cve_ent,
    CASE lower(replace(trim(nombre), ' ', '_'))
        WHEN 'distrito_federal' THEN 'ciudad_de_mexico'
        WHEN 'mexico' THEN 'estado_de_mexico'
        ELSE lower(replace(trim(nombre), ' ', '_'))
    END AS entidad,
    poblacion::INTEGER AS poblacion,
    COLUMNS(* EXCLUDE (cve_ent, poblacion, nombre))::INTEGER
FROM raw.covid_sospechosos;