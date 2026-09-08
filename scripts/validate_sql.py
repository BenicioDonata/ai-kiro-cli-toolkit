#!/usr/bin/env python3
"""
validate_sql.py - Valida un DDL .sql contra un PostgreSQL efimero en Docker.

Objetivo: detectar errores de sintaxis / tipos / constraints ANTES de crear la TC en Jira,
delegando la validacion a un Postgres real (no a la interpretacion de Kiro).

Uso:
    python validate_sql.py <ruta.sql> [--keep] [--image postgres:16-alpine]

Que valida:
  - Sintaxis del DDL (CREATE TABLE, ALTER, INDEX, CHECK, funciones fn_*).
  - Tipos de datos, PK, UNIQUE, CHECK propios del script.

Que NO puede validar (y lo reporta, no falla):
  - FK a tablas EXTERNAS que no existen en la base efimera (users, dms_*, acm_awr_* ya en prod).
    El script las detecta y, en modo por defecto, crea STUBS minimos para que la FK no rompa
    (tabla con solo su PK). Asi el CREATE del script bajo prueba se puede ejecutar igual.
  - Reglas de negocio (eso es del dev/QA).

Estrategia:
  1. Levanta un contenedor postgres efimero.
  2. Precarga stubs: funcion udf_super_admin_user_id() y tablas referenciadas por FK que no
     esten definidas en el propio .sql (solo su PK, tipo INTEGER GENERATED / con PK).
  3. Corre el .sql dentro del contenedor con psql -v ON_ERROR_STOP=1.
  4. Reporta OK o el primer error de Postgres (con contexto).
  5. Limpia el contenedor (salvo --keep).

Requisitos: Docker corriendo. Imagen postgres (se baja la primera vez).
"""

import argparse
import re
import subprocess
import sys
import time
import uuid
from pathlib import Path

STUB_FUNCTIONS = """
-- Stub de funcion de auditoria usada en precargas
CREATE OR REPLACE FUNCTION udf_super_admin_user_id() RETURNS INTEGER AS $$
  SELECT 1;
$$ LANGUAGE sql;
"""


def run(cmd, **kw):
    return subprocess.run(cmd, capture_output=True, text=True, **kw)


def extract_defined_tables(sql: str):
    """Tablas que el propio .sql CREA (no necesitan stub)."""
    return set(
        m.lower()
        for m in re.findall(r'CREATE TABLE\s+(?:IF NOT EXISTS\s+)?"?([a-zA-Z0-9_.]+)"?', sql, re.IGNORECASE)
    )


def extract_fk_targets(sql: str):
    """Tablas REFERENCES (destino de FK)."""
    return set(
        m.lower()
        for m in re.findall(r'REFERENCES\s+"?([a-zA-Z0-9_.]+)"?\s*\(', sql, re.IGNORECASE)
    )


def extract_fk_target_columns(sql: str):
    """Mapa tabla_destino -> columna PK referenciada (para armar el stub con la PK correcta)."""
    out = {}
    for tbl, col in re.findall(
        r'REFERENCES\s+"?([a-zA-Z0-9_.]+)"?\s*\(\s*"?([a-zA-Z0-9_]+)"?\s*\)', sql, re.IGNORECASE
    ):
        out.setdefault(tbl.lower(), col.lower())
    return out


def build_stubs(sql: str) -> str:
    defined = extract_defined_tables(sql)
    targets = extract_fk_targets(sql)
    cols = extract_fk_target_columns(sql)
    external = sorted(targets - defined)
    if not external:
        return ""
    lines = ["-- Stubs de tablas externas referenciadas por FK (solo PK, para validar el DDL)"]
    for tbl in external:
        pk = cols.get(tbl, tbl.split(".")[-1] + "_id")
        lines.append(
            f'CREATE TABLE IF NOT EXISTS {tbl} ("{pk}" INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY);'
        )
    return "\n".join(lines) + "\n"


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("sql", help="Ruta al .sql a validar")
    ap.add_argument("--keep", action="store_true", help="No borrar el contenedor al terminar")
    ap.add_argument("--image", default="postgres:16-alpine", help="Imagen de Postgres")
    args = ap.parse_args()

    sql_path = Path(args.sql).resolve()
    if not sql_path.exists():
        print(f"ERROR: no existe {sql_path}")
        sys.exit(2)

    sql = sql_path.read_text(encoding="utf-8")
    stubs = build_stubs(sql)
    external_note = ""
    if stubs:
        ext = sorted(extract_fk_targets(sql) - extract_defined_tables(sql))
        external_note = (
            "NOTA: se crearon STUBS (solo PK) para tablas externas referenciadas por FK "
            "(no verificables sin el esquema real):\n  - " + "\n  - ".join(ext)
        )

    name = f"pgvalidate_{uuid.uuid4().hex[:8]}"
    print(f"[1/4] Levantando Postgres efimero ({args.image}) contenedor={name} ...")
    up = run([
        "docker", "run", "-d", "--name", name,
        "-e", "POSTGRES_PASSWORD=postgres",
        "-e", "POSTGRES_DB=validate",
        args.image,
    ])
    if up.returncode != 0:
        print("ERROR al levantar el contenedor:\n", up.stderr)
        sys.exit(2)

    try:
        # esperar readiness
        print("[2/4] Esperando readiness de Postgres ...")
        ready = False
        for _ in range(30):
            chk = run(["docker", "exec", name, "pg_isready", "-U", "postgres", "-d", "validate"])
            if chk.returncode == 0 and "accepting connections" in chk.stdout:
                ready = True
                break
            time.sleep(1)
        if not ready:
            print("ERROR: Postgres no quedo listo a tiempo.")
            sys.exit(2)

        # armar el script completo: stubs de funcion + stubs de tablas externas + el DDL
        full = STUB_FUNCTIONS + "\n" + stubs + "\n" + sql

        print("[3/4] Ejecutando el DDL bajo prueba (ON_ERROR_STOP=1) ...")
        # pasar el SQL por stdin a psql dentro del contenedor
        proc = subprocess.run(
            ["docker", "exec", "-i", name, "psql", "-U", "postgres", "-d", "validate",
             "-v", "ON_ERROR_STOP=1", "-f", "-"],
            input=full, capture_output=True, text=True,
        )

        print("[4/4] Resultado:")
        if proc.returncode == 0:
            print("  SQL VALIDO: el DDL se ejecuto sin errores en Postgres.")
            if external_note:
                print(external_note)
            sys.exit(0)
        else:
            print("  SQL CON ERRORES. Salida de Postgres:")
            print("---- stderr ----")
            print(proc.stderr.strip())
            if proc.stdout.strip():
                print("---- stdout ----")
                print(proc.stdout.strip())
            if external_note:
                print(external_note)
            sys.exit(1)
    finally:
        run(["docker", "rm", "-f", name] if not args.keep else ["docker", "stop", name])
        if args.keep:
            print(f"(contenedor {name} conservado por --keep)")


if __name__ == "__main__":
    main()
