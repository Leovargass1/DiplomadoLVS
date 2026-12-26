import os
import sqlite3
import pandas as pd
from fastapi import FastAPI
from fastapi.middleware.cors import CORSMiddleware

app = FastAPI()
app.add_middleware(CORSMiddleware, allow_origins=["*"], allow_methods=["*"], allow_headers=["*"])

DB_PATH = os.path.join(os.path.dirname(__file__), "clinica.db")

def leer_datos(excluir_atipico: bool = False):
    conn = sqlite3.connect(DB_PATH)
    df = pd.read_sql("SELECT * FROM maestro", conn)
    total_inscritos = pd.read_sql("SELECT COUNT(*) as n FROM pacientes", conn)["n"][0]
    conn.close()
    if excluir_atipico:
        df = df[df["id_paciente"] != "PK-03192"]
    return df, int(total_inscritos)

@app.get("/p4/resumen")
def resumen(excluir_atipico: bool = False):
    df, total_inscritos = leer_datos(excluir_atipico)
    conteo = df["id_paciente"].value_counts()
    acumulado = conteo.cumsum() / len(df)
    pacientes_80 = int((acumulado <= 0.80).sum() + 1)
    return {
        "total_atenciones": int(len(df)),
        "pacientes_activos": int(len(conteo)),
        "total_inscritos": total_inscritos,
        "pacientes_concentran_80": pacientes_80,
        "porcentaje_activos_80": round((pacientes_80 / len(conteo)) * 100, 1),
    }

@app.get("/p4/pareto")
def pareto(excluir_atipico: bool = False):
    df, _ = leer_datos(excluir_atipico)
    top = df["id_paciente"].value_counts().head(25).reset_index()
    top.columns = ["id_paciente", "atenciones"]
    top["porcentaje_acumulado"] = (top["atenciones"].cumsum() / len(df) * 100).round(1)
    return top.to_dict(orient="records")

@app.get("/p4/cronicos")
def cronicos(excluir_atipico: bool = False):
    df, _ = leer_datos(excluir_atipico)
    es_cronico = df[["hipertension", "diabetes", "asma"]].astype(str).apply(lambda x: x.str.lower().isin(["1", "true"])).any(axis=1)
    df["grupo"] = es_cronico.map({True: "Con Patología Crónica", False: "Sin Patología Crónica"})
    res = df.groupby("grupo").agg(total_atenciones=("id_atencion", "count"), pacientes_unicos=("id_paciente", "nunique")).reset_index()
    res["promedio_por_paciente"] = (res["total_atenciones"] / res["pacientes_unicos"]).round(1)
    return res.to_dict(orient="records")