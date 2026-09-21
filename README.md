# kiro-cli-toolkit - Suite de Tareas Constructivas DMS Delivery

Suite para **Kiro CLI** que automatiza el armado de Tareas Constructivas en Jira para el
proyecto **DMS Delivery**: analiza las US de una epica, diseña el DER, genera el DDL SQL y
crea la TC con sus subtareas, DevOps y links en Jira.

Todo el contexto tecnico (estandares, mapa de servicios, config de TC, ejemplos) viene
precargado en un **agente** (`dms-dev`) mas un conjunto de **skills** invocables por comando.
Las US, repos y DERs se leen por **MCP** (Jira + Bitbucket); no hace falta descargar ni clonar nada.
Ademas del flujo constructivo, la suite reutiliza ese contexto para **code review** de PRs con el
skill `review-pr` y un agente revisor propio (`dms-reviewer`).

---

## 1. Que hace

A partir del numero de una epica `DMSDELIVER-XXXX`, la suite produce:

- **Analisis** tecnico + criterio contable de las US (que tablas, comandos, tipo de epica).
- **DER** en formato `.erd.json` (plugin ERD Editor).
- **DDL SQL** maestro (CREATE TABLE / ALTER / funcion `fn_*` de reporte) + precargas.
- **Tarea Constructiva en Jira**: TC (tipo "Tarea") + subtareas (L1-L5), DevOps Tasks
  (repos/scripts), links (`implements` a las US, `is blocked by` al DevOps) y adjuntos
  (`.png`, `.sql`, DDP, prototipos).

---

## 2. Arquitectura y orquestacion

La suite se apoya en un principio: **Kiro orquesta y delega; las herramientas especializadas resuelven.**
Kiro no "hace todo" - coordina un pipeline y delega cada tarea a la herramienta que mejor la hace.

### Componentes

| Componente | Rol | Donde vive |
|------------|-----|-----------|
| **Agente `dms-dev`** | Contexto tecnico precargado (estandares, config TC, indice del mapa de servicios) + los MCP. Es "quien sabe" del dominio. Los ejemplos y el detalle service-to-service NO se precargan (bajo demanda). | `~/.kiro/agents/dms-dev.json` (global, con tokens) / `.example` en el repo |
| **Steering** (`.kiro/steering/`) | Conocimiento estable. **Auto-cargado en cada sesion** (nucleo): reglas (`proyecto-dms.md`), config TC -reglas- (`configuracion-tareas-constructivas.md`), indice del mapa de servicios (`mapa-servicios.md`). **Bajo demanda** (NO auto-cargado, se lee cuando se necesita): plantillas literales de subtareas/DevOps (`configuracion-tareas-constructivas-plantillas.md`), ejemplos de tareas (`ejemplos/*.md`) y detalle service-to-service (`mapa-servicios-relaciones.md`). | repo (el agente declara que se auto-carga en `resources`) |
| **Skills** (`.kiro/skills/`) | Los pasos del flujo. Cada uno orquesta una etapa (analizar / diseñar / generar SQL / crear TC) y el `make-tc` los encadena. | repo (invocables por nombre) |
| **MCP** (Jira + Bitbucket) | Herramienta delegada para leer/escribir datos: US, repos, DERs (Bitbucket) y crear TC/subtareas/links (Jira). | servers npx, config en el agente |
| **Scripts** (`scripts/`) | Herramientas delegadas para lo que el MCP no hace: binarios/adjuntos (PowerShell), DDP (python-docx), validacion de SQL (Postgres en Docker). | repo, portables |

### Modelo de delegacion (que resuelve cada herramienta)

- **Leer US / repos / DERs y escribir en Jira** -> delegado al **MCP** (Jira + Bitbucket). Kiro no scrapea ni clona.
- **Adjuntar binarios (.png/.sql/.docx) y generar el DDP** -> delegado a **scripts PowerShell/Python** (el MCP no maneja multipart).
- **Validar el DDL generado** -> delegado a **PostgreSQL real en Docker** (`validate_sql.py`), no a la sola interpretacion del modelo.
- **Exportar el .png del DER** -> tarea **manual** del usuario desde ERD Editor (no hay API de export; el web component renderiza en shadow root cerrado). El flujo la pide y la verifica, pero no la automatiza.
- **Transcripcion de meets** -> hoy **manual** (dejar el .doc en `transcripciones-meets/`); a futuro, delegable a un MCP de Microsoft Graph (requiere app de Azure AD del tenant).

