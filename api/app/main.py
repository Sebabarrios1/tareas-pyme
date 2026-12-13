"""
API de tareas para la mini plataforma de la pyme.

Maneja tareas con tres estados (ToDo, Doing, Done) y genera reportes simples.
La conexión a PostgreSQL se configura con variables de entorno que define
docker-compose.yml (nunca hay contraseñas escritas en el código).
"""

import csv
import io
import os
import socket
from contextlib import asynccontextmanager
from enum import Enum

from fastapi import FastAPI, HTTPException, Query, Response
from psycopg.rows import dict_row
from psycopg_pool import ConnectionPool
from pydantic import BaseModel, Field


def _dsn() -> str:
    """Arma la cadena de conexión a partir de variables de entorno."""
    return (
        f"host={os.getenv('DB_HOST', 'db')} "
        f"port={os.getenv('DB_PORT', '5432')} "
        f"dbname={os.environ['DB_NAME']} "
        f"user={os.environ['DB_USER']} "
        f"password={os.environ['DB_PASSWORD']}"
    )


pool: ConnectionPool | None = None


@asynccontextmanager
async def lifespan(_app: FastAPI):
    global pool
    # El pool reintenta la conexión si la base todavía no está lista.
    pool = ConnectionPool(_dsn(), min_size=1, max_size=5, open=True,
                          kwargs={"row_factory": dict_row})
    yield
    pool.close()


app = FastAPI(
    title="Tareas Pyme API",
    version="1.0.0",
    description="Backend de la mini plataforma interna de tareas (TP Docker Compose).",
    lifespan=lifespan,
)


# ----------------------------- Modelos ---------------------------------

class Estado(str, Enum):
    todo = "ToDo"
    doing = "Doing"
    done = "Done"


class TareaIn(BaseModel):
    titulo: str = Field(min_length=1, max_length=120)
    descripcion: str = ""
    responsable: str = Field(default="", max_length=80)
    estado: Estado = Estado.todo


class TareaUpdate(BaseModel):
    titulo: str | None = Field(default=None, min_length=1, max_length=120)
    descripcion: str | None = None
    responsable: str | None = Field(default=None, max_length=80)
    estado: Estado | None = None


class CambioEstado(BaseModel):
    estado: Estado


COLUMNAS = "id, titulo, descripcion, responsable, estado, creada_en, actualizada_en"


def _db():
    assert pool is not None
    return pool.connection()


def _no_encontrada(tarea_id: int):
    raise HTTPException(status_code=404, detail=f"La tarea {tarea_id} no existe")


# ----------------------------- Salud -----------------------------------

@app.get("/health", tags=["salud"])
def health():
    """Verifica que la API esté viva y que llegue a la base de datos."""
    try:
        with _db() as conn:
            version = conn.execute("SELECT version() AS v").fetchone()["v"]
    except Exception as exc:  # noqa: BLE001
        raise HTTPException(status_code=503, detail=f"Sin conexión a la base: {exc}")
    return {
        "status": "ok",
        "contenedor": socket.gethostname(),  # útil para la evidencia del despliegue
        "base_de_datos": version.split(",")[0],
    }


# ----------------------------- Tareas (CRUD) ---------------------------

@app.get("/tareas", tags=["tareas"])
def listar_tareas(estado: Estado | None = Query(default=None)):
    with _db() as conn:
        if estado:
            filas = conn.execute(
                f"SELECT {COLUMNAS} FROM tareas WHERE estado = %s ORDER BY id",
                (estado.value,),
            ).fetchall()
        else:
            filas = conn.execute(f"SELECT {COLUMNAS} FROM tareas ORDER BY id").fetchall()
    return filas


@app.get("/tareas/{tarea_id}", tags=["tareas"])
def obtener_tarea(tarea_id: int):
    with _db() as conn:
        fila = conn.execute(
            f"SELECT {COLUMNAS} FROM tareas WHERE id = %s", (tarea_id,)
        ).fetchone()
    if not fila:
        _no_encontrada(tarea_id)
    return fila


