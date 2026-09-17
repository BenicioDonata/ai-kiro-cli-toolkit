# Configuración de Tareas Constructivas - Jira

## Rol

Ingeniero Técnico Senior con conocimiento en PHP, PostgreSQL, patrón ADR, AWS, MongoDB, y Frontend a nivel técnico (JavaScript, CSS, Twig).

## Credenciales Jira

Path: `credenciales-jira.json` (raiz del toolkit)

## Proyecto Jira

- Proyecto: **Dev**
- URL: `https://devactiva.atlassian.net`
- Usuario: manuel.contrera
- **Asignación por defecto:** Todos los tickets creados se asignan a `manuel.contrera` (accountId: `712020:3ad9d631-5ff4-4a71-8d9c-2077331377f7`)

### Datos técnicos de la API Jira:

| Campo | API Field | Valor |
|-------|-----------|-------|
| Priority Medium | `priority.id` | `"3"` |
| Severity Sev-3 | `customfield_10109.id` | `"10092"` |
| Assignee manuel.contrera | `assignee.accountId` | `"712020:3ad9d631-5ff4-4a71-8d9c-2077331377f7"` |
| Issue Type Tarea | `issuetype.name` | `"Tarea"` |
| Issue Type Subtask | `issuetype.name` | `"Subtask"` |
| Issue Type Devops Task | `issuetype.name` | `"Devops Task"` |
| Link type Blocks | `type.name` | `"Blocks"` |
| Link type Implements | `type.name` | `"Polaris work item link"` |

### Credenciales:

Path: `credenciales-jira.json` (raiz del toolkit)

---

## Estructura de una Tarea Constructiva

### Tipo de ticket: "Tarea"

Es el ticket padre que agrupa las subtareas de desarrollo. Se linkea a las US funcionales del proyecto DMSDELIVER con relación "implements".

### Adjuntos de la Tarea Constructiva (padre):

- **`.sql`** → El maestro SQL con el DDL completo (CREATE TABLE, FK, IDX, UQ)
- **`.png`** → La imagen del DER exportada desde ERD Editor

### Prototipos en subtareas:

- Si en las US hay prototipos o imágenes que representen el frontend de las implementaciones, se adjuntan en las subtareas técnicas correspondientes (MFE, BAAS) como **"Prototipo"** hasta que se disponga de un Figma.
- Los prototipos se descargan de los adjuntos de la US en Jira y se suben a la subtarea con una nota: "Prototipo de referencia (fuente: DMSDELIVER-XXXX)"

**Nota:** Si al momento de crear la tarea el `.png` no existe en la carpeta OUTPUT, avisar al usuario para que lo exporte desde ERD Editor.

### Subtareas (Layers):

| Layer | Título | Descripción |
|-------|--------|-------------|
| L1 | BE + DB (BAAS + tabla) | Crear BAAS + CREATE TABLE + FK + IDX + UQ (unificado) |
| L2 | Menu DMS o Admin | Agregar módulo/agrupador/subitem + comandos/permisos |
| L3 | BAAS lectura (si aplica) | Solo cuando hay tabla secundaria que requiere BAAS de solo lectura separado del principal |
| L4 | MFE (Frontend) | Crear micro frontend |
| L5 | Batch (si aplica) | Crear proceso batch |
| ~~L6~~ | ~~Permisos~~ | **NO se crea** (ver regla abajo). La asignacion de comandos a un usuario/perfil se sobreentiende |

### Regla: NO crear subtarea L6 de Permisos (VERIFICADO con Manuel)

**A partir de ahora NO se crea la subtarea L6 (Aplicar permisos al usuario).** Una vez que los comandos/permisos existen (creados en la L2 sobre la tabla `objects`), se **sobreentiende** que hay que asignarlos a un usuario/perfil para poder utilizarlos. No hace falta una subtarea explicita para eso.

- Estructura estandar de subtareas ahora: **L1, L2 (si hay modulo/comandos), L3 (si aplica), L4, L5 (si aplica)**. Sin L6.
- **Excepcion:** si la asignacion de permisos implica algo **tecnico** puntual (un script/config no trivial que no sea la simple asignacion perfil<->comando), ahi si puede ir una subtarea. La regla es: la asignacion "comun" de permisos NO lleva subtarea; solo si hay trabajo tecnico real.

### Regla de dependencias por nivel LX (modelo hibrido) - VERIFICADO

El prefijo **LX** define el ORDEN DE DEPENDENCIA implicito. El equipo sabe que para ejecutar una LX deben estar hechas las anteriores (para la L3 hay que tener L1 y L2, etc.).

- **Dentro de la misma TC:** NO se linkean las subtareas entre si (nada de Blocks/is blocked by internos). El numero LX comunica la secuencia. Menos ruido, menos tokens.
- **Fuera de la TC / dependencias que el numero NO expresa:** SI se usan links `Blocks` / `is blocked by`. Casos tipicos:
  - DevOps de repos y DevOps de scripts -> el DevOps **blocks** la TC (DevOps = outwardIssue, TC = inwardIssue "is blocked by"). El DevOps es prerrequisito de la TC.
  - Dependencia entre TCs o epicas distintas.
  - Un batch (L5) que depende de un L3 de OTRA TC.
- **Varias subtareas del mismo nivel** (ej. dos L1 fundacionales donde una tiene FK a la tabla de la otra): usar **L1a / L1b** para desambiguar el orden, o dejar dos L1 y que el orden lo resuelva la dependencia de FK (primero la tabla referenciada). Confirmar preferencia con el usuario si hay ambiguedad.

### Regla de unificación BAAS + Tabla:

- **BAAS + CREATE TABLE van en la misma subtarea** (no se separan)
- Solo se separa un L3 adicional cuando hay una tabla secundaria que necesita un BAAS de solo lectura (read/find) aparte del BAAS principal

### Tablas técnicas (solo lectura / precarga):

- Son tablas `acm_awr_` que solo tienen lectura (no ABM desde el front)
- El título de la subtarea es: "Como desarrollador BE + DB debo crear el BAAS para la **lectura** de [Nombre]"
- BAAS: `baas-lookup-<nombre-tabla>` (siempre lookup)
- No necesitan MFE propio (son consumidas por otros servicios)
- Campos estándar obligatorios:
  - `_id` INTEGER GENERATED ALWAYS AS IDENTITY NOT NULL
  - `_code` VARCHAR(50) NOT NULL
  - `_name` VARCHAR(100) NOT NULL
  - `_description` VARCHAR(200)
  - `_visible` NUMERIC(1) NOT NULL DEFAULT 1
  - `_visible_order` INTEGER NOT NULL DEFAULT 99999
  - `_deleted` NUMERIC(1) NOT NULL DEFAULT 0
  - `_created_dt` TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP
  - `_created_user_id` INTEGER NOT NULL
  - `_updated_dt` TIMESTAMP
  - `_updated_user_id` INTEGER
  - `_deleted_dt` TIMESTAMP
  - `_deleted_user_id` INTEGER
- UQ **siempre** en `_code` WHERE `_deleted = 0` (REGLA: el codigo nunca puede repetirse en tablas acm_awr_, admin o solo lectura)
- Incluyen precarga con INSERT en la misma subtarea

### Tickets DevOps (tipo "Devops Task"):

| Tipo | Para qué | Notas |
|------|----------|-------|
| Ejecución de Scripts | Correr SQL en STAGE/PROD | Adjunta DDP + archivos .sql |
| Creación de Repos | Solicitar repos en Bitbucket | Un solo tkt para todos los repos necesarios |

### Regla: Cuándo NO se crean tickets DevOps

**No se crean tickets DevOps (ni de scripts ni de repos) cuando:**