### Orquestacion: gates humanos

El pipeline no es "fire-and-forget": tiene **2 paradas humanas obligatorias** que Kiro respeta.

```
  analyze-us
     |
  [GATE 1: validar alcance + resolver consultas funcionales]
     |
     v
  design-db  ->  generate-sql  ->  [valida el SQL contra Postgres en Docker]
     |
  [GATE 2: exportar .png del DER a mano (solo si hay DER)]
     |
     v
  create-task  ->  Jira (TC + subtareas + DevOps)
```

- **GATE 1** (tras el analisis): el humano confirma el alcance. Si hay **consultas funcionales** (dudas para el funcional), se listan y las bloqueantes frenan el flujo hasta traer las respuestas (se re-analiza). Si hay **puntos tecnicos a definir** (decisiones de implementacion no resueltas), se consultan con el TL antes de decidirlos — no se bajan a TC con la decision tomada.
- **GATE 2** (tras DER+SQL, solo si hay DER): el humano exporta el `.png` a mano.
- Los 3 primeros pasos **no tocan Jira**; solo `create-task` escribe. Se puede iterar sin ensuciar Jira.

### Fuera del pipeline lineal: `review-us` (ampliacion)

Ademas de los 4 pasos + `make-tc`, la suite tiene el skill **`review-us`** para el caso en que una epica
**YA fue analizada y bajada a una TC** y llega un DELTA (US que recien pasaron a `Ready To Develop`, una meet
nueva de otra tanda, o comentarios/definiciones nuevas del funcional). No arranca de cero: **detecta el delta
comparando Jira contra el analisis previo** y **AMPLIA** los artefactos existentes (edita SQL/subtareas aun no
ejecutados, agrega subtareas/links/comentarios). Tiene sus propios 2 gates humanos: (1) destino -ampliar TC
existente vs TC nueva-; (2) si el delta cambia el DDL, segun el DevOps de scripts previo este pendiente
(sumar al SQL existente) o ya ejecutado (ALTER nuevo). Detalle en la seccion 5.

### Extension EVALUATIVA: `review-pr` (code review) + agente `dms-reviewer`

Ademas del flujo GENERATIVO (analizar US -> disenar -> bajar TC), la suite reutiliza su contexto tecnico para
**revisar codigo**. El skill **`review-pr`** hace code review de un Pull Request de un repo DMS (BAAS/MFE/batch/SQL)
del workspace Bitbucket `fordar`: lee el **diff** del PR (`bb_get .../pullrequests/<id>/diff`), lo clasifica por
tipo y lo contrasta SOLO en lo que cambia contra las reglas del proyecto (patron ADR, nomenclatura, borrado
logico, selectores=tabla tecnica, estandar de datos, seguridad) y, si el PR referencia una US/TC, tambien contra
sus criterios de aceptacion. Emite un informe con hallazgos clasificados **BLOQUEANTE / SUGERENCIA / NIT** y un
veredicto (APROBAR / APROBAR CON SUGERENCIAS / CAMBIOS REQUERIDOS).

- **Es evaluativo, no generativo:** no crea TC ni tablas; produce un informe. Reutiliza el mismo MCP (Jira +
  Bitbucket) y el mismo steering NUCLEO que el flujo constructivo.
- **Gate humano:** por defecto **NO escribe en Bitbucket**. Entrega el informe y espera tu OK explicito para
  publicar comentarios en el PR / aprobar / pedir cambios (mismo criterio que "los 3 primeros pasos no tocan Jira").
- **Reglas del review:** viven en `.kiro/steering/checklist-code-review.md` (REFERENCIA, **no auto-cargada** — el
  skill la lee al iniciar cada review). Derivan del steering NUCLEO; el review NO inventa reglas.
- **Agente propio `dms-reviewer`:** rol REVISOR (separado de `dms-dev`, que es constructor). Comparte MCP + steering
  tecnico pero con prompt de revisor. Se configura igual que `dms-dev` (`.example` en el repo -> `~/.kiro/agents/`
  con tokens). Se invoca `kiro-cli chat --agent dms-reviewer` y luego `review-pr <repo> <id>` (o la URL del PR).

### Conocimiento acumulativo

