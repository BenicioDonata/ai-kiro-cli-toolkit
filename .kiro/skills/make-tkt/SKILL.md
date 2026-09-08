---
name: make-tkt
description: Flujo completo para armar una Tarea Constructiva en Jira a partir de las US de una epica DMSDELIVER. Usar cuando el usuario diga "make-tkt <epica>" o pida analizar una epica y crear la TC (analisis + DER + SQL + subtareas + DevOps). Dominio DMS Delivery.
---

# Skill: make-tkt (crear Tarea Constructiva)

Flujo para transformar las US de una epica en una Tarea Constructiva completa en Jira.
Invocacion: "make-tkt DMSDELIVER-XXXX" (o el numero de epica).

## Herramientas disponibles (MCP) - USAR SIEMPRE QUE SE PUEDA
El agente dms-dev tiene MCP de Jira y Bitbucket funcionando (verificado 03/09).
- **Jira lectura/escritura por MCP**: jira_get, jira_post, jira_put, jira_patch, jira_delete.
  Ya NO se descargan US con extract_single.ps1 ni se usa la carpeta US-INPUT: se leen directo de Jira.
- **Bitbucket lectura por MCP**: bb_get (navegar/leer archivos de repos de fordar).
  Ya NO se clonan repos en repos/: se leen Models/CommandConstants/Routes directo del repo.
- **Excepciones que SIGUEN por script PowerShell** (el MCP no maneja binarios/docx):
  - Descargar adjuntos (prototipos) de una US: Invoke-WebRequest sobre la URL `content` con Basic auth.
  - Subir adjuntos a un tkt (.png/.sql/.docx): Upload-FileToJira del jira-utils.ps1.
  - Generar el DDP .docx: generate_ddp.py.

## Precondiciones (verificar antes de arrancar)
1. La epica DMSDELIVER-XXXX existe en Jira. Leer la epica + sus US hijas por MCP:
   - Epica: jira_get /rest/api/3/issue/DMSDELIVER-XXXX
   - US hijas: jira_get /rest/api/3/search/jql con jql="parent=DMSDELIVER-XXXX" (o el link Polaris segun el proyecto).
2. MEET de refinamiento: si existe como adjunto/doc de la epica, leerlo como contexto. Si el usuario dice que hay meet y no aparece, pedirlo.
3. Cargar contexto estable: standards (dominio de datos, config TC) + service-map (MAPA_SERVICIOS) del steering/resources.

## Fase 1 - Analisis (NO crear nada en Jira todavia)
1. Leer cada US por MCP (jira_get). Extraer descripcion (ADF), tabla de campos y adjuntos (fields.attachment[].filename + .content URL).
2. Analizar como lider tecnico senior + criterio contable. Triangular: US (verdad) + MEET (porque/alcance) + DER existentes + repos/MAPA.
3. Mapear servicios existentes leyendo los repos por MCP (bb_get): Model (campos/FK/JOINs), CommandConstant (permisos), Routes (endpoints), Actions. Rama: master > stage > develop.
4. Leer las tablas de campos de las US (fuente de verdad del modelo): Obligatorio->NOT NULL, Selector->FK a tabla tecnica, Carga Automatica derivada->no se guarda, Es fuente externa->FK.
5. Detectar validaciones de unicidad (C.A.) -> UNIQUE INDEX. Detectar procesos automaticos -> logica interna del BAAS en la L1.
6. Marcar discrepancias (contable vs US/MEET) sin frenar; dejar PENDIENTE-*.md si hace falta.
7. Identificar dependencias/bloqueos externos (tablas o servicios que aun no existen) -> mapear el bloqueo en un MAPEO-BLOQUEO-*.md.
8. Volcar el analisis a output/ANALISIS-DMSDELIVER-XXXX.md. Confirmar alcance con el usuario antes de la Fase 2.