1. El cambio es un **ALTER TABLE** sobre una tabla que ya existe en producción (agregar columna, agregar FK, agregar índice)
2. El cambio es una **precarga (INSERT/UPDATE)** sobre tablas existentes que ya están en producción
3. No se crean tablas nuevas (no hay CREATE TABLE)
4. El cambio es sobre un **stored procedure, function o trigger existente** (`CREATE OR REPLACE PROCEDURE/FUNCTION`, refactor de SP/función). Modifica un objeto que ya vive en prod, no crea tabla nueva. VERIFICADO con Manuel.
5. El objeto nuevo es una **function/SP de un REPORTE** (`CREATE FUNCTION fn_*` que consolida datos para un informe, sin crear tablas). Aunque el objeto sea nuevo, NO es una tabla -> el dev la lleva a STAGE/PROD en su flujo normal. Ej: fn_general_ledger (Mayor), fn_trial_balance (Sumas y Saldos), fn_balance_sheet (Balance General), fn_custom_report_balance (Balances Personalizados). VERIFICADO con Manuel.

En estos casos, **el dev es responsable de llevar el script hasta producción** como parte de su flujo normal de deploy.

**Sí se crean tickets DevOps cuando:**
- Hay CREATE TABLE de tablas nuevas (requiere ejecución coordinada en STAGE/PROD)
- Se necesitan repos nuevos (BAAS, MFE, Batch)

**Resumen rápido:**
| Situación | DevOps Scripts? | DevOps Repos? |
|-----------|----------------|---------------|
| CREATE TABLE nueva + BAAS nuevo | Sí | Sí |
| ALTER TABLE tabla existente | No | No |
| INSERT/UPDATE precarga tabla existente | No | No |
| CREATE TABLE nueva sin BAAS nuevo | Sí | No |
| REPORTE: function/SP nueva (fn_*) + BAAS nuevo (sin tabla) | No | Sí |
| CREATE OR REPLACE de SP/function existente | No | No |

---

## Nomenclatura de Servicios

### Según tipo de tabla:

| Tipo tabla | Prefijo tabla | BAAS | MFE |
|-----------|--------------|------|-----|
| Config/Admin | `acm_awr_` | `baas-lookup-<nombre-tabla>` | `mfe-admin-lookup-<nombre-tabla>` |
| Negocio/DMS | `dms_` | `baas-<nombre-tabla>` | `mfe-<nombre-tabla>` |
| Técnica (sin FE) | `acm_awr_` | Solo BAAS si necesita | No aplica |

**Nota:** El `<nombre-tabla>` se usa SIN el prefijo `dms_` ni `acm_awr_`.

### Ejemplos:

| Tabla | BAAS | MFE |
|-------|------|-----|
| `acm_awr_workshop_works` | `baas-lookup-workshop-works` | `mfe-admin-lookup-workshop-works` |
| `dms_workshop_receptions` | `baas-workshop-receptions` | `mfe-workshop-receptions` |
| `acm_awr_workshop_cones` | `baas-lookup-workshop-cones` | `mfe-admin-lookup-workshop-cones` |

---

## Comandos (Objects)

### Composición del `object_name`:

```
<nombre_mfe_sin_"mfe-"_con_underscores>.<accion>
```

- Se reemplaza `-` por `_` en el nombre del MFE
- Se quita el prefijo `mfe-`

### Acciones base:

| Acción | Descripción tipo |
|--------|-----------------|
| `read` | Permite leer un [Entidad] |
| `find` | Permite listar todos los [Entidades] |
| `create` | Permite crear un [Entidad] |
| `update` | Permite editar un [Entidad] |
| `delete` | Permite eliminar un [Entidad] |

### Acciones especiales (si la US lo requiere):

`cancel`, `import`, `export`, `approve`, `reject`, etc.

### Propiedades:

| Campo | Valor |
|-------|-------|
| `object_parent_id` | **El `object_id` del registro del MFE/módulo al que pertenecen los comandos** (ver regla abajo). Para admin: ID del submenu del agrupador |
| `object_name` | `<nombre>.<accion>` |
| `object_description` | Descripción del permiso |
| `object_type_id` | 2 (siempre para comandos) |

### REGLA CRÍTICA - `object_parent_id` de los comandos:

Los comandos (`object_type_id = 2`) **NO cuelgan de la raíz (`0`)**. Su `object_parent_id` es el **`object_id` del registro del propio módulo/MFE** al que pertenecen (el registro que se crea con `object_type_id = 1` para el MFE, o el submenu del agrupador en admin).

- El **registro del módulo DMS** (`object_type_id = 1`) es el que cuelga de la raíz → `object_parent_id = 0`.
- Los **comandos de ese módulo** (`object_type_id = 2`) cuelgan del módulo → `object_parent_id = <object_id del registro del módulo>`.
- En admin, los comandos cuelgan del submenu del agrupador → `object_parent_id = <object_id del submenu>`.

**Cómo se resuelve en la práctica:** el `object_id` del módulo normalmente se obtiene del mismo INSERT que crea el módulo (el `object_id` asignado a ese registro). Por eso en la subtarea L2 se debe indicar que el `object_parent_id` de los comandos es **"el `object_id` del registro del módulo/MFE creado"**, NO `0`.

**En las subtareas:** en la columna `object_parent_id` de la tabla de comandos poner **"del módulo &lt;mfe-nombre&gt;"** (o "del submenu &lt;agrupador&gt;" en admin), nunca `0`. El `0` en la tabla de comandos es un error recurrente a evitar.

### Ejemplos:

**Módulo DMS (services_staff):**
```
services_staff.read    → Permite leer un Personal de Servicio
services_staff.find    → Permite listar todos los Personales de Servicios
services_staff.update  → Permite editar un Personal de Servicio
```

**Menú Admin (workshop_works):**
```
workshop_works.read    → Permite leer un Trabajo de Taller
workshop_works.create  → Permite crear un Trabajo de Taller
workshop_works.update  → Permite actualizar un Trabajo de Taller
workshop_works.delete  → Permite eliminar un Trabajo de Taller
```

---

## Menú Admin - Agrupadores

### Reglas:

1. Si el agrupador **ya existe** → solo agregar el subitem dentro del agrupador existente
2. Si el agrupador **es nuevo** → primero crear el agrupador y luego agregar los subitems
3. Si hay **múltiples subitems** del mismo agrupador → todos van en la misma subtarea L2
4. El `object_parent_id` de los comandos de un admin es "del submenu del agrupador"

> **Plantilla literal** de la subtarea L2 (Admin): en `configuracion-tareas-constructivas-plantillas.md` (la lee el skill `create-task`).

---

## Menú DMS - Módulos

### Categoría de menú:

Cuando una US indica que un módulo debe aparecer **dentro de una categoría** existente (ej: "Desde la categoría de Proveedores, se debe acceder a Cuentas Corrientes"), en el INSERT de `objects` se usa el campo `object_title` para indicar la categoría:

```sql
INSERT INTO public.objects
(object_id, object_parent_id, object_name, object_description, object_path_menu_module, object_icono_menu_module, object_title, object_faq_path, object_param5, object_param6, object_isenabled, object_isdeleted, object_ispublic, object_type_id, object_visual_order, audit_dt, audit_usr)
VALUES(xxx, 0, 'mfe_nombre_tabla', 'Descripcion', 'Nombre Visible', 'bi bi-gear', 'NOMBRE_CATEGORIA', NULL, NULL, '/mfe/nombre-tabla/', 1, 0, 0, 1, orden, NOW(), 1);
```

- `object_title` = nombre de la categoría donde debe aparecer (ej: 'Proveedores')
- Esto debe indicarse en la subtarea L2 de comandos para que el dev lo tenga en cuenta