El `mapa-servicios.md` es un **indice vivo**: cada repo/servicio mapeado o DER creado se agrega/actualiza ahi
(fila compacta: BAAS/MFE, tabla principal, funcion) para que los futuros analisis lo conozcan sin re-mapear.
Las **relaciones service-to-service** (quien consume a quien) se registran aparte en `mapa-servicios-relaciones.md`
(REFERENCIA, **no auto-cargada** — se lee bajo demanda). El detalle profundo vive en el analisis de cada epica
(`erd-documents/DMSDELIVER-XXXX/`). Asi el indice auto-cargado se mantiene chico y el contexto no se infla.

> **Modelo de carga de contexto (optimizacion de tokens):** el agente auto-carga solo el steering NUCLEO
> (`proyecto-dms.md`, `configuracion-tareas-constructivas.md`, `mapa-servicios.md` + los 2 `.txt`) y los skills.
> Los **ejemplos de tareas** (`.kiro/steering/ejemplos/*.md`), las **plantillas literales de subtareas/DevOps**
> (`configuracion-tareas-constructivas-plantillas.md`) y el **detalle service-to-service**
> (`mapa-servicios-relaciones.md`) NO se auto-cargan: los skills los leen con la tool `read` cuando los necesitan
> (o se traen a mano con `/context add`). Esto se controla en el `resources` del agente (`dms-dev.json`), que
> declara globs explicitos en vez de `steering/**/*.md`.

---

## 3. Requisitos

- **Kiro CLI** instalado.
- **Node.js / npx** (para los servers MCP). Verificar: `node -v`, `npx -v`.
- **Python 3** + `python-docx` (para generar el DDP). Verificar: `python --version`.
- **PowerShell** (Windows) para los scripts de binarios/adjuntos.
- Cuenta Atlassian con acceso al site **devactiva** y al workspace Bitbucket **fordar**.

---

## 4. Instalacion / Onboarding (nuevo dev)

### 4.1 Clonar el repo

```
git clone <url-del-repo-kiro-cli-toolkit>
cd kiro-cli-toolkit
```

### 4.2 Configurar el agente + MCP (Jira + Bitbucket)

Seguir la guia completa: **`.kiro/SETUP-MCP-CREDENCIALES.md`**.

Resumen (metodo Plan C, el unico que funciona con `--agent`):
1. Generar 2 API tokens de Atlassian (uno Jira, uno Bitbucket) con scopes.
2. Copiar `.kiro/agents/dms-dev.json.example` -> `~/.kiro/agents/dms-dev.json` (carpeta GLOBAL, fuera del repo).
3. Reemplazar en ese archivo los placeholders `TU_EMAIL_ATLASSIAN` / `TU_TOKEN_JIRA` / `TU_TOKEN_BITBUCKET`.
4. **No** dejar ningun `dms-dev.json` real dentro del repo (gana sobre el global y rompe el MCP).

### 4.3 Configurar credenciales para scripts (adjuntos / DDP)

Crear en la raiz del toolkit un `credenciales-jira.json` (ignorado por git):

```json
{
  "jira_email": "tu-email@devactiva.net",
  "jira_api_token": "ATATT...token-de-jira",
  "jira_base_url": "https://devactiva.atlassian.net"
}
```

### 4.4 Arrancar

```
kiro-cli chat --agent dms-dev
```

Verificar con `/mcp` que `jira` y `bitbucket` esten **Initialized**.

### 4.5 Tener el repo `erd-documents` en el workspace

El OUTPUT (analisis, DER, SQL) se escribe en el repo **`erd-documents`** (workspace `fordar`, rama
`develop`). Clonarlo/abrirlo en el workspace donde corras Kiro: los skills verifican que la carpeta
`erd-documents/` exista y frenan si falta. El OUTPUT de cada epica va a `erd-documents/DMSDELIVER-XXXX/`.

---

## 5. Uso - los 4 comandos del flujo

El flujo esta separado en 4 skills que se ejecutan en secuencia. Cada uno se invoca por
nombre pasando el numero de epica. Los **3 primeros NO tocan Jira** (se puede iterar sin
ensuciar nada); solo el ultimo escribe.

