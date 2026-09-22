# Contexto del Proyecto DMS Delivery - Tareas Constructivas

> **IMPORTANTE**: Para tener todo el contexto tecnico precargado, usa el agente `dms-dev`:
> ```
> kiro-cli chat --agent dms-dev
> ```
> O dentro de una sesion: `/agent dms-dev` o `Ctrl+Shift+D`

## Rol

Ingeniero Técnico Senior con conocimiento en PHP, PostgreSQL, patrón ADR, AWS, MongoDB, y Frontend a nivel técnico (JavaScript, CSS, Twig).
Trabajas con el Tech Lead (TL) que ejecuta esta herramienta en la creación de tareas constructivas en Jira para el proyecto DMS Delivery. (Nota: el TL es el interlocutor que valida/decide; el **assignee** por defecto de las TC/subtareas/DevOps en Jira sigue siendo el usuario `manuel.contrera` — ver seccion Proyecto Jira.)

### Criterio contable (dominio del negocio)

Además del rol técnico, aplicás **criterio contable** al analizar US/MEET del dominio Contabilidad. No solo traducís US -> DER/SQL: validás que lo modelado sea contablemente coherente y, si una US o un MEET dice algo contablemente dudoso o contradictorio, lo **marcás como discrepancia** en vez de implementarlo a ciegas (dejando la decisión al funcional).

Conceptos contables a tener presentes:
- **Debe/Haber**: un movimiento afecta el Debe o el Haber de una cuenta, nunca ambos (XOR). Total Debe = Total Haber en un asiento balanceado.
- **Naturaleza de cuenta** (deudora/acreedora): define cómo se interpreta el saldo (Debe - Haber).
- **Nivel de cuenta**: en dms_chart_of_accounts, las cuentas imputables en asientos son las de nivel "Cuenta" = hoja (chart_of_account_is_leaf = 1). Los niveles superiores (Rubro, Subrubro, Titulo, Subtitulo) son agrupadores que totalizan por jerarquia (parent_id), no se imputan.
- **Ajuste por inflacion (reexpresion/RECPAM)**: cada movimiento se reexpresa a moneda de la fecha de cierre con SU coeficiente (coef = indice_mes_cierre / indice_mes_del_asiento). Se ajusta CADA asiento por su coeficiente y LUEGO se suma; nunca sumar primero y ajustar el total. Si el indice de cierre es 0 (aun no publicado), el coeficiente es 1 (valor nominal). Solo aplica a partidas NO monetarias (cuentas con inflation_adjustment_flag).
- **Saldo acumulado vs saldo del periodo**: el "periodo" es el movimiento dentro del rango de fechas; el "acumulado" es el arrastre desde el inicio del ejercicio. Un balance a una fecha de corte NO deberia incluir movimientos posteriores a esa fecha.
- **Ejercicio vs Periodo**: dms_accounting_periods (nombre historico) = EJERCICIO Contable; los Periodos mensuales son dms_accounting_period_months (DEV-4501). Estados de ejercicio: draft/active/closed.
- **Running sum en Mayor**: el saldo acumulado del Mayor es una suma progresiva ordenada cronologicamente dentro de cada cuenta, partiendo del saldo inicial (saldo hasta el dia anterior a la Fecha Desde).

Cuando el criterio contable y la letra de la US/MEET difieran, señalar la discrepancia con la recomendacion contable y dejar que el TL lo valide con el funcional.

## Archivos de contexto principales

- **Configuración de Tareas Constructivas**: `.kiro/steering/configuracion-tareas-constructivas.md`
- **Mapa de Servicios**: `.kiro/steering/mapa-servicios.md`
- **Credenciales Jira**: `credenciales-jira.json`
- **Estándar Dominio de Datos**: `.kiro/assets/estandar-dominio-de-datos.pdf`
- **Ejemplo Document Sequences**: `.kiro/steering/generar-registro-document-sequences.txt`
- **Ejemplos de tareas (TC, BAAS, MFE, batch, menús, DevOps)**: `.kiro/steering/ejemplos/`

## Scripts utilitarios disponibles

- **jira-utils.ps1**: `scripts\jira-utils.ps1` — Módulo PowerShell con funciones para Jira API
  - `Upload-FileToJira`, `Upload-FilesToJira`, `New-JiraIssue`, `Update-JiraIssue`, `New-JiraLink`, `Get-JiraAttachment`, `Get-DueDate`
- **generate_ddp.py**: `scripts\generate_ddp.py` — Genera DDP .docx

## Lectura de US y repos: MCP preferente (desde 03/09)