> **Plantilla literal** de la subtarea L2 (DMS) + el INSERT de `objects`: en `configuracion-tareas-constructivas-plantillas.md` (la lee el skill `create-task`).

**IMPORTANTE:** Siempre especificar en la description:
1. Que el registro del módulo es `object_type_id = 1` (este cuelga de la raíz: `object_parent_id = 0`)
2. El valor de `object_title` con la categoría donde debe aparecer
3. Los comandos son `object_type_id = 2` y su `object_parent_id` es el **`object_id` del registro del módulo creado** (NO `0`)

---

## BAAS - Subtarea L1 (unificado con tabla)

> **Plantilla literal** de la subtarea L1: en `configuracion-tareas-constructivas-plantillas.md` (la lee el skill `create-task`).

**IMPORTANTE:** 
- El SQL COMPLETO va siempre embebido en la description de la subtarea como code block (NO referir al adjunto)
- El dev debe poder ver la tabla sin salir del ticket
- Si es tabla técnica de solo lectura, incluir también el INSERT de precarga en un segundo code block

**TABLAS INVOLUCRADAS (para views/functions/informes):** Cuando la subtarea L1 involucra la creacion de views, functions o stored procedures para informes/reportes, se debe incluir una seccion 'Tablas involucradas en la view/function' listando todas las tablas que la consulta necesita con una breve descripcion de que dato aporta cada una. Esto le da al dev el contexto completo de las fuentes de datos.

**PROCESOS AUTOMATICOS:** Cuando una US describe un proceso que se ejecuta automáticamente al confirmar una acción (ej: "al ingresar el comprobante, actualizar la ficha del repuesto y el kardex"), esa lógica es **interna del BAAS** y se documenta en la misma subtarea L1 del servicio que la dispara. No se crea una subtarea separada. Se incluye en la description del L1 como sección "Logica automatica al confirmar:" listando las acciones y las tablas/servicios que se afectan.

---

## MFE - Subtarea L4

> **Plantilla literal** de la subtarea L4: en `configuracion-tareas-constructivas-plantillas.md` (la lee el skill `create-task`).

**IMPORTANTE:** El link al ticket DevOps de repos se pone inline en el texto del requerimiento para que el dev sepa dónde se pidió el repo.

**LINKS CLICKEABLES EN DESCRIPTION:** Los criterios de aceptación y el link al DevOps de repos en las subtareas deben ser **links clickeables** (formato ADF con `marks: [{type: "link", attrs: {href: "URL"}}]`). No texto plano. El dev debe poder hacer click y ir directo al ticket.

**FIGMA:** Si alguna US tiene link a Figma en su descripción, se incluye en la sección "Nota a tener en cuenta" de la subtarea MFE como link clickeable.

**SERVICIOS INVOLUCRADOS:** En las subtareas de BAAS y MFE se agrega una sección listando los servicios existentes que interactúan/se consumen. Ejemplo:
```
Servicios involucrados:
- baas-workshop-appointments (lectura de turnos)
- baas-workshop-vehicles (buscador de vehiculos)
```
Esto le da al dev una idea de qué otros servicios necesita consumir o integrar.

---

## Batch - Subtarea L5

### Nomenclatura: `batch-<accion>-<nombre-tabla>`

> **Plantilla literal** de la subtarea L5 (Batch): en `configuracion-tareas-constructivas-plantillas.md` (la lee el skill `create-task`).

---

## DevOps Task - Ejecución de Scripts

> **Plantilla literal** (título + descripción + adjuntos): en `configuracion-tareas-constructivas-plantillas.md` (la lee el skill `create-task`).

### DDP:

El DDP contiene una sección "Scripts" con lista numerada. Los nombres en el DDP deben coincidir con los nombres de los archivos .sql adjuntos.

---

## DevOps Task - Creación de Repos

> **Plantilla literal** (título + descripción con la lista de repos): en `configuracion-tareas-constructivas-plantillas.md` (la lee el skill `create-task`).

**Un solo tkt DevOps para TODOS los repos necesarios.**

### Linkeo:

- El DevOps Task **BLOQUEA** a la Tarea Constructiva (el DevOps es prerrequisito: sin repos/scripts no se puede construir). Relacion **"Blocks"** con esta direccion inequivoca:
  - **outwardIssue = DevOps Task** (el que bloquea, "blocks")
  - **inwardIssue = Tarea Constructiva** (la bloqueada, "is blocked by")
  - En la API: `Blocks` tiene `outward='blocks'`, `inward='is blocked by'`. Debe leerse "DevOps **blocks** TC" / "TC **is blocked by** DevOps".
  - **En la llamada REST `POST /issueLink` (VERIFICADO empiricamente en esta instancia):** el issue que BLOQUEA (prerrequisito) se pasa como **`inwardIssue`** y el bloqueado como **`outwardIssue`**. Resultado: desde el prerrequisito se lee "blocks -> bloqueado" y desde el bloqueado "is blocked by <- prerrequisito". (Es contraintuitivo respecto al `outward='blocks'` de la definicion del tipo; guiarse por este patron verificado.) Ej: para "DevOps blocks TC" -> `inwardIssue=DevOps`, `outwardIssue=TC`.
  - SIEMPRE verificar el resultado tras crear: GET del issue prerrequisito debe mostrar "blocks -> <bloqueado>". Si salio al reves, borrar el link (DELETE /issueLink/{id}) y recrear invirtiendo inward/outward.
- La Tarea Constructiva se linkea con relación **"implements"** (Polaris work item link) a todas las US funcionales que implementa.
  - Link type name en API: `"Polaris work item link"`
  - inward: `"is implemented by"`, outward: `"implements"`
  - El inwardIssue es la TC (DEV-XXXX), el outwardIssue es la US (DMSDELIVER-XXXX)
- **Dependencia puntual a nivel SUBTAREA (no TC):** cuando una dependencia externa (ej. otra TC/subtarea tecnica de la que dependemos, como Puntos de Venta DEV-4361) afecta solo a UNA subtarea tecnica, el `Blocks` va sobre esa SUBTAREA, no sobre la TC ni las US. Direccion: el ticket del que dependemos = outwardIssue (blocks), nuestra subtarea = inwardIssue (is blocked by). Asi el dev ve exactamente que tarea esta bloqueada.
- En las subtareas de BAAS y MFE se referencia el link al DevOps inline en el texto del requerimiento.

### REGLA OBLIGATORIA - Link al DevOps de repos en subtareas L1 y L4:

**PROBLEMA RECURRENTE A EVITAR:** No dejar textos tipo "(link al tkt DevOps repos pendiente)" en las subtareas.

**ORDEN CORRECTO DE CREACION:**
1. Crear PRIMERO el DevOps Task de repos (para obtener su key DEV-XXXX)
2. Crear la TC y las subtareas ya con el link clickeable al DevOps de repos embebido

**FORMATO DEL LINK (ADF clickeable, NO texto plano):**
- En la subtarea L1 (BAAS): en el requerimiento "crear el baas-xxx" el link debe ser clickeable:
  ```
  crear el baas-xxx -> [DEV-XXXX](https://devactiva.atlassian.net/browse/DEV-XXXX)
  ```
  En ADF: `marks: [{type: "link", attrs: {href: "https://devactiva.atlassian.net/browse/DEV-XXXX"}}]`
- En la subtarea L4 (MFE): idem para "Crear el MFE mfe-xxx -> link clickeable al DevOps"
- Aplica tanto al repo de BE (BAAS) como al de FE (MFE), ambos apuntan al MISMO DevOps de repos

**VERIFICACION:** Antes de dar por completa una TC, revisar que TODAS las subtareas L1 y L4 tengan el link clickeable al DevOps de repos (no texto "pendiente").