| # | Comando | Que hace | Toca Jira? | Output |
|---|---------|----------|-----------|--------|
| 1 | `analyze-us XXXX` | Lee epica+US por MCP, mapea repos/DERs, analiza (tecnico + contable), determina tipo de epica. **Checkpoint**: presenta el analisis y espera tu OK. | No | `erd-documents/DMSDELIVER-XXXX/ANALISIS-DMSDELIVER-XXXX.md` |
| 2 | `design-db XXXX` | Lee el analisis y confecciona el DER `.erd.json` (segun tipo; reporte-funcion no lleva DER). | No | `*.erd.json` |
| 3 | `generate-sql XXXX` | Lee DER + analisis, genera el DDL maestro (o funcion `fn_*`) + precargas + analisis-comandos. **Valida el SQL contra Postgres en Docker**. | No | `*.sql`, `*-datos-tablas-tecnicas.sql`, `analisis-comandos.txt` |
| 4 | `create-task XXXX` | Verifica analisis+DER+SQL+.png y crea todo en Jira: DevOps, TC + subtareas, links, adjuntos. | **Si** | TC + subtareas + DevOps en Jira |

> `XXXX` es el numero de epica -> se resuelve a `DMSDELIVER-XXXX`.

### Ampliacion / re-revision: `review-us XXXX`

Para el caso en que una epica **YA fue analizada y bajada a una TC** y llega **algo nuevo** (una nueva tanda de
refinamiento -meet `-B/-C`-, US que recien pasaron a `Ready To Develop`, o comentarios/definiciones nuevas del
funcional). No es `analyze-us` (ese arranca de cero): `review-us` **detecta el DELTA** comparando **Jira** (estado
actual de las US) contra el analisis previo, y lo baja **AMPLIANDO** los artefactos existentes (edita SQL/subtareas
aun no ejecutados, agrega subtareas/links/comentarios) en vez de rehacer.

- **Detecta el delta desde Jira**, no desde el nombre de la meet: US en RTD que aun no estaban bajadas.
- **Lee TODAS las meets por patron** `MEET-DMSDELIVER-XXXX*.doc(x)` (ver `transcripciones-meets/README.md`).
- **Gate 1 (destino):** ampliar la TC existente vs crear una TC nueva (decision del TL).
- **Gate 2 (DevOps de scripts):** si el delta cambia el DDL, segun el DevOps de scripts previo este pendiente
  (sumar el cambio al SQL existente) o ya ejecutado (ALTER nuevo).

### Orquestador: `make-tc XXXX`

Si preferis correr todo de una, `make-tc XXXX` encadena los 4 pasos respetando 2 paradas humanas
obligatorias (gates):

- **GATE 1** (tras `analyze-us`): confirmas que el alcance cierra. Si el analisis levanta **consultas
  funcionales** (dudas para el funcional), se listan claras y numeradas; las **bloqueantes** frenan
  el flujo hasta que traigas las respuestas -> se re-analiza. Las no bloqueantes avanzan con un supuesto explicito.
  Si hay **puntos tecnicos a definir** (decisiones de implementacion no resueltas), se consultan con el TL antes
  de decidirlos (no se bajan a TC con la decision tomada).
- **GATE 2** (tras `design-db`+`generate-sql`, solo si hay DER): exportas el `.png` del DER a mano y avisas.

`make-tc` no toca Jira hasta el ultimo tramo, asi que podes abortar antes sin ensuciar nada.

### Consultas funcionales

Cuando `analyze-us` detecta dudas que necesitan decision del funcional, las deja en
`erd-documents/DMSDELIVER-XXXX/CONSULTAS-FUNCIONALES-DMSDELIVER-XXXX.md` (numeradas, marcando
BLOQUEANTE / NO BLOQUEANTE) listas para enviar al funcional. Con las respuestas cargadas se re-analiza.

### MEET de refinamiento

Si tenes la transcripcion de la reunion de refinamiento, dejala en
`transcripciones-meets/MEET-DMSDELIVER-XXXX.doc(x)`. `analyze-us` la detecta sola y la suma como
contexto. Si no esta, sigue sin meet (no frena). En un re-analisis vuelve a mirar el directorio.

### El `.png` del DER (paso manual)

El `.png` se exporta **a mano** abriendo el `.erd.json` en ERD Editor (no se puede automatizar:
el web component renderiza en shadow root cerrado, sin API de export). `make-tc` para en GATE 2 y lo pide;
`create-task` lo verifica y frena si falta.

### Recomendacion

Correr **paso a paso** (o con `make-tc` que ya para en los gates), validando el output antes de
encadenar. Si algo falla en un paso, se ajusta y se repite (los 3 primeros no crean nada en Jira).

---

## 6. Valores y parametros de trabajo

### Las DOS epicas (no confundir)

El flujo maneja dos "epicas" distintas:

| Epica | Que es | Cuando se usa |
|-------|--------|---------------|
| **Funcional `DMSDELIVER-XXXX`** | La epica de negocio con las US. Es el INPUT: se leen sus US para analizar. Es el `XXXX` que se pasa a los comandos. | En todos los comandos (`analyze-us XXXX`, etc.). |
| **Epic del proyecto DEV** (ej. COMPRAS `DEV-4349`) | La Epic del proyecto DEV bajo la cual **cuelga la TC** (parent de la Tarea Constructiva). | Se PREGUNTA antes de `create-task` (el paso que escribe en Jira). |

- La TC (tipo "Tarea") se crea como **hija de la Epic de DEV**, NO de la epica DMSDELIVER.
- A la epica funcional DMSDELIVER se la vincula por link **`implements`** a sus US (no como parent).

### Datos fijos del proyecto Jira

| Dato | Valor |
|------|-------|
| Proyecto | **DEV** (site `https://devactiva.atlassian.net`) |
| Assignee por defecto (TC/subtareas/DevOps) | `manuel.contrera` (accountId `712020:3ad9d631-5ff4-4a71-8d9c-2077331377f7`) |
| Priority | Medium (`id 3`) |
| Severity (DevOps) | Sev-3 (`customfield_10109` id `10092`) |
| Label (todos los tickets) | `kiro_tasks` |
| Tipos de issue | `Tarea` (TC), `Subtask` (L1-L5), `Devops Task` (repos/scripts) |

### Ramas al leer por MCP

| Repo | Rama a usar |
|------|-------------|
| Repos de servicios (`baas-*`, `mfe-*`) | `master` > `stage` > `develop` (primera que tenga estructura ADR) |
| `erd-documents` (DERs existentes) | **`develop`** (master/main da 404) |

### Roles

- **TL (Tech Lead)** = el interlocutor que ejecuta la herramienta, valida el alcance y resuelve los puntos tecnicos. Es con quien dialoga el agente.
- **Funcional** = quien resuelve las consultas funcionales (dudas de negocio).
- (El **assignee** de los tickets en Jira sigue siendo `manuel.contrera`, dato operativo distinto del rol del TL.)

---

## 7. Modelo de datos (donde vive cada cosa)

| Fuente | Como se accede |
|--------|----------------|
| US de una epica (INPUT) | MCP Jira (`jira_get /rest/api/3/issue/DMSDELIVER-XXXX`) |
| MEET de refinamiento (INPUT) | Local: `transcripciones-meets/MEET-DMSDELIVER-XXXX.doc(x)` (si existe; si no, se sigue sin meet) |
| Repos de servicios (mapeo) | MCP Bitbucket (`bb_get /repositories/fordar/<repo>/src/<rama>/<path>`) |
| DERs existentes (contexto) | MCP Bitbucket (`bb_get /repositories/fordar/erd-documents/src/develop/...`) - rama **develop** |
| OUTPUT (DER + SQL + analisis) | Repo `erd-documents` del workspace: `erd-documents/DMSDELIVER-XXXX/` |
| Adjuntos + DDP (binarios) | Scripts PowerShell (el MCP no maneja multipart) |

---

## 8. Estructura del repo

```
kiro-cli-toolkit/
  .kiro/
    agents/dms-dev.json.example    Plantilla del agente constructor (sin secretos)
    agents/dms-reviewer.json.example   Plantilla del agente revisor de PRs (sin secretos)
    steering/                      Contexto tecnico del agente
      - proyecto-dms.md, mapa-servicios.md, configuracion-tareas-constructivas.md   (AUTO-CARGADO)
      - generar-registro-document-sequences.txt, como-se-genera-item-categoria-menu-dms.txt   (AUTO-CARGADO)
      - configuracion-tareas-constructivas-plantillas.md   (BAJO DEMANDA: plantillas literales de subtareas/DevOps, las lee create-task)
      - mapa-servicios-relaciones.md   (BAJO DEMANDA: detalle service-to-service, no auto-cargado)
      - checklist-code-review.md   (BAJO DEMANDA: reglas del code review, la lee review-pr)
      - ejemplos/                  Tareas de ejemplo (TC, BAAS, MFE, batch, menus, DevOps) - BAJO DEMANDA (no auto-cargado)
    assets/                        Binarios (template DDP, estandar de datos PDF, graficas)
    skills/                        analyze-us, design-db, generate-sql, create-task, make-tc, review-us, review-pr
    SETUP-MCP-CREDENCIALES.md      Guia de setup del agente + MCP
    ESTADO-SESION-SUITE.md         Estado de trabajo entre sesiones
  scripts/                         jira-utils.ps1, generate_ddp.py, validate_sql.py, create_devops_scripts.py
  transcripciones-meets/           MEET-DMSDELIVER-XXXX.doc(x) (contenido ignorado por git; carpeta versionada)
  credenciales-jira.json           (por dev, ignorado por git)
  .gitignore
  README.md
```