@app.post("/tareas", status_code=201, tags=["tareas"])
def crear_tarea(tarea: TareaIn):
    with _db() as conn:
        fila = conn.execute(
            f"""INSERT INTO tareas (titulo, descripcion, responsable, estado)
                VALUES (%s, %s, %s, %s) RETURNING {COLUMNAS}""",
            (tarea.titulo, tarea.descripcion, tarea.responsable, tarea.estado.value),
        ).fetchone()
    return fila


@app.put("/tareas/{tarea_id}", tags=["tareas"])
def actualizar_tarea(tarea_id: int, cambios: TareaUpdate):
    datos = cambios.model_dump(exclude_none=True)
    if not datos:
        raise HTTPException(status_code=400, detail="No se envió ningún campo para actualizar")
    if "estado" in datos:
        datos["estado"] = datos["estado"].value
    # Los nombres de columna salen del modelo (lista fija), no del usuario.
    set_sql = ", ".join(f"{col} = %s" for col in datos)
    with _db() as conn:
        fila = conn.execute(
            f"""UPDATE tareas SET {set_sql}, actualizada_en = now()
                WHERE id = %s RETURNING {COLUMNAS}""",
            (*datos.values(), tarea_id),
        ).fetchone()
    if not fila:
        _no_encontrada(tarea_id)
    return fila


@app.patch("/tareas/{tarea_id}/estado", tags=["tareas"])
def cambiar_estado(tarea_id: int, cambio: CambioEstado):
    with _db() as conn:
        fila = conn.execute(
            f"""UPDATE tareas SET estado = %s, actualizada_en = now()
                WHERE id = %s RETURNING {COLUMNAS}""",
            (cambio.estado.value, tarea_id),
        ).fetchone()
    if not fila:
        _no_encontrada(tarea_id)
    return fila


@app.delete("/tareas/{tarea_id}", status_code=204, tags=["tareas"])
def borrar_tarea(tarea_id: int):
    with _db() as conn:
        borradas = conn.execute("DELETE FROM tareas WHERE id = %s", (tarea_id,)).rowcount
    if not borradas:
        _no_encontrada(tarea_id)
    return Response(status_code=204)


# ----------------------------- Reportes --------------------------------

@app.get("/reportes/resumen", tags=["reportes"])
def reporte_resumen():
    """Cantidad de tareas por estado y por responsable."""
    with _db() as conn:
        por_estado = conn.execute(
            "SELECT estado, COUNT(*) AS cantidad FROM tareas GROUP BY estado"
        ).fetchall()
        por_responsable = conn.execute(
            """SELECT COALESCE(NULLIF(responsable, ''), '(sin asignar)') AS responsable,
                      COUNT(*) FILTER (WHERE estado = 'ToDo')  AS todo,
                      COUNT(*) FILTER (WHERE estado = 'Doing') AS doing,
                      COUNT(*) FILTER (WHERE estado = 'Done')  AS done,
                      COUNT(*) AS total
               FROM tareas GROUP BY 1 ORDER BY total DESC, 1"""
        ).fetchall()
    conteo = {e.value: 0 for e in Estado}
    conteo.update({f["estado"]: f["cantidad"] for f in por_estado})
    total = sum(conteo.values())
    return {
        "total": total,
        "por_estado": conteo,
        "porcentaje_completado": round(conteo["Done"] * 100 / total, 1) if total else 0.0,
        "por_responsable": por_responsable,
    }


@app.get("/reportes/tareas.csv", tags=["reportes"])
def reporte_csv():
    """Exporta todas las tareas en CSV (se abre directo con Excel)."""
    with _db() as conn:
        filas = conn.execute(f"SELECT {COLUMNAS} FROM tareas ORDER BY id").fetchall()
    buffer = io.StringIO()
    writer = csv.writer(buffer, delimiter=";")
    writer.writerow(["id", "titulo", "descripcion", "responsable", "estado",
                     "creada_en", "actualizada_en"])
    for f in filas:
        writer.writerow([f["id"], f["titulo"], f["descripcion"], f["responsable"],
                         f["estado"], f["creada_en"].isoformat(),
                         f["actualizada_en"].isoformat()])
    # BOM UTF-8 para que Excel muestre bien los acentos.
    return Response(
        content="﻿" + buffer.getvalue(),
        media_type="text/csv; charset=utf-8",
        headers={"Content-Disposition": 'attachment; filename="tareas.csv"'},
    )
