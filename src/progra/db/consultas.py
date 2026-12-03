"""Consultas a la base de COVID-19 que usan los notebooks."""

import pandas as pd

from progra.db.mydb import myquery

ESQUEMAS = ["raw", "clean"]
INDICADORES = ["confirmados", "defunciones", "negativos", "sospechosos"]


def cargar_modelo() -> pd.DataFrame:
    """Devuelve la tabla model.covid_diario: una fila por entidad y día."""
    return myquery("SELECT * FROM model.covid_diario")


def cargar_tabla(esquema: str, indicador: str) -> pd.DataFrame:
    """Devuelve una tabla en formato ancho (una fila por entidad y una columna por día).

    Parámetros:
        esquema: "raw" (datos originales) o "clean" (datos limpios).
        indicador: "confirmados", "defunciones", "negativos" o "sospechosos".
    """
    if esquema not in ESQUEMAS or indicador not in INDICADORES:
        raise ValueError(f"Usa un esquema de {ESQUEMAS} y un indicador de {INDICADORES}")
    return myquery(f"SELECT * FROM {esquema}.covid_{indicador}")