El **agente activo** (con tokens) vive fuera del repo, en `~/.kiro/agents/dms-dev.json`.

---

## 9. Scripts utilitarios

| Script | Funcion |
|--------|---------|
| `scripts/jira-utils.ps1` | Modulo PowerShell para Jira API: `Upload-FileToJira`, `New-JiraIssue`, `Update-JiraIssue`, `New-JiraLink`, `Get-JiraAttachment`, `Get-DueDate`. Resuelve credenciales de forma portable. |
| `scripts/generate_ddp.py` | Genera el DDP `.docx` a partir del template en `.kiro/assets/`. |
| `scripts/validate_sql.py` | Valida un DDL `.sql` contra un PostgreSQL efimero en Docker (stubs de FK externas + `udf_super_admin_user_id()`). Detecta errores de sintaxis/tipos/constraints antes de crear la TC. |
| `scripts/create_devops_scripts.py` | Apoya la creacion de tickets DevOps de scripts. |

Todos son **portables**: detectan su raiz por `__file__` / `$PSScriptRoot`, sin rutas absolutas.

---

## 10. Referencia tecnica rapida

### Estandar de dominio de datos (PostgreSQL)

| Tipo | Sufijo | Dominio |
|------|--------|---------|
| PK / FK | `_id` | INTEGER |
| Monto | `_amt` | NUMERIC(18,3) |
| Flag | `_flag` | NUMERIC(1) |
| Fecha+hora | `_dt` | TIMESTAMP |
| Fecha | `_date` | DATE |
| Cantidad | `_qty` | INTEGER |
| Codigo | `_code` | VARCHAR(50) |
| Porcentaje | `_percentage` | NUMERIC(5,2) |
| Nombre | `_name` | VARCHAR(100) |
| Descripcion | `_description` | VARCHAR(200) |
| Comentarios | `_comments` | VARCHAR(4000) |

### Nomenclatura

| Elemento | Patron |
|----------|--------|
| Tabla negocio | `dms_<dominio>_<entidad>` |
| Tabla tecnica/maestro | `acm_awr_<entidad>` |
| Tabla relacion | `rel_<entidad1>_<entidad2>` |
| FK constraint | `fk_<tabla_ref>_TO_<tabla_actual>_<sufijo>` |
| UNIQUE INDEX | `UX_<tabla>_<columnas>` |
| INDEX | `IDX_<tabla>_<columna>` |
| Codigos tecnicos | snake_case en ingles |
| Nombres visibles | en espanol (sin acentos en valores de DB) |

### Formato DDL (.sql)

1. Comentario con tickets vinculados
2. Extensiones (si aplica)
3. `DO $$ DROP TABLE` (si son tablas nuevas)
4. `CREATE TABLE` (PK con GENERATED ALWAYS AS IDENTITY)
5. `ALTER TABLE ADD PRIMARY KEY`
6. `ALTER TABLE ADD CONSTRAINT FK` (auditoria + negocio)
7. `ALTER TABLE ADD CONSTRAINT CHECK` (si aplica)
8. `EXCLUDE USING gist` (si aplica)
9. `CREATE UNIQUE INDEX` (parciales con `WHERE deleted = 0`)
10. `CREATE INDEX` (para FK y filtros frecuentes)

> El detalle completo de estandares, reglas de subtareas (L1-L5), DevOps, menus/comandos y
> patrones tecnicos verificados esta en `.kiro/steering/` (auto-cargado por el agente).

---

## 11. Notas de seguridad

- Tokens reales SOLO en `~/.kiro/agents/dms-dev.json` (global) y `credenciales-jira.json` (raiz, ignorado).
- El repo nunca contiene secretos: solo `.example` y placeholders.
- Cada dev usa su propia cuenta/tokens (trazabilidad en Jira/Bitbucket).
- Si un token se expone, revocarlo y regenerarlo en
  https://id.atlassian.com/manage-profile/security/api-tokens

  