### REGLA - Acceso desde landing (modulos DMS dentro de un contenedor):

Cuando un modulo DMS se accede desde una landing page existente (ej: `mfe-accounting-postings` que agrupa modulos de asientos/imputaciones), la subtarea L4 del MFE DEBE especificar explicitamente:
- Que hay que agregar el acceso/link al nuevo modulo DESDE la landing correspondiente
- Nombre exacto del MFE landing (ej: mfe-accounting-postings)
- Ejemplo de texto: "Agregar el acceso al modulo en la landing page mfe-accounting-postings (donde se arma el menu de modulos de imputaciones/asientos)"

### Propiedades del DevOps Task:

- **Prioridad:** Medium (`priority.id = "3"`)
- **Severity:** Sev-3 (`customfield_10109.id = "10092"`)
- **Assignee:** manuel.contrera
- **Fecha de vencimiento (duedate):** Se calcula según el día de creación:
  - Lunes → Viernes
  - Martes → Viernes
  - Miércoles → Viernes
  - Jueves → Lunes (semana siguiente)
  - Viernes → Martes (semana siguiente)

### Generación del DDP:

- Se usa el template: `.kiro/assets/ddp-stage-prod-template.docx`
- Se escribe dentro de la celda "Instancias DMS (RESPETAR EL ORDEN)" los nombres de los .sql
- Script generador: `scripts\generate_ddp.py`
- Nombre del archivo: `DDP_STAGE_PROD_<nro_ticket>.docx`

### Adjuntos del DevOps de Scripts:

1. `DDP_STAGE_PROD_XXXX.docx` (generado con python-docx)
2. Archivos `.sql` (los mismos que se generaron en el OUTPUT)

### Adjuntos de la Tarea Constructiva:

1. `.png` del DER (exportado de ERD Editor)
2. `.sql` maestro (DDL completo)

---

## Colores del DER (ERD Editor)

| Color | Significado |
|-------|-------------|
| 🔵 `#2196F3` | Tablas nuevas |
| 🟡 `#CDDC39` | Tablas existentes que se modifican (se agrega columna/campo nuevo con ALTER TABLE ADD COLUMN) |
| 🟢 `#4CAF50` | Tablas que ya existen y solo son FK referencial |
| 🟣 `#9C27B0` | Memos/notas |

### Regla de FK de auditoría en el DER:

- Las FK de auditoría (`_created_user_id`, `_updated_user_id`, `_deleted_user_id`) **NO se representan en el DER** (ni como relación ni como tabla `users` verde).
- Se sobreentiende que siempre apuntan a `users(user_id)`.
- En el `.sql` sí van como ALTER TABLE ADD CONSTRAINT (siempre).
- Solo se dibuja la tabla `users` en el DER cuando hay una FK de **negocio** (ej: `responsible_user_id`, `assigned_user_id`).

### Regla de integridad DER vs SQL:

- El DER debe ser un **reflejo exacto** del SQL generado.
- **Todos los campos** del CREATE TABLE deben estar en el DER (incluidos los campos estándar de auditoría y los de tablas `acm_awr_`).
- **Todas las UQ** (UNIQUE INDEX) del SQL deben estar marcadas en el DER con la propiedad `options` incluyendo el bit 4 (Unique). Para UQ compuestas, marcar al menos el primer campo del índice.
- Si se corrige el SQL, se debe corregir el DER y viceversa.

### Orden de campos en las tablas (DER y SQL):

1. **PK** (`_id`) siempre primero
2. **FK** (todas las foreign keys, sin importar el tipo de relación) inmediatamente después de la PK
3. **Campos de negocio** agrupados lógicamente:
   - Campos de texto (VARCHAR)
   - Flags (`_flag`, NUMERIC(1))
   - Montos (`_amt`, NUMERIC(18,3))
   - Porcentajes (`_percentage`, NUMERIC(5,2))
   - Cantidades (`_qty`, INTEGER)
   - Fechas (`_date`, `_dt`)
4. **Campos estándar `acm_awr_`** (si aplica): `_visible`, `_visible_order`
5. **Campos de auditoría** siempre al final: `_deleted` / `_deleted_flag`, `_created_dt`, `_created_user_id`, `_updated_dt`, `_updated_user_id`, `_deleted_dt`, `_deleted_user_id`

### Comentarios de campos de auditoría:

- Todos los campos de auditoría llevan el comentario **"Auditoria"** sin excepción.
- No se pone "FK - User creacion", "Creado", "Modificado", etc. — solo **"Auditoria"**.

### Tablas modificadas (amarillas) en el DER:

- Si una tabla existente solo recibe un ALTER TABLE ADD COLUMN **sin relación FK** con las tablas nuevas del DER, **NO se agrega visualmente** al DER.
- Se documenta solo en el SQL (ALTER TABLE) y en el memo del DER como nota informativa.
- Si la tabla modificada **tiene relación FK** con alguna tabla nueva del DER, entonces sí se dibuja (color amarillo `#CDDC39`).
- Si la tabla modificada recibe una **FK a una tabla externa existente** (no un simple flag o campo suelto), se genera un DER documentando la relación aunque no haya tablas nuevas. En este caso la tabla modificada va en amarillo y la tabla referencial en verde.
- En DERs de tablas modificadas (amarillas), solo se muestran: **PK + campos nuevos** (FK y campos de negocio agregados). No se repiten los campos que ya existían.

### Selectores = FK a tablas técnicas:

- Cuando una US indica un campo con "Selector con los valores X, Y, Z" → **SIEMPRE** se crea una tabla técnica `acm_awr_` con precarga de esos valores.
- **NUNCA** se usa VARCHAR con CHECK constraint para campos que son selectores en la pantalla.
- El BAAS devuelve todos los valores de la tabla y el FE filtra/muestra según el contexto.
- **Excepción (flags):** Si el selector tiene exactamente **2 valores binarios** (Si/No, Activo/Inactivo, Interno/Externo, Fiscal/No Fiscal), se usa un **flag NUMERIC(1)** en la DB y el FE lo presenta como selector/toggle. No se crea tabla técnica para estos casos.

#### Análisis de campos multi-valor (regla ampliada - VERIFICADO con Manuel 15/09):

**La palabra "Selector" NO es obligatoria en la US para disparar el análisis.** Si al leer la tabla de campos de una US se detecta que **un campo puede tomar más de un valor**, hay que ANALIZAR ACTIVAMENTE cuál de estos 3 casos corresponde (no asumir ni por defecto tabla, ni por defecto flag):

1. **¿Lo ELIGE el usuario o lo CALCULA el sistema?**
   - Si el valor **se deriva/calcula** de otro dato (no lo elige el usuario) → **NO se persiste como selector**: se deriva en runtime. Ej.: el "Estado" No Aplicado / Parcialmente Aplicado / Aplicado de un comprobante se deriva del saldo (`applied_amt` vs `total_amt` + `paid_flag`), NO es tabla ni columna de estado (patrón `dms_supplier_invoices`). Error a evitar: crear una tabla técnica para un valor que en realidad es calculado.
2. **Si lo elige el usuario y son exactamente 2 valores binarios ESTABLES (no van a mutar)** → **flag `NUMERIC(1)`**. Más liviano; no justifica tabla ni BAAS de lectura.
3. **Si son más de 2 valores, O son 2 pero pueden CRECER/MUTAR a futuro** → **tabla técnica `acm_awr_`** (+ precarga + BAAS de lectura). La **extensibilidad manda sobre la cantidad actual**: ej. "Forma de Ingreso" (Repuestos/Descriptiva) eran 2 valores pero el funcional confirmó que puede sumar más → fue tabla técnica, NO flag (DMSDELIVER-1815, consulta 3).