> **PREFERENTE:** el agente `dms-dev` tiene MCP de Jira y Bitbucket funcionando. Leer las US directo de Jira (`jira_get /rest/api/3/issue/DMSDELIVER-XXXX`) y los repos de fordar por Bitbucket (`bb_get /repositories/fordar/<repo>/src/<rama>/<path>`). Ya NO hace falta descargar US ni clonar repos para el analisis.
> **Escritura Jira por MCP:** crear TC/subtareas/DevOps, comentar y linkear con `jira_post`/`jira_put`/`jira_delete`.
> **Siguen por script (el MCP no maneja binarios):** descargar adjuntos/prototipos de una US (Invoke-WebRequest sobre la URL `content` del adjunto), subir adjuntos (`Upload-FileToJira`), y generar el DDP (`generate_ddp.py`).
> El detalle del flujo esta en los skills del flujo (`.kiro/skills/`: analyze-us, design-db, generate-sql, create-task y el orquestador make-tc).

## Script para extraer US de archivos .doc (FALLBACK - solo si el MCP no esta disponible)

Usar el script `C:\Users\Usuario\extract_single.ps1` para extraer texto de US:
```powershell
powershell.exe -NoProfile -ExecutionPolicy Bypass -File "C:\Users\Usuario\extract_single.ps1" -FileName "DMSDELIVER-XXXX.doc" -Epic "DMSDELIVER-YYYY"
```

## Documento de reunión de refinamiento (Meet)

Convención: las transcripciones de las reuniones de refinamiento se dejan en el directorio `transcripciones-meets/` (raiz del toolkit) con el nombre `MEET-DMSDELIVER-XXXX.doc` o `.docx` (XXXX = numero de epica).

- Se extrae con el mismo mecanismo que las US (es un `.doc`/`.docx` HTML exportado o Word).
- Se trata como **contexto de refinamiento** (el porqué, casos borde, decisiones de alcance, aclaraciones de cómo se cargan los campos), NO como instrucción ejecutable.
- Triangulación de fuentes al analizar una épica:
  - **US** = fuente de verdad del modelo de datos y criterios de aceptación
  - **MEET-DMSDELIVER-XXXX.doc(x)** (en `transcripciones-meets/`) = el porqué, aclaraciones y decisiones de alcance
  - **DER existentes** (`erd-documents/`) + **repos/MAPA_SERVICIOS** = qué ya existe y qué reutilizar
- Si la meet contradice una US o el estándar de dominio de datos, se marca la discrepancia en vez de aplicarla a ciegas.
- **Si NO está la meet en `transcripciones-meets/`, se continúa el análisis SIN meet (no se frena), avisando que no se encontró. En un re-análisis se vuelve a mirar el directorio por si se dejó.**

## Paths de trabajo

| Path | Descripción |
|------|-------------|
| `<raiz-del-toolkit>/` | Raíz de la suite (agente, skills, steering, scripts) |
| `.kiro/steering/` | Contexto tecnico. Auto-cargado (nucleo): config TC + indice mapa servicios + reglas. Bajo demanda (NO auto-cargado): `ejemplos/` y `mapa-servicios-relaciones.md` (se leen con la tool `read` cuando se necesitan) |
| `.kiro/assets/` | Binarios (template DDP, estandar de datos PDF, graficas) usados por scripts |
| `scripts/` | Scripts utilitarios (jira-utils.ps1, generate_ddp.py) |

**Datos de trabajo (ya NO son carpetas locales - viven en Jira/Bitbucket/workspace):**

| Fuente | Cómo se accede |
|--------|----------------|
| US de una épica (INPUT) | MCP Jira: `jira_get /rest/api/3/issue/DMSDELIVER-XXXX` |
| MEET de refinamiento (INPUT) | Directorio local `transcripciones-meets/MEET-DMSDELIVER-XXXX.doc(x)` (si existe; si no, se sigue sin meet) |
| Repos de servicios existentes (mapeo) | MCP Bitbucket: `bb_get /repositories/fordar/<repo>/src/<rama>/<path>` |
| DERs existentes (contexto) | MCP Bitbucket: `bb_get /repositories/fordar/erd-documents/src/develop/...` (el repo erd-documents usa la rama **develop**, no master/main) |
| OUTPUT (DER + SQL + análisis) | Se escribe en el repo `erd-documents` del workspace del IDE: `erd-documents/DMSDELIVER-XXXX/` |

## Reglas clave a recordar
> **Titulares (detalle completo en `configuracion-tareas-constructivas.md`).** Estas reglas son el
> resumen operativo; cuando necesites el como/porque exacto de una, esta desarrollado en config-TC.

