---
name: create-task
description: Paso 4 (final) del flujo de Tarea Constructiva. Crea en Jira la Tarea Constructiva con subtareas, DevOps Tasks, links y adjuntos a partir del analisis + DER + SQL ya generados. Usar cuando el usuario diga "create-task XXXX" (XXXX = numero de epica DMSDELIVER). Dominio DMS Delivery.
---

# Skill: create-task (paso 4 - Creacion en Jira)

Invocacion: "create-task XXXX" (XXXX = numero de epica -> DMSDELIVER-XXXX).
Ultimo comando: analyze-us -> design-db -> generate-sql -> **create-task**.
Crea todo en Jira por MCP + adjunta binarios por script.

## Precondicion (verificar antes de arrancar) - FRENAR si falta algo
- Verificar que el repo `erd-documents` este disponible en el workspace (carpeta `erd-documents/`). Si no, avisar y frenar.
En `erd-documents/DMSDELIVER-XXXX/` deben existir (segun el TIPO DE EPICA del analisis):
1. `ANALISIS-DMSDELIVER-XXXX.md` (de analyze-us). Si falta -> "Corre analyze-us XXXX".
2. El DER `*.erd.json` (de design-db) SALVO tipo `reporte-funcion` o `alter` sin FK externa. Si corresponde y falta -> "Corre design-db XXXX".
3. El `*.sql` (de generate-sql: DDL maestro o funcion fn_*). Si falta -> "Corre generate-sql XXXX".
4. El `*.png` del DER exportado manualmente (cuando hay DER). Si falta -> avisar: "Falta el .png del DER. Exportalo desde ERD Editor a la carpeta antes de continuar." y FRENAR.
Confirmar con el usuario la **Epic del proyecto DEV** bajo la cual se creara la TC (ej. Epic COMPRAS DEV-4349) antes de crear. Es distinta de la epica funcional DMSDELIVER-XXXX (esa se vincula por `implements` a sus US). SIEMPRE preguntar esta Epic destino antes de proceder.

## Herramientas
- **Jira crear/linkear/comentar**: MCP (jira_post, jira_put, jira_delete).
- **Adjuntos (binarios) y DDP**: script PowerShell (el MCP no maneja binarios):
  - Subir: `Upload-FileToJira` de scripts/jira-utils.ps1.
  - Descargar prototipos de US: Invoke-WebRequest sobre la URL `content` del adjunto (Basic auth).
  - Generar DDP: scripts/generate_ddp.py (template en .kiro/assets/ddp-stage-prod-template.docx).

## Ejemplos de subtareas (MOLDE) - carga BAJO DEMANDA
Las **plantillas de estructura** (molde literal de cada subtarea/DevOps) viven en `.kiro/steering/configuracion-tareas-constructivas-plantillas.md` (NO se auto-carga). LEELA con la tool `read` al empezar a redactar los tickets (trae L1/L2 Admin/L2 DMS/L4/L5 + DevOps scripts/repos en un solo archivo).
Los ejemplos de tareas REALES (`.kiro/steering/ejemplos/*.md`: TC, BAAS, MFE, batch, menu DMS/admin, DevOps) tampoco se auto-cargan. Cuando necesites el formato exacto de una subtarea, LEELO en ese momento con la tool `read` segun el tipo:
- L1 BAAS + tabla -> `tarea-creacion-baas.md`; tabla tecnica solo-lectura + precarga -> `tarea-crear-tablas-solo-lectura-tecnicas.md`
- L4 MFE -> `tarea-creacion-mfe.md`; L5 batch -> `tarea-creacion-batch.md`
- L2 menu DMS -> `tarea-menu-dms.md`; menu admin -> `tarea-menu-admin.md`; menu-component dentro de modulo -> `tarea-crear-menu-dentro-modulo.md`
- TC padre -> `tarea-constructiva.md`; DevOps repos -> `tarea-devops-creacion-repos.md`; DevOps scripts -> `tarea-creacion-tkt-devops.md`
Idem el detalle service-to-service: si necesitas cómo se integra un servicio, leé `.kiro/steering/mapa-servicios-relaciones.md` (tampoco se auto-carga).