- **Criterio de mutabilidad:** 2 valores fijos que no van a cambiar → flag; 2 valores con señal de que puede crecer → tabla. **Ante la duda sobre si va a mutar, es un punto para consultar (TL/funcional), NO asumirlo.**

### Campos "Carga Automática" derivados de otro campo:

- Si un campo dice "Carga Automática" y su valor viene de una relación con otro campo ya seleccionado (ej: "Moneda Origen" que viene de la Sub Cuenta), **NO se guarda en la tabla**.
- Se obtiene en runtime haciendo JOIN con la tabla del campo FK relacionado.
- Ejemplo: la moneda de un comprobante se hereda de `dms_supplier_accounts.supplier_account_currency_id`, no se duplica en la tabla del comprobante.

---

## Estándar Dominio de Datos (PostgreSQL)

| Tipo | Sufijo | Dominio |
|------|--------|---------|
| PK | `_id` | INTEGER |
| FK | `_id` | INTEGER |
| Monto | `_amt` | NUMERIC(18,3) |
| Flag | `_flag` | NUMERIC(1) |
| Fecha+hora | `_dt` | TIMESTAMP |
| Fecha | `_date` | DATE |
| Cantidad | `_qty` | INTEGER |
| Código | `_code` | VARCHAR(50) |
| Porcentaje | `_percentage` | NUMERIC(5,2) |
| Nombre | `_name` | VARCHAR(100) |
| Descripción | `_description` | VARCHAR(200) |
| Comentarios | `_comments` | VARCHAR(4000) |

---

## Formato DDL (.sql)

1. Comentario con tickets vinculados
2. Extensiones (si aplica)
3. DO $$ DROP TABLE
4. CREATE TABLE (PK con GENERATED ALWAYS AS IDENTITY)
5. ALTER TABLE ADD PRIMARY KEY
6. ALTER TABLE ADD CONSTRAINT FK (auditoría a users + negocio)
7. ALTER TABLE ADD CONSTRAINT CHECK (si aplica)
8. EXCLUDE USING gist (si aplica)
9. CREATE UNIQUE INDEX (parciales con WHERE deleted = 0)
10. CREATE INDEX (para FK)

---

## Convenciones de Nomenclatura

| Elemento | Patrón |
|----------|--------|
| Tabla negocio | `dms_<dominio>_<entidad>` |
| Tabla técnica/maestro | `acm_awr_<entidad>` |
| Tabla relación | `rel_<entidad1>_<entidad2>` |
| Columnas | `<prefijo_entidad>_<atributo>` |
| FK constraint | `fk_<tabla_ref>_TO_<tabla_actual>_<sufijo>` |
| CHECK | `chk_<tabla>_<validacion>` |
| EXCLUDE | `ex_<tabla>_<descripcion>` |
| UNIQUE INDEX | `UX_<tabla>_<columnas>` |
| INDEX | `IDX_<tabla>_<columna>` |
| Códigos técnicos | snake_case en inglés |
| Nombres visibles | en español |

---

## Paths de Trabajo

| Path | Descripción |
|------|-------------|
| `.kiro/steering/` | Estandares, config TC y reglas (auto-cargado). Los ejemplos (`ejemplos/`) y el detalle service-to-service (`mapa-servicios-relaciones.md`) NO se auto-cargan: se leen bajo demanda |
| `.kiro/assets/` | Binarios (template DDP, estandar de datos, graficas) usados por scripts |
| `scripts/` | Scripts utilitarios (jira-utils.ps1, generate_ddp.py) |
| `credenciales-jira.json` | Credenciales API Jira (raiz, NO versionada) |

**Datos de trabajo (por MCP / workspace, ya NO carpetas locales):**

| Fuente | Cómo se accede |
|--------|----------------|
| US de una épica (INPUT) | MCP Jira: `jira_get /rest/api/3/issue/DMSDELIVER-XXXX` |
| MEET de refinamiento (INPUT) | Directorio local `transcripciones-meets/MEET-DMSDELIVER-XXXX.doc(x)` (si existe; si no, se sigue sin meet) |
| Repos de servicios (mapeo) | MCP Bitbucket: `bb_get /repositories/fordar/<repo>/...` |
| DERs existentes (contexto) | MCP Bitbucket: `bb_get /repositories/fordar/erd-documents/src/develop/...` (el repo erd-documents usa la rama **develop**, no master/main) |
| OUTPUT (DER + SQL) | Repo `erd-documents` del workspace: `erd-documents/DMSDELIVER-XXXX/` |

---

## Flujo Completo

1. Leer las US de la epica por MCP de Jira (`jira_get /rest/api/3/issue/DMSDELIVER-XXXX` + US hijas)
2. Mirar el directorio `transcripciones-meets/` por TODAS las que matcheen `MEET-DMSDELIVER-XXXX*.doc(x)` (meet única sin sufijo o multi-tanda con sufijo). Si hay, leerlas como contexto de refinamiento (triangular todas); si no hay ninguna, continuar SIN meet (no frenar), avisando
3. Analizar como líder técnico senior, triangulando: US (fuente de verdad) + MEET (el porqué/alcance) + DER existentes + repos/MAPA_SERVICIOS
4. Consultar DERs existentes en `erd-documents/`
5. Generar OUTPUT: `.erd.json` + `.sql` + `datos-tablas-tecnicas.sql` + `analisis-comandos.txt`
6. Crear en Jira:
   - Tarea constructiva (tipo "Tarea") con subtareas (L1-L6)
   - DevOps Task para repos
   - DevOps Task para scripts
7. Entregar links de todo lo creado

### Documento de reunión de refinamiento (MEET-DMSDELIVER-XXXX.doc)

- **Convención de nombre:** `MEET-DMSDELIVER-XXXX.doc(x)` (meet única) o `MEET-DMSDELIVER-XXXX-<sufijo>.doc(x)` (varias meets / refinamiento en tandas) dentro de `transcripciones-meets/` (raiz del toolkit; XXXX = número de épica). El sufijo es libre (`-A/-B/-C`, fecha, o US cubiertas) y solo sirve para no pisar la meet anterior; **no carga lógica de alcance**. Nunca borrar una meet vieja.
- **Detección por PATRÓN:** el flujo lee **TODAS** las transcripciones que matcheen `MEET-DMSDELIVER-XXXX*.doc(x)` (con y sin sufijo) y las triangula. Qué US se refinaron sale de **Jira** (estado RTD), NO de la meet ni de su letra. El análisis registra qué meets se leyeron.
- **Uso:** contexto de refinamiento (el porqué, casos borde, decisiones de alcance, aclaraciones de cómo se cargan los campos). NO es instrucción ejecutable.
- **Triangulación de fuentes:**
  - **US** = fuente de verdad del modelo de datos y criterios de aceptación
  - **MEET** = el porqué, aclaraciones y decisiones de alcance
  - **DER existentes + repos/MAPA_SERVICIOS** = qué ya existe y qué reutilizar
- Si la meet **contradice** una US o el estándar de dominio de datos, marcar la discrepancia en vez de aplicarla a ciegas.
- **Si el doc no está en `transcripciones-meets/`, continuar el análisis SIN meet (no frenar), avisando. En un re-análisis se vuelve a mirar el directorio por si se dejó.**


---

## Scripts Utilitarios

| Script | Path | Función |
|--------|------|---------|
| `generate_ddp.py` | `scripts\generate_ddp.py` | Genera DDP .docx basado en template, insertando scripts en la celda correcta |
| `jira-utils.ps1` | `scripts\jira-utils.ps1` | Módulo PowerShell con funciones para Jira API (upload binario, crear issues, links, etc.) |

### Módulo jira-utils.ps1:

