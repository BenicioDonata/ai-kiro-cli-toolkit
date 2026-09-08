---
name: generate-sql
description: Paso 3 del flujo de Tarea Constructiva. Toma el DER (.erd.json) y el analisis para generar el DDL maestro (.sql) y las precargas de tablas tecnicas. Usar cuando el usuario diga "generate-sql XXXX" (XXXX = numero de epica DMSDELIVER). Dominio DMS Delivery.
---

# Skill: generate-sql (paso 3 - SQL)

Invocacion: "generate-sql XXXX" (XXXX = numero de epica -> DMSDELIVER-XXXX).
Tercer comando: analyze-us -> design-db -> **generate-sql** -> create-task.
Genera el/los .sql. NO crea nada en Jira.

## Precondicion (verificar antes de arrancar)
- Verificar que el repo `erd-documents` este disponible en el workspace (carpeta `erd-documents/`). Si no, avisar y frenar.
- Debe existir `erd-documents/DMSDELIVER-XXXX/` con el `ANALISIS-DMSDELIVER-XXXX.md`. Leer el **TIPO DE EPICA** del analisis para decidir que generar:
  - `tablas-nuevas` / `mixto` -> requiere el DER (`*.erd.json`) de design-db. Si falta -> "Corre primero design-db XXXX" y FRENAR. Genera DDL maestro.
  - `alter` -> genera solo los ALTER (puede no haber DER si no habia FK externa).
  - `reporte-funcion` -> NO requiere DER. Genera la funcion fn_*.
- El SQL debe ser reflejo EXACTO del DER (cuando hay DER). Leer DER + analisis antes de generar.

## Proceso - DDL maestro (.sql)
Orden estricto del archivo:
1. Comentario con los tickets vinculados (epica + US).
2. Extensiones (si aplica).
3. `DO $$ ... DROP TABLE` (solo para tablas NUEVAS).
4. `CREATE TABLE` (PK con `GENERATED ALWAYS AS IDENTITY`).
5. `ALTER TABLE ADD PRIMARY KEY`.
6. `ALTER TABLE ADD CONSTRAINT FK` (auditoria a users + FK de negocio).
7. `ALTER TABLE ADD CONSTRAINT CHECK` (si aplica).
8. `EXCLUDE USING gist` (si aplica).
9. `CREATE UNIQUE INDEX` (parciales, `WHERE deleted = 0` / `deleted_flag = 0`).
10. `CREATE INDEX` (para FK y filtros frecuentes).

Reglas de dominio de datos (sufijos/tipos): _id INTEGER, _amt NUMERIC(18,3), _flag NUMERIC(1), _dt TIMESTAMP, _date DATE, _qty INTEGER, _code VARCHAR(50), _percentage NUMERIC(5,2), _name VARCHAR(100), _description VARCHAR(200), _comments VARCHAR(4000).
Nomenclatura: FK `fk_<tabla_ref>_TO_<tabla_actual>_<sufijo>`, CHECK `chk_*`, UNIQUE `UX_*`, INDEX `IDX_*`.
Sin acentos en valores de texto (name/description) y en INSERTs de precarga.

## Proceso - Precargas (tablas tecnicas)
- Si hay tablas tecnicas acm_awr_ de solo lectura con valores fijos (selectores), generar `<nombre>-datos-tablas-tecnicas.sql` con el `DO $$ ... TRUNCATE + INSERT` (usando `udf_super_admin_user_id()` en created_user_id, como en los ejemplos).
- UQ siempre en `_code WHERE deleted = 0`.

## Proceso - Reportes (funcion SQL)
- Si el analisis marca REPORTE contable: generar la funcion `fn_*` (consolida en la base: ajuste inflacion por asiento, running sum, agregaciones, rollup jerarquico por parent_id). Sin CREATE TABLE. El .sql de la funcion se adjuntara a la TC. SIN DevOps de scripts (el dev la lleva a prod).

## Proceso - analisis de comandos
- Generar/actualizar `analisis-comandos.txt`: object_name = nombre del mfe sin "mfe-" con "_" + accion (read/find/create/update/delete + especiales de la US). object_parent_id = "del modulo <mfe-xxx>" (NUNCA 0).

## Output (en erd-documents/DMSDELIVER-XXXX/)
- `<nombre>.sql` (DDL maestro o funcion fn_*).
- `<nombre>-datos-tablas-tecnicas.sql` (si hay precargas).
- `analisis-comandos.txt`.

## Validacion del SQL (delegada a Postgres en Docker)
Tras generar el/los `.sql`, VALIDARLOS ejecutandolos contra un PostgreSQL efimero (delegar la validacion
a Postgres real, no confiar en la sola interpretacion):
```
python scripts/validate_sql.py erd-documents/DMSDELIVER-XXXX/<nombre>.sql
```
- El script levanta un Postgres efimero en Docker, crea STUBS (solo PK) de las tablas EXTERNAS referenciadas
  por FK (users, dms_*, acm_awr_* ya existentes) y de `udf_super_admin_user_id()`, corre el DDL con
  `ON_ERROR_STOP=1` y reporta OK o el primer error (con linea).
- **Si reporta error** (exit 1): corregir el `.sql` (y el DER si aplica, para mantener coherencia) y re-validar.
  NO pasar a create-task con SQL que no valida.
- **Que NO valida** (y lo aclara): FK a tablas externas reales (usa stubs) y reglas de negocio. Valida sintaxis,
  tipos, PK, UNIQUE, CHECK e indices propios del script -> captura la mayoria de los errores humanos.
- Validar tambien el `*-datos-tablas-tecnicas.sql` (precargas) y, si es reporte, la funcion `fn_*`.
- Requiere Docker corriendo. Si Docker no esta disponible, avisar que no se pudo validar y continuar
  (la validacion es una red de seguridad, no un bloqueo duro del flujo).

## Punto tecnico a definir (consultar, NO decidir solo)
Si al generar el SQL surge una decision de implementacion NO resuelta (tipo de dato ambiguo, un CHECK/indice
opcional, como modelar algo tecnicamente), **consultarla con el TL ANTES de plasmarla**. No decidir solo
ni bajar a ticket con la decision tomada.

## Cierre
- Avisar que el SQL esta listo, VALIDADO contra Postgres (o que no se pudo validar si no habia Docker) y coherente con el DER. Sugerir el siguiente paso: `create-task XXXX`.
- Recordar (si aplica) que el .png del DER debe estar exportado antes de create-task.