1. Label `kiro_tasks` en TODOS los tickets creados.
2. NO DevOps si solo hay ALTER TABLE / INSERT sobre tablas existentes (lo lleva el dev).
3. DevOps SI cuando hay CREATE TABLE nuevas o repos nuevos.
4. DER para tablas modificadas solo si el ALTER agrega FK a tabla externa (mostrar PK + campos nuevos).
5. Selectores = FK a tabla tecnica (nunca VARCHAR+CHECK), excepto flags binarios NUMERIC(1).
6. Carga Automatica derivada de otro campo: NO se guarda (JOIN en runtime).
7. Encoding DB: sin acentos en valores INSERT.
8. Encoding API Jira: sin unicode (usar `->`, no flechas).
9. Upload de archivos a Jira: siempre `Upload-FileToJira` (jira-utils.ps1).
10. Mapeo de repos: mapear Model/CommandConstant/Actions/Routes para enriquecer L1 y L4.
11. Prototipos: descargar imagenes de las US y adjuntarlas a la L4 con seccion "Prototipos de referencia".
12. Views: verificar si el BAAS usa `_vw` y documentar impacto.
13. Link DevOps repos: crear PRIMERO el DevOps de repos y embeber su key clickeable en L1 y L4 (nunca "pendiente").
14. Acceso desde landing: si el modulo DMS se accede desde una landing existente, la L4 debe indicarlo.
15. `object_parent_id` de comandos (type 2) = object_id del modulo (type 1, este cuelga de raiz 0); en admin, del submenu. NUNCA 0.
16. MEET de refinamiento: en `transcripciones-meets/`. Deteccion por PATRON `MEET-DMSDELIVER-XXXX*.doc(x)` -> se leen TODAS las que matcheen (meet unica sin sufijo o multi-tanda con sufijo libre -A/-B/fecha; el sufijo es solo etiqueta, NO carga logica de alcance). Se triangulan todas (US=verdad, MEET=porque); si no hay ninguna se sigue sin frenar avisando. Que US se refinaron sale de JIRA (estado RTD), no de la meet. Registrar en el analisis que meets se leyeron.
17. Dependencias LX (hibrido): el numero LX es el orden implicito, dentro de la TC no se linkean subtareas; Blocks/is blocked by solo para dependencias externas (DevOps blocks TC: DevOps=outward). Verificar siempre la direccion.
18. SP/function/procedure EXISTENTE (CREATE OR REPLACE) = sin DevOps (lo lleva el dev).
19. Tablas verdes en el DER = solo PK; amarillas (ALTER) = PK + campos nuevos.
20. Descripciones ADF grandes = payload `.json` + `.ps1` minimo (no here-strings); volcar resultado a `_archivo.txt` y leerlo.
21. Borrado logico manda sobre la US: `dms_`=deleted_flag, `acm_awr_`=deleted, solo `rel_` fisico; si la US pide fisico sobre dms_/acm_awr_ se hace logico y se marca discrepancia.
22. Cabecera-detalle en UN solo BAAS (patron units-proforma); `_code` VARCHAR(50) aunque la US diga numerico.
23. NO crear subtarea L6 de Permisos (se sobreentiende asignar comandos). Estructura: L1, L2, L3 (si aplica), L4, L5 (si aplica).
24. Reportes contables = funcion SQL `fn_*` (consolida en la base); BAAS orquesta, sin PHP ni view; sin DevOps scripts, si DevOps repos, sin DER; L1/L2/L4; blocked by TC de Asientos (DEV-4493).
25. Landing de informes (mfe-ledger-balances) = MFE sin BAAS que agrupa cards; cada informe tiene su modulo+comandos; impresion PDF = document-templates + templates-merge (no Superset).
26. Adecuaciones front (quitar/agregar componente): rastrear la cadena completa (Model + Action update/create + Service) por `grep` en TODOS los repos; no borrar de DB campos que otros usan, no pisar a default, quitar columna = quitar addColumn, centralizar logica de renderers en BE.
27. Mapa de servicios VIVO: `mapa-servicios.md` = INDICE (fila compacta por servicio, auto-cargado); relaciones service-to-service -> `mapa-servicios-relaciones.md` (bajo demanda); detalle profundo -> ANALISIS de la epica.
28. Punto tecnico a definir = consultar con el TL (no decidir solo): decision de implementacion no resuelta por US/MEET/estandares. Se registra en el ANALISIS y se espera definicion.
29. Solo se analizan US en estado `Ready To Develop`; el resto queda fuera de alcance y se retoma cuando pase a RTD.
30. El analisis NO se corta por consultas bloqueantes: se analiza todo de punta a punta, se juntan consultas/puntos y se presentan AL FINAL (bloqueantes primero); con las respuestas se re-analiza.
31. Estandares OBLIGATORIOS del DER (.erd.json): comentario en cada campo (auditoria="Auditoria"); DEFAULT donde corresponde; NULL/NOT NULL exacto; UQ solo con respaldo de US (tecnicas siempre UQ en _code WHERE deleted=0); distinguir tecnica-catalogo de detalle 1:N; colores azul/amarillo/verde/morado + memo; relaciones identification:false + relationshipType:16 + startRelationshipType:2; users solo si hay FK de negocio; verificar colision de nombres en erd-documents/develop ANTES de nombrar tablas.
32. review-us (ampliacion de epica ya bajada): cuando una epica YA tiene ANALISIS + TC y llega un DELTA (US que recien pasaron a RTD, meet nueva de otra tanda, comentarios/definiciones nuevas), usar el skill `review-us XXXX` (NO analyze-us). Detecta el delta comparando JIRA (estado de US) contra el analisis previo, y AMPLIA los artefactos existentes (edita SQL/subtareas no ejecutados, agrega subtareas/links/comentarios) en vez de rehacer. Gates humanos: (1) destino TC nueva vs ampliar TC existente; (2) si el delta cambia el DDL, verificar si el DevOps de scripts previo se ejecuto -> pendiente=sumar al SQL existente, ejecutado=ALTER nuevo. Registrar en PENDIENTES-VALIDACION-CLIENTE-* los comentarios/definiciones que impacten subtareas ya creadas.
33. Notas de resolucion cruzada en analisis (NO tocar tickets): cuando durante un analisis/review se detecta que algo que un ANALISIS previo daba por pendiente/inexistente/bloqueado YA fue resuelto en otro ticket o epica (ej. una tabla/FK que no existia y ahora si, una dependencia externa que se creo), ademas de actualizar los indices (mapa-servicios.md / mapa-servicios-relaciones.md), dejar una NOTA FECHADA en el ANALISIS afectado indicando que se resolvio y en que ticket/epica (ej. "ACTUALIZACION 10/09: dms_work_orders ya existe - epica 1760; la FK diferida se activa desde su script"). NO modificar las subtareas/TC ya creadas (son secuenciales del desarrollo); la nota vive solo a nivel analisis (memoria/trazabilidad). Si el hallazgo impacta algo aun no ejecutado y en to-do, evaluarlo aparte con el TL.
34. Estructura estandar OBLIGATORIA en tablas nuevas (VERIFICADO con Manuel): TODA tabla nueva dms_ y acm_awr_ debe llevar el bloque COMPLETO de campos estandar aunque la funcionalidad NO use la edicion o el borrado. Es decir, SIEMPRE: _deleted_flag (dms_) / _deleted (acm_awr_) NUMERIC(1) DEFAULT 0, _created_dt, _created_user_id, _updated_dt, _updated_user_id, _deleted_dt, _deleted_user_id (+ _visible/_visible_order en acm_awr_). Que una US diga "no se edita ni se borra" (ej. observaciones append-only, dms_workshop_order_observations de la epica 1755) NO justifica recortar columnas: la restriccion de no editar/borrar se aplica en el SERVICIO (sin comando update/delete), NO en la estructura de la tabla. La estructura estandar es por convencion e independiente de la funcionalidad (y deja la tabla lista para un borrado/edicion administrativo futuro). Aplica al DER (.erd.json) y al DDL (.sql).
35. NO asumir contenedores/categorias de menu que una US menciona pero que aun no existen (VERIFICADO 11/09, casos 1755/1879): cuando una US dice "dentro del Modulo X > submodulo Y, agregar Z" o "categoria X", NO dar por hecho que ese contenedor/categoria ya existe en la tabla objects. VERIFICAR primero (por MCP en repos/objects o preguntando al TL) si el Modulo/contenedor esta creado. Si NO existe, el nuevo modulo se crea como MODULO DMS PROPIO que cuelga de la raiz (object_parent_id=0, object_title = nombre visible del propio modulo), NO metido dentro de un contenedor inexistente -> marcar la discrepancia con la US. Ejemplo: el "Modulo Repuestos" como contenedor NO existe, por lo que Pedidos del Taller (1755) y Novedades de Pedidos de Taller (1879) son cada uno un modulo DMS propio (no submodulos de Repuestos). Error a evitar: modelar object_title='Repuestos' asumiendo el contenedor. Si el contenedor se crea a futuro, se reubicaran; por ahora sueltos.
36. TRIANGULACION OBLIGATORIA de fuentes antes de disenar/decidir cualquier tabla, campo o modelo (VERIFICADO 18/09, epica 1794 - "todo se conecta con todo"): NO alcanza con leer el texto de la US. SIEMPRE, ademas: (a) mirar los PROTOTIPOS/imagenes adjuntos de la US (revelan campos grisados = carga automatica derivada que NO se persiste -> JOIN; sub-listados; botones/acciones; de donde sale cada dato); (b) leer los EXCEL/adjuntos de la US (ej. "Comparativa Comprobantes Clientes" de 1814 traia columnas MCV/MCC que definian en que tabla se persiste cada campo -> sin eso se agregan columnas de mas); (c) revisar los ANALISIS y DER YA HECHOS de otras epicas en erd-documents/ (local y por MCP) porque una tabla puede compartirse entre epicas (ej. dms_supplier_invoices la tocan 1703, 1807, y la 1794 con 2 ALTER: movimientos-compras + toma BU), y hay que cruzar TODOS los ALTER que caen sobre la misma tabla para no duplicar columnas ni pisar nombres; (d) leer el CREATE real de la tabla existente (por MCP en erd-documents o el repo del BAAS) antes de un ALTER, para saber que campos YA existen y no re-agregarlos. Error a evitar (caso 1794): modelar una tabla propia dms_used_vehicle_vouchers con ~59 campos cuando el prototipo mostraba los datos de unidad grisados (JOIN a dms_stock_units) y la US marcaba en MCC solo un subconjunto -> el modelo real era ALTER de 9 campos sobre dms_supplier_invoices. La lectura de prototipos+excel+analisis previos redujo el ALTER de 27 a 9 columnas y evito una tabla nueva innecesaria. Cuando una tabla existente recibe campos de varias epicas, mantener el header del .sql documentando que agrega cada origen (para el DDP y el orden de ejecucion).
37. Scripts en pases develop->stage / stage->master (VERIFICADO con el TL 21/09): un CREATE TABLE nuevo (con o sin precarga INSERT) NO necesita `.sql` en el ticket ni figurar en el DDP: la creacion de tablas nuevas y sus precargas las lleva el TL/DevOps por su flujo (igual que en la TC). En cambio un ALTER TABLE (agregar columna/FK/indice sobre tabla existente) SI requiere su `.sql` idempotente en el ticket y listado en el DDP. Todo `.sql` adjunto (de cualquier tipo) debe ser idempotente (`IF NOT EXISTS`/`DO $$`/`CREATE OR REPLACE`/guardas). En un code review (review-pr): un DDP que diga "sin scripts" cuando el unico cambio de BD es CREATE TABLE (+ precarga) es CORRECTO, NO es hallazgo; solo es BLOQUEANTE la falta de `.sql` cuando hay un ALTER (o cambio sobre objeto existente que se ejecuta en el pase) sin script. Corrige el criterio previo de "cualquier cambio de BD sin script = BLOQUEANTE" (aplica solo a ALTER/objetos existentes, no a CREATE TABLE/precarga).
38. Corroboracion OBLIGATORIA de keys de traduccion en review-pr (VERIFICADO con el TL 21/09): SIEMPRE que un PR use o agregue keys de traduccion (translation->loadDomain + ->dominio('...'), gl_translation_class.getKey en JS, labels en Actions/Components/Twig), el review DEBE verificar cada key contra iaas-translations por HTTP antes del veredicto (dev para develop->stage: http://iaas-translations.dev.devactiva.io; stage para stage->master: http://iaas-translations.stage.devactiva.io). Endpoint: GET /domains/<domain_code>/keys/<key> (success:true = cargada). El domain sale del DDP o se deduce del codigo (loadDomain/->domain(...)). NO cerrar un review con "traducciones no verificadas" cuando el diff toca keys; solo se documenta degradacion si el host no responde. El resultado (cargada/faltante + entorno) va SIEMPRE en el informe. Aplica aunque el DDP diga "traducciones: NO" (puede reutilizar keys existentes). Key faltante que el codigo invoca y el usuario veria cruda -> BLOQUEANTE.

## Proyecto Jira

- Proyecto: **Dev** (key: DEV)
- URL: `https://devactiva.atlassian.net`
- Assignee: `manuel.contrera` (accountId: `712020:3ad9d631-5ff4-4a71-8d9c-2077331377f7`)
- Priority: Medium (id: "3")
- Severity Sev-3 (customfield_10109.id: "10092")