## Orden estricto de creacion (para tener keys y linkear)
1. **DevOps Task de REPOS** (si el analisis marca repos nuevos) -> obtener key DEV-XXXX. Tipo "Devops Task", Priority Medium (id 3), Severity Sev-3 (customfield_10109 id 10092), assignee manuel.contrera, duedate por regla de dias, label kiro_tasks. Un solo tkt para TODOS los repos.
2. **DevOps Task de SCRIPTS** (si hay CREATE TABLE nuevas) -> crear por MCP. Generar el DDP con generate_ddp.py y adjuntar DDP + .sql con Upload-FileToJira. (ALTER/INSERT/SP existente/funcion fn_* de reporte = NO lleva DevOps de scripts.)
3. **Tarea Constructiva** (tipo "Tarea", parent = **la Epic del proyecto DEV que el usuario indique** -ej. Epic COMPRAS DEV-4349-, NO la epica funcional DMSDELIVER; label kiro_tasks). Adjuntar el .png del DER + el .sql (Upload-FileToJira). Linkear:
   - `implements` -> cada US de DMSDELIVER (Polaris work item link; inwardIssue=TC, outwardIssue=US). Asi se vincula la TC con las US funcionales que implementa (la epica DMSDELIVER NO es el parent, se relaciona por implements a sus US).
   - `is blocked by` <- DevOps (el DevOps bloquea la TC). En la llamada REST: inwardIssue=DevOps (prereq), outwardIssue=TC. Verificar por GET: desde el DevOps debe leerse "blocks -> TC". Si salio invertido, borrar y recrear.
4. **Subtareas** (parent = TC, por MCP). SIN L6. Dentro de la TC NO linkear subtareas entre si (el prefijo LX comunica el orden):
   - **L1** BAAS + tabla(s): SQL COMPLETO embebido en codeBlock (CREATE+ALTER PK+FK+UQ+INDEX; si es tabla tecnica, tambien el INSERT de precarga). Link clickeable al DevOps de repos. Seccion "Servicios involucrados" (mapeo de repos: paths de Model/CommandConstant/Action a tocar). Logica automatica al confirmar (si aplica).
   - **L2** Modulo DMS o menu Admin + comandos (tabla ADF). object_type_id=1 para el modulo (cuelga de raiz, parent_id=0); comandos object_type_id=2 con object_parent_id = object_id del modulo (NUNCA 0). object_title = categoria si aplica. Acceso desde landing si aplica.
   - **L3** BAAS de solo lectura (solo si hay tabla secundaria que lo requiere).
   - **L4** MFE: tablas/campos, "Reutilizar Servicios BE", criterios de aceptacion clickeables, link clickeable al DevOps de repos, seccion mapeo de repos, acceso desde landing si aplica.
   - **L5** Batch (si aplica): nombre batch-<accion>-<tabla>, endpoint, parametros, comando docker.
   - **Dependencia externa a nivel SUBTAREA**: si el analisis identifico que una dependencia externa (otra TC/subtarea de la que dependemos, ej. Puntos de Venta DEV-4361) afecta solo a UNA subtarea, el link `Blocks` va sobre ESA subtarea (no sobre la TC ni las US). Direccion: el ticket del que dependemos = prerrequisito (inwardIssue), nuestra subtarea = bloqueada (outwardIssue) -> desde el prerrequisito se lee "blocks -> nuestra subtarea". Verificar por GET.
5. **Prototipos**: leer la US por MCP para detectar adjuntos (imagenes), descargarlos por script (Invoke-WebRequest) y adjuntarlos a la L4 con Upload-FileToJira. Seccion "Prototipos de referencia" en la L4 con link clickeable a la US fuente.

## Reglas tecnicas de ejecucion
- ADF: pasar el objeto ADF directo en el body de jira_post/jira_put. Si por tamano se usa script, payload .json + POST minimo (Get-Content -Raw + Invoke-RestMethod); volcar resultado a _*.txt y leerlo.
- Scripts .ps1 en disco + `powershell -NoProfile -ExecutionPolicy Bypass -File`. Cargar jira-utils.ps1. No confiar en stdout del shell.
- Links y descripciones: sin caracteres unicode (usar -> en vez de flechas). Sin acentos en INSERTs.
- Todos los tickets llevan label `kiro_tasks`.

## Cierre / verificacion
- Verificar el arbol final por MCP: `jira_get /rest/api/3/issue/DEV-XXXX?fields=summary,subtasks,issuelinks,labels,parent` de la TC.
- Confirmar: subtareas creadas (L1..L5 segun corresponda), link implements->US, link is blocked by<-DevOps con direccion correcta, adjuntos (.png+.sql en TC, DDP+.sql en DevOps scripts, prototipos en L4), label kiro_tasks en todo.
- Revisar que las L1 y L4 tengan el link clickeable al DevOps de repos (no texto "pendiente").
- **MAPEO ACUMULATIVO (conocimiento persistente)**: registrar los servicios/tablas NUEVOS que esta TC crea. La FILA COMPACTA (BAAS/MFE nuevos, tabla principal, funcion) va en `.kiro/steering/mapa-servicios.md` (INDICE auto-cargado, una fila por servicio, referenciando la epica DMSDELIVER-XXXX en el encabezado). Las RELACIONES service-to-service (si aplica) van en `.kiro/steering/mapa-servicios-relaciones.md` (REFERENCIA, NO auto-cargada). El detalle vive en el ANALISIS/DER de la epica. Asi los futuros analisis conocen los servicios sin re-mapear y sin inflar el contexto.ezado de la seccion si se crea una nueva.
- Entregar al usuario los links de todo lo creado (TC, subtareas, DevOps).