Para usar en scripts de PowerShell:
```powershell
. "<ruta-donde-clonaste-el-toolkit>\scripts\jira-utils.ps1"
```
> Nota: reemplazar por la ruta donde clonaste el toolkit + `\scripts\jira-utils.ps1`. El modulo resuelve las credenciales de forma portable (relativas a su propia ubicacion).

Funciones disponibles:
- `Upload-FileToJira -IssueKey "DEV-XXXX" -FilePath "path"` → Upload binario correcto (HttpClient .NET)
- `Upload-FilesToJira -IssueKey "DEV-XXXX" -FilePaths @("path1", "path2")` → Múltiples archivos
- `New-JiraIssue -Fields @{...}` → Crear issue, retorna key
- `Update-JiraIssue -IssueKey "DEV-XXXX" -Fields @{...}` → Actualizar issue
- `New-JiraLink -InwardKey "DEV-A" -OutwardKey "DEV-B" -LinkType "Blocks"` → Crear link
- `Get-JiraAttachment -IssueKey "DMSDELIVER-XXXX" -FileNamePattern "*prototipo*" -OutputPath "path"` → Descargar attachment
- `Get-DueDate` → Calcula fecha de vencimiento según regla de días

**IMPORTANTE:** Siempre usar `Upload-FileToJira` para adjuntar archivos. NO usar el método manual de multipart con UTF-8 (corrompe binarios como .png y .docx).

**ENCODING:** No usar caracteres unicode (→, ←, ✓, etc.) en los textos que se envían a Jira via API. Al hacer GET + manipulación + PUT se corrompe el encoding. Usar siempre `->` como separador en vez de flechas unicode.

---

## PATRONES TECNICOS QUE FUNCIONAN (optimizacion de tokens - NO reintentar lo que falla)

> Esta seccion documenta metodos verificados para no repetir intentos fallidos. Actualizar cada vez que se descubra algo nuevo.

### Ejecucion de PowerShell + Jira API (VERIFICADO)

**REGLA DE ORO:** para CUALQUIER operacion con Jira, escribir un archivo `.ps1` en disco (con la tool `write`) y ejecutarlo con:
```
powershell.exe -NoProfile -ExecutionPolicy Bypass -File "ruta\al\script.ps1"
```
NO usar `powershell -Command "..."` con scripts inline complejos: el quoting del shell corrompe el comando y da `exit code 1` sin stdout/stderr (falla silenciosa).

**Cargar el modulo:** `. "<ruta-al-toolkit>\scripts\jira-utils.ps1"` (resuelve credenciales de forma portable, relativas a su ubicacion)
- El modulo imprime un banner `jira-utils.ps1 cargado OK` en stdout. Es normal, ignorarlo.
- Variables disponibles tras cargarlo: `$script:encoded` (Basic auth base64), `$script:baseUrl`, `$script:assignee` (accountId de manuel.contrera).
- Credenciales JSON: campos `jira_email`, `jira_api_token`, `jira_base_url`.

**Leer resultados:** NO confiar en el stdout del shell para datos (se pierde/corrompe). SIEMPRE volcar el resultado a un archivo `_nombre.txt` con `Out-File -Encoding UTF8` y leerlo con la tool `read` o `grep`. El shell devuelve solo `Write-Output "done"`.

### Descripciones ADF grandes -> usar JSON, NO here-strings (VERIFICADO)

**PROBLEMA:** un `.ps1` con un hashtable ADF grande o un here-string `@"..."@` extenso falla el parseo en este entorno (`exit code 1` sin mensaje, hasta `Get-Content` sobre el archivo puede fallar).

**SOLUCION VERIFICADA:**
1. Escribir el payload completo del issue como archivo `.json` (con la tool `write`), estructura `{ "fields": { ... "description": { ADF } } }`.
2. Script `.ps1` minimo que lo postea:
```powershell
. "C:\...\scripts\jira-utils.ps1"
$headers = @{ Authorization = "Basic $script:encoded"; "Content-Type" = "application/json" }
$body = Get-Content "C:\...\payload.json" -Raw -Encoding UTF8
try {
    $r = Invoke-RestMethod -Uri "$script:baseUrl/rest/api/3/issue" -Headers $headers -Method Post -Body ([System.Text.Encoding]::UTF8.GetBytes($body))
    ("CREADA: " + $r.key) | Out-File "C:\...\_res.txt" -Encoding UTF8
} catch {
    $m = "ERROR: " + $_.Exception.Message
    if ($_.ErrorDetails) { $m += " DETAIL: " + $_.ErrorDetails.Message }
    $m | Out-File "C:\...\_res.txt" -Encoding UTF8
}
Write-Output "done"
```
3. Para ACTUALIZAR: mismo patron con `-Method Put` sobre `/rest/api/3/issue/DEV-XXXX` y payload `{ "fields": { "description": { ADF } } }`.
- Hashtables PS chicos (updates simples, links) SI funcionan con `New-JiraIssue`/`Update-JiraIssue`. Solo los ADF grandes conviene pasarlos por JSON.

### Descargar attachment de una US (VERIFICADO)
1. GET `/rest/api/3/issue/DMSDELIVER-XXXX?fields=summary,attachment` -> obtener `id` y `filename` de cada adjunto (volcar a archivo y leer).
2. Descargar por id: `Invoke-WebRequest -Uri "$script:baseUrl/rest/api/3/attachment/content/<id>" -Headers @{Authorization="Basic $script:encoded"} -OutFile <dest>`.
3. Guardar en `OUTPUT\DMSDELIVER-XXXX\prototipos\` con nombre `DMSDELIVER-XXXX_descripcion.png`.

### Adjuntar archivo a un ticket (VERIFICADO)
`Upload-FileToJira -IssueKey "DEV-XXXX" -FilePath "ruta"` (imprime `ADJUNTO OK: archivo -> DEV-XXXX`). No usar multipart manual.

### Consultar estado de un ticket (subtareas, links, labels) (VERIFICADO)
GET `/rest/api/3/issue/DEV-XXXX?fields=summary,status,subtasks,issuelinks,labels,parent`, iterar y volcar a `.txt`.

### Menu-component (patron DEV-3728)
Cuando una US pide el menu de un modulo DMS con submodulos (patron `mfe-*-menu-component`, analogo a `mfe-sps-menu-component`), va en su PROPIA subtarea de front (rol FS), separada de la L2 (que crea el modulo en `objects` + comandos) y del MFE de listado (L4). Adjuntarle el prototipo del menu que trae la US.

### Nomenclatura de menu-component
El nombre del `mfe-*-menu-component` se alinea al DOMINIO/entidad principal de la epica (ej. `mfe-work-orders-menu-component`), no al nombre generico del modulo. Confirmar el nombre con el usuario si hay ambiguedad, y si se renombra un repo, actualizar TAMBIEN el DevOps de repos para que coincida.

### Comandos no definidos por US
NO crear comandos/permisos que ninguna US del alcance respalde (ej. `close`/`reopen` para submodulos como "Reapertura OR" cuya US aun no esta refinada). Dejarlos pendientes y contemplar solo la estructura del menu. Se agregan cuando se refine la US correspondiente.

### Reportes contables = funcion SQL (patron familia Balances y Mayores) - VERIFICADO

Un INFORME/REPORTE contable (Mayor, Balance de Sumas y Saldos, Cuadro de Balance, Balances Personalizados, etc.) NO crea tablas: es solo lectura sobre los Asientos (`dms_journal_entries`/`dms_journal_entry_lines`) y el plan de cuentas.

- **Objeto nuevo = funcion SQL** `fn_*` que consolida en la BASE (por performance): ajuste por inflacion POR ASIENTO, running sum (Mayor), doble agregacion acumulado/periodo (Sumas y Saldos), rollup jerarquico via CTE recursivo sobre `parent_id` (Balance General). El BAAS solo orquesta (valida filtros, llama la funcion, formatea, dispara impresion). NO calcular en PHP (traer miles de filas y acumular en loop es el peor escenario). NO usar view (los filtros son dinamicos).
- **Sin DevOps de scripts** (la funcion la lleva el dev), **si DevOps de repos** (BAAS + MFE nuevos).
- **Sin DER** (no hay tablas). El OUTPUT es el `.sql` de la funcion (se adjunta a la TC) + analisis.
- Estructura de subtareas: **L1** (BAAS + funcion), **L2** (modulo DMS + comandos), **L4** (MFE + acceso desde la landing). Sin L5/L6.
- Nivel "Cuenta" = `chart_of_account_is_leaf = 1` (las hoja, imputables). Los agrupadores (Titulo/Subtitulo/Rubro/Subrubro) totalizan por `parent_id`.
- Campo "Ajusta por Inflacion" = `chart_of_account_inflation_adjustment_flag` (epica 1123/DEV-4481).
- Dependencia: los reportes van `blocked by` la TC de Asientos (DEV-4493, US-1575), porque leen `dms_journal_entries`.

### Landing que agrupa informes (patron mfe-accounting-postings / mfe-ledger-balances) - VERIFICADO

Un modulo DMS "landing" (ej. `mfe-ledger-balances` = 'Balances y Mayores', o `mfe-accounting-postings`) agrupa varios informes/submodulos como cards.

- La landing es un MFE **sin BAAS**: solo arma el menu de cards en un array PHP en la Action Home (`getModules()`), cada item `{ title_key, description_key, url }`. Los no habilitados van con `url => '#'`; al implementar un informe se cambia su card de `#` a `/mfe/<informe>/`.
- Cada informe (submodulo) tiene su **propio registro de modulo** en `objects` (object_type_id=1, object_title='Contabilidad') + sus comandos. Se accede desde la landing pero la seguridad/visibilidad la da su propio modulo.
- La landing PUEDE tener comandos propios (`find`/`read`) para controlar por perfil si se muestra en el menu (decision de Manuel), aunque el patron mfe-accounting-postings original no los tenia (`commands=[]`, acceso por module_code).
- Los comandos de reporte suelen ser `find` (listar/ejecutar el informe) + `read` + `print`. El `find` con filtros cubre la "ejecucion".

### Impresion PDF de reportes = document-templates + templates-merge (NO Superset) - VERIFICADO

La impresion de un reporte a PDF usa: el BAAS arma los datos -> `baas-document-templates` (obtiene la plantilla por `entity_code`) -> `baas-templates-merge` (`POST /{dsn}/merge`, fusiona plantilla Twig + datos) -> PDF. El CSV se genera directo (sin templates-merge). **NO se usa Superset** (Superset es solo dashboards/analitica; definido en refinamiento con Ariel). Repos `baas-document-templates` y `baas-templates-merge` clonados y mapeados en MAPA_SERVICIOS.

### Discrepancia funcional pendiente (marcar, no frenar) - VERIFICADO

Cuando el criterio contable difiere de la letra de la US/MEET (ej. DMSDELIVER-1679: acumulado "todo el ejercicio" del MEET vs "hasta Fecha Hasta" contable), se implementa el criterio contable, se marca la DISCREPANCIA en el `.sql` + la subtarea + el mapa, y se deja la validacion al funcional SIN frenar la creacion de la TC (la discrepancia suele ser un cambio menor y aislado). Dejar un `PENDIENTE-VALIDACION-*.md` en el OUTPUT de la epica para retomar en otra sesion.

---

### Dependencias Python:

- `python-docx` (instalado)
- `lxml` (viene con python-docx)

---

## Notas de Implementación

### Lectura de tablas de campos en las US:

Las US funcionales incluyen tablas con la definición de cada campo. Estas tablas son la **fuente de verdad** para el modelo de datos:

| Columna de la US | Qué define para el modelo |
|------------------|--------------------------|
| **Campo** | Nombre del campo → nombre de columna en la tabla |
| **Obligatorio** | Si = NOT NULL / No = nullable |
| **Descripción** | Qué representa → comment del campo en el DER |
| **Observaciones** | Cómo se carga el dato: |
| | - "Carga Manual" → campo editable por el usuario |
| | - "Selector con valores X, Y" → FK a tabla técnica (NO VARCHAR con CHECK) |
| | - "Carga Automática" → se calcula, hereda o setea por el sistema (puede no ser editable) |
| | - "Carga Manual, dato numérico de N decimales" → NUMERIC(18,N) |
| | - "Carga Manual, dato numérico de N dígitos" → VARCHAR(N) si es código, INTEGER si es cantidad |
| **Es fuente externa?** | Si + nombre de tabla → es FK a esa tabla. No → campo propio de la entidad |

**Reglas derivadas:**
- Si "Obligatorio = Si" → el campo es NOT NULL en el SQL
- Si "Selector" → SIEMPRE es FK a una tabla (técnica o de negocio), nunca un VARCHAR con valores fijos
- Si "Carga Automática" en función a otro campo seleccionado → no se guarda en la tabla (se obtiene en runtime del campo FK relacionado). Ej: "Moneda Origen" que viene de la Sub Cuenta seleccionada
- Si "Es fuente externa? Si" → es una FK y debe tener su relación en el DER
- Los prototipos/imágenes adjuntas complementan la información de las tablas y pueden revelar sub-listados o datos no explícitos en el texto

### Creación de tickets via API:

1. **SIEMPRE preguntar en qué épica se crean las tareas constructivas antes de proceder**
2. **SIEMPRE agregar el label `kiro_tasks`** a todos los tickets creados (Tareas, Subtasks, DevOps Tasks)
3. La Tarea Constructiva se crea como hija de la Epic (`parent.key`)
3. Las Subtareas se crean como hijas de la Tarea Constructiva (`parent.key`)
3. Los DevOps Task se crean sin parent (independientes) y se linkean con "Blocks" en direccion DevOps **blocks** TC (DevOps=outwardIssue, TC=inwardIssue). El DevOps es prerrequisito.
4. El DevOps de scripts existente se reutiliza (no se crea uno nuevo por constructiva)
5. El DevOps de repos: uno nuevo si se necesitan repos nuevos

### BAAS + Tabla unificados:

- El SQL en la subtarea L1 incluye: CREATE TABLE + ALTER TABLE PK + FK (auditoría + negocio) + INDEX
- Si hay múltiples tablas en el mismo servicio, van todas en la misma L1

### Validaciones de unicidad en las US:

- **SIEMPRE** revisar los Criterios de Aceptación de las US buscando validaciones de duplicidad/unicidad
- Si una US dice "no permitir duplicar X + Y" o "validar que la combinación no exista" → se traduce a un UNIQUE INDEX en el SQL/DER
- Ejemplo: "Si el usuario indica una combinación de Proveedor + SubCuenta que ya existe, impedir el alta" → `CREATE UNIQUE INDEX UX_tabla_col1_col2 ON tabla(col1, col2) WHERE (deleted_flag = 0)`

### Prototipos en subtareas de MFE:

- **SIEMPRE** revisar los adjuntos de las US (imágenes/prototipos)
- Si hay prototipos/imágenes adjuntas en las US, descargarlos de Jira y adjuntarlos a la subtarea de MFE (L4)
- Nombrar los archivos descargados con prefijo de la US: `DMSDELIVER-XXXX_nombre-original.png`
- Agregar sección "Prototipos de referencia:" en la description del MFE listando cada imagen con link clickeable a la US fuente
- Formato en description: `DMSDELIVER-XXXX (N img) - Descripcion breve (fuente: [link a US])`
- Si hay Figma en la description de la US, incluirlo también como link clickeable en "Nota a tener en cuenta"

### Mapeo de Repositorios (enriquecimiento de subtareas):

Cuando se mapean servicios existentes (por MCP Bitbucket, `bb_get /repositories/fordar/<repo>`), se enriquecen las subtareas con info concreta del código existente:

**Resolución cruzada (actualizar índice + nota en el análisis, NO tocar tickets):**
- Si al mapear/analizar se detecta que algo que un ANÁLISIS previo daba por pendiente/inexistente/bloqueado **ya fue resuelto en otro ticket o épica** (tabla/FK que no existía y ahora sí, dependencia externa creada, etc.):
  1. Actualizar los índices (`mapa-servicios.md` / `mapa-servicios-relaciones.md`).
  2. Dejar una **NOTA FECHADA en el ANÁLISIS afectado** indicando qué se resolvió y en qué ticket/épica (ej. "ACTUALIZACION 10/09: dms_work_orders ya existe - épica 1760; la FK diferida se activa desde su script").
  3. **NO** modificar las subtareas/TC ya creadas (son secuenciales del desarrollo). La nota vive solo a nivel análisis (memoria/trazabilidad).
  4. Si el hallazgo impacta algo aún no ejecutado y en to-do, evaluarlo aparte con el TL.

**Regla de ramas y actualización:**
- **SIEMPRE** antes de mapear un repo, hacer `git pull` para tener la última versión
- Verificar primero la rama `master`. Si no tiene estructura ADR (`src/Action/`, `src/Domain/`, `config/Routes.php`), cambiar a `stage`
- Si `stage` tampoco tiene la estructura, cambiar a `develop`
- Orden de prioridad: `master` > `stage` > `develop`
- Comando: `git checkout master && git pull` (o `stage`/`develop` según corresponda)

**Qué se mapea en cada repo:**
- `config/Routes.php` → endpoints expuestos
- `src/Domain/<Entity>/Repository/<Entity>Model.php` → campos de la tabla, FK, JOINs
- `src/Constant/CommandConstant.php` → permisos/comandos ya existentes
- `src/Action/` → Actions existentes (patrón ADR)
- `src/Domain/<Entity>/Service/BackendSecurityCommandService.php` → validaciones de permisos existentes
- `src/Domain/<Entity>/Data/<Entity>BusinessRulesValidator.php` → validaciones de negocio existentes
- `app-config.json` → configuración del servicio

**Qué se agrega a la subtarea L1 (BAAS):**
- Sección "Servicios involucrados (mapeo de repositorios):" con:
  - Nombre del BAAS principal a modificar
  - Paths exactos de archivos PHP a tocar (Model, CommandConstant, Service, Action)
  - Qué agregar en cada archivo (nuevas columnas en Model, nuevas constantes, nuevos métodos)
  - Otros servicios que solo reciben datos (INSERT/UPDATE) sin modificación de código
- Sección "Notas técnicas del mapeo:" con:
  - Comandos/permisos que ya existen vs los que hay que crear
  - Validaciones existentes que se pueden reutilizar
  - Si hay o no views que modificar (explicar por qué)
  - Diferencias entre campos generados localmente en MFE vs campos que vienen del BAAS

**Qué se agrega a la subtarea L4 (MFE):**
- Sección "Servicios involucrados (mapeo de repositorios):" con:
  - BAAS que ya consume el MFE (con nombre del Repository en el MFE)
  - Patrón de consumo existente que se puede reutilizar (ej: "PartnerFindAction ya filtra por nombre")
  - Constantes de seguridad existentes vs nuevas que hay que agregar
- Sección "Notas técnicas del mapeo:" con:
  - Paths de archivos del MFE relevantes (Actions, Repositories, Components, Templates)
  - Qué reutilizar y qué crear nuevo
  - Cómo impactan los cambios del BAAS en el MFE (nuevos campos que aparecen en el response)
- Sección "Nota sobre Nro./campos calculados:" (si aplica) con:
  - Diferencia entre campos que el MFE calcula localmente vs campos que vienen del BAAS
  - Cómo modificar Components/Tables para agregar nuevas columnas a la grilla

**Regla de Views:**
- Verificar si el BAAS consulta via view (buscar `_vw` en los Models)
- Si las tablas modificadas NO son las que la view consume → "No hay views que modificar"
- Si la tabla modificada ES la que la view consume → documentar qué view hay que actualizar
- Incluir la aclaración en la subtarea L1

**Patrón de consumo MFE -> BAAS:**
- El MFE consume BAAS via `MicroserviceClient` (componente FordAr)
- Cada Repository del MFE tiene `private const CONST_MS_NAME = 'nombre-baas'`
- Las llamadas son: `$this->microserviceClient()->get($uri)` o `->post/$put/$delete`
- Al agregar campos en el Model del BAAS, automáticamente aparecen en el response del find/read

### Rastreo de impacto en ADECUACIONES de front (quitar/agregar componentes) - VERIFICADO

Cuando una US pide **QUITAR o AGREGAR** un componente del front (switch, campo, columna, botón, acción), NO alcanza con el cambio visual: hay que rastrear la **cadena completa de código** que ese componente toca y validar que no quede lógica colgada ni se pisen datos.

**Procedimiento antes de escribir la subtarea:**
1. `grep` del campo/flag/columna en **TODOS los repos** (BAAS + MFE + otros que lo compartan, ej. commercial-catalog).
2. Revisar: (a) el **Model** (¿la columna existe? ¿la usan otros?), (b) el **Action de update/create del MFE** (cómo arma el payload / `loadFromState`), (c) el **ServiceBase/UpdateService del BAAS** (defaults y merge).

**Reglas derivadas:**
1. **No borrar del modelo/DB un campo que otros módulos usan.** Quitarlo solo de la UI. Ej. DMSDELIVER-1862: `stock_unit_ovalo_plan_available_flag` lo usa también commercial-catalog → el switch sale de la ficha pero el campo **QUEDA** en DB (sin ALTER).
2. **Evitar el pisado a default.** Si el front deja de enviar un campo en el payload de update y el Action lo lee con `->default(0)` + `'on'?1:0`, el update lo **PISA a 0** en cada edición (aunque otro módulo lo haya puesto en 1). Solución: quitar la key del payload de update y que el servicio **PRESERVE** el valor en DB.
3. **Eliminar columna de grilla = quitar `addColumn` del Component** (ej. `StockNewUnitTable`/`StockUsedUnitTable` + `StockUnitTableFactory`), NO `DROP COLUMN` (el dato sigue en DB). Ej. DMSDELIVER-1621.
4. **Lógica hardcodeada en renderers.** Si el badge/valor se calcula dentro del renderer del Component (ej. Estado + Disponibilidad juntos, con `if(with_problems_flag)`/`switch(status_code)`), separar/centralizar la derivación en el BE y que el FE consuma el valor derivado. Ej. DMSDELIVER-1844 (además la US puede **corregir** el comportamiento viejo → implementar según la US, no según el código).

**En la subtarea documentar SIEMPRE:** qué se saca de la UI, qué queda en DB, y qué Action/Service hay que ajustar para no pisar datos.

### Si el .png no existe:

- Se le pide al usuario que lo exporte desde ERD Editor antes de continuar

### Encoding / Acentos:

- **IMPORTANTE:** Los campos `_name` y `_description` en PostgreSQL NO deben llevar acentos ni caracteres especiales (tildes, ñ, etc.) porque quedan con símbolos ASCII inválidos.
- Usar siempre texto **sin acentos** en los valores que se insertan en la DB.
- Ejemplo: "Recepcion" en vez de "Recepción", "Vehiculo" en vez de "Vehículo", "Identificacion" en vez de "Identificación"