## Fase 2 - Artefactos (OUTPUT)
1. SQL DDL (.sql): comentario tickets, DROP solo tablas nuevas, CREATE TABLE (PK IDENTITY), ALTER PK, FK (auditoria+negocio), CHECK, UNIQUE INDEX (parciales WHERE deleted=0), INDEX FK. ALTER sobre tablas existentes = sin DevOps scripts.
2. DER (.erd.json) formato ERD Editor v3: azul=nuevas, amarillo=modificadas (PK+campos nuevos), verde=FK existentes (solo PK), memo morado. Validar que sea JSON parseable. Reflejo exacto del SQL.
3. Pedir al usuario el .png (export manual de ERD Editor) si el DER se creo/cambio.
4. analisis-comandos.txt: comandos del modulo (object_name = mfe sin "mfe-" con "_" + accion). Base find/read/create/update/delete + especiales de la US. object_parent_id = del modulo (NUNCA 0).

## Fase 3 - Creacion en Jira (confirmar epica destino primero)
Crear por MCP (jira_post). Orden estricto (para tener keys y linkear):
1. DevOps Task de REPOS (si hay repos nuevos) -> obtener key. Priority Medium (id 3), Sev-3 (customfield_10109 id 10092), assignee manuel, duedate por regla de dias, label kiro_tasks.
2. DevOps Task de SCRIPTS (si hay CREATE TABLE nuevas): crear por MCP + generar DDP con generate_ddp.py + adjuntar DDP y .sql con Upload-FileToJira (script).
3. Tarea Constructiva (tipo Tarea, parent=Epic, label kiro_tasks). Adjuntar .png + .sql (Upload-FileToJira). Link implements->US (jira_post /issueLink, Polaris work item link). Link is blocked by <- DevOps (verificar direccion: prereq inwardIssue, TC outwardIssue -> desde DevOps se lee "blocks -> TC").
4. Subtareas por MCP: L1 (BAAS + tablas + ALTER, SQL embebido en codeBlock, link clickeable al DevOps repos), L2 (modulo DMS/admin + comandos, tabla ADF), L3 (BAAS lectura si aplica), L4 (MFE + prototipos adjuntos + acceso landing si aplica), L5 (batch si aplica). SIN L6. Dentro de la TC NO linkear subtareas entre si (el LX comunica el orden).
5. Prototipos de las US -> descargar el binario por script (Invoke-WebRequest sobre la URL content del adjunto) y adjuntarlo a la L4 con Upload-FileToJira. La deteccion de cuales adjuntos bajar se hace leyendo la US por MCP.

## Reglas tecnicas de ejecucion
- Preferir MCP para todo Jira lectura/escritura y Bitbucket lectura. El .ps1 queda solo para binarios (adjuntos) y DDP.
- ADF grande por MCP: pasar el objeto ADF directo en el body de jira_post/jira_put (structured). Si por alguna razon se usa script, payload .json + POST minimo (evitar here-strings grandes).
- Para adjuntos/DDP con script: escribir .ps1 en disco, ejecutar con powershell -NoProfile -ExecutionPolicy Bypass -File. Cargar jira-utils.ps1. Volcar resultados a _*.txt y leerlos (no confiar en stdout).
- Sin caracteres unicode (usar -> en vez de flechas). Sin acentos en valores INSERT de DB.
- Verificar el arbol final por MCP (jira_get del issue con fields=subtasks,issuelinks,labels) antes de dar por completa la TC.

## Reglas de negocio criticas (recordar siempre)
- BAAS + tabla en la misma L1. Cabecera-detalle (1:N) en un solo BAAS. code VARCHAR(50) aunque la US diga numerico.
- Borrado logico manda: dms_=deleted_flag, acm_awr_=deleted, solo rel_ admite fisico.
- Selectores = FK a tabla tecnica (excepto flags binarios NUMERIC(1)).
- DevOps: solo si hay CREATE TABLE nuevas (scripts) o repos nuevos (repos). ALTER/INSERT/SP existente = sin DevOps.
- Reportes contables = funcion SQL fn_* (sin tabla, sin DevOps scripts, si DevOps repos). Blocked by la TC de Asientos.
- Referencia de paths: definidos en el steering del proyecto.
