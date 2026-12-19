"""Carga el CSV de ventas a una base SQLite.

Uso:
    python cargar_datos.py

Lee datos/ventas.csv, crea la tabla `ventas` (borrando la anterior si existe)
e inserta todas las filas. Al terminar imprime un resumen para verificar.
"""

import csv
import sqlite3
from pathlib import Path

BASE_DIR = Path(__file__).parent
CSV_PATH = BASE_DIR / "datos" / "ventas.csv"
DB_PATH = BASE_DIR / "ventas.db"


def cargar() -> None:
    with open(CSV_PATH, encoding="utf-8") as fh:
        filas = list(csv.DictReader(fh))

    conn = sqlite3.connect(DB_PATH)
    try:
        cur = conn.cursor()
        # Empezamos de cero cada vez: así el script es repetible.
        cur.execute("DROP TABLE IF EXISTS ventas")
        cur.execute(
            """
            CREATE TABLE ventas (
                id             INTEGER PRIMARY KEY AUTOINCREMENT,
                fecha          TEXT    NOT NULL,  -- formato YYYY-MM-DD
                region         TEXT    NOT NULL,
                vendedor       TEXT    NOT NULL,
                categoria      TEXT    NOT NULL,
                producto       TEXT    NOT NULL,
                cantidad       INTEGER NOT NULL,
                precio_unitario REAL   NOT NULL,
                total          REAL    NOT NULL
            )
            """
        )
        cur.executemany(
            """
            INSERT INTO ventas (fecha, region, vendedor, categoria, producto,
                                cantidad, precio_unitario, total)
            VALUES (:fecha, :region, :vendedor, :categoria, :producto,
                    :cantidad, :precio_unitario, :total)
            """,
            [
                {
                    "fecha": f["fecha"].strip(),
                    "region": f["region"].strip(),
                    "vendedor": f["vendedor"].strip(),
                    "categoria": f["categoria"].strip(),
                    "producto": f["producto"].strip(),
                    "cantidad": int(f["cantidad"]),
                    "precio_unitario": float(f["precio_unitario"]),
                    "total": float(f["total"]),
                }
                for f in filas
            ],
        )
        conn.commit()

        # Resumen de verificación
        total_filas, total_monto = cur.execute(
            "SELECT COUNT(*), SUM(total) FROM ventas"
        ).fetchone()
        print(f"OK - {total_filas} ventas cargadas en {DB_PATH.name}")
        print(f"OK - Monto total: ${total_monto:,.0f} CLP")
    finally:
        conn.close()


if __name__ == "__main__":
    cargar()