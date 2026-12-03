import pandas as pd
import sqlalchemy as sa
from datetime import datetime

engine = sa.create_engine(
    "mssql+pyodbc://@DESKTOP-D2BUDK9\\SQLEXPRESS/DataSalud"
    "?driver=ODBC+Driver+17+for+SQL+Server&trusted_connection=yes"
)
log = []

def registrar(paso, filas):
    log.append((datetime.now(), paso, filas))
    print(f"{datetime.now():%H:%M:%S} | {paso} | {filas} filas")

df = pd.read_sql("SELECT * FROM dbo.caso_eq", engine)
registrar("extraer dbo.caso_eq", len(df))

df["sexo"] = df["sexo"].fillna("D")
df["grupo_etario"] = pd.cut(
    df["edad"], bins=[-1, 0.99, 4, 14, 29, 59, 200],
    labels=["<1", "1-4", "5-14", "15-29", "30-59", "60+"]
).astype(str).replace("nan", "SIN DATO")
registrar("transformar (sexo y grupo etario)", len(df))

dims = {
    "dw.dim_tiempo": df[["ano", "semana"]].drop_duplicates(),
    "dw.dim_ubicacion": df[["departamento", "provincia", "distrito"]].drop_duplicates(),
    "dw.dim_enfermedad": df[["origen", "enfermedad"]].drop_duplicates(subset=["enfermedad"]),
    "dw.dim_demografia": df[["sexo", "grupo_etario"]].drop_duplicates(),
}
claves = {
    "dw.dim_tiempo": ["ano", "semana"],
    "dw.dim_ubicacion": ["departamento", "provincia", "distrito"],
    "dw.dim_enfermedad": ["enfermedad"],
    "dw.dim_demografia": ["sexo", "grupo_etario"],
}
sks = {
    "dw.dim_tiempo": "sk_tiempo",
    "dw.dim_ubicacion": "sk_ubicacion",
    "dw.dim_enfermedad": "sk_enfermedad",
    "dw.dim_demografia": "sk_demografia",
}

with engine.begin() as con:
    con.exec_driver_sql("DELETE FROM dw.fact_casos")
    for tabla in dims:
        con.exec_driver_sql(f"DELETE FROM {tabla}")
    for tabla, d in dims.items():
        d.to_sql(tabla.split(".")[1], con, schema="dw", if_exists="append", index=False)
        registrar(f"cargar {tabla}", len(d))

hechos = df.groupby(["ano", "semana", "departamento", "provincia", "distrito",
                     "enfermedad", "sexo", "grupo_etario"], as_index=False)["casos"].sum()
for tabla, cols in claves.items():
    llaves = pd.read_sql(f"SELECT {', '.join(cols)}, {sks[tabla]} FROM {tabla}", engine)
    hechos = hechos.merge(llaves, on=cols, how="left")

fact = hechos[["sk_tiempo", "sk_ubicacion", "sk_enfermedad", "sk_demografia", "casos"]]
with engine.begin() as con:
    fact.to_sql("fact_casos", con, schema="dw", if_exists="append", index=False, chunksize=10000)
registrar("cargar dw.fact_casos", len(fact))

pd.DataFrame(log, columns=["hora", "paso", "filas"]).to_csv("log_etl.csv", index=False)
print("Listo. Log guardado en log_etl.csv")