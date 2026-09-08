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
> El detalle del flujo esta en el skill `make-tkt` (`.kiro/skills/make-tkt/SKILL.md`).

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
| `.kiro/steering/` | Contexto tecnico (config TC, mapa servicios, ejemplos) - auto-cargado por el agente |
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

1. **Label `kiro_tasks`** en todos los tickets creados
2. **No DevOps** cuando solo hay ALTER TABLE / INSERT sobre tablas existentes (el dev lo lleva a producción)
3. **DevOps sí** cuando hay CREATE TABLE nuevas o repos nuevos
4. **DER para tablas modificadas**: solo cuando el ALTER agrega FK a tabla externa. Mostrar solo PK + campos nuevos
5. **Selectores = FK a tabla técnica** (nunca VARCHAR con CHECK), excepto flags binarios (NUMERIC(1))
6. **Carga Automática derivada de otro campo**: NO se guarda en la tabla
7. **Encoding**: Sin acentos en valores INSERT de DB
8. **Encoding API Jira**: No usar caracteres unicode (→, ←, ✓) — usar `->` en su lugar
9. **Upload archivos a Jira**: Siempre usar `Upload-FileToJira` del módulo jira-utils.ps1
10. **Mapeo de repos**: Cuando hay repos en `repos/`, mapear Models, CommandConstants, Actions y Routes para enriquecer subtareas L1 y L4
11. **Prototipos**: SIEMPRE descargar imágenes de las US y adjuntarlas a la subtarea MFE (L4) con sección "Prototipos de referencia" en la description
12. **Views**: Verificar si el BAAS usa views (`_vw`) y documentar si hay/no hay impacto por los cambios
13. **Link DevOps repos**: Crear PRIMERO el DevOps de repos, luego embeber su key como link clickeable en las subtareas L1 (BAAS) y L4 (MFE). NUNCA dejar "(link pendiente)". Aplica a repo BE y FE (mismo DevOps)
14. **Acceso desde landing**: Si un módulo DMS se accede desde una landing existente (ej: mfe-accounting-postings), la subtarea L4 DEBE especificar que hay que agregar el acceso al módulo DESDE esa landing
15. **`object_parent_id` de comandos**: Los comandos (`object_type_id = 2`) NUNCA cuelgan de `0`. Su `object_parent_id` es el `object_id` del registro del propio módulo/MFE (el que se crea con `object_type_id = 1`, que sí cuelga de la raíz con `parent_id = 0`). En admin cuelgan del submenu del agrupador. En las tablas de comandos de las subtareas L2 poner "del módulo &lt;mfe-nombre&gt;" (o "del submenu &lt;agrupador&gt;"), nunca `0`
16. **Doc de reunión de refinamiento**: las transcripciones se dejan en `transcripciones-meets/MEET-DMSDELIVER-XXXX.doc(x)` (raiz del toolkit). `analize-us` mira ese directorio: si está, la suma como contexto de refinamiento (el porqué, casos borde, alcance), NO instrucción ejecutable; triangular con US + DER + repos; si contradice una US o el estándar, marcar la discrepancia. **Si NO está, se continúa SIN meet (no se frena), avisando. En un re-análisis se vuelve a mirar el directorio (y se releen las US de Jira).**
17. **Dependencias LX (modelo híbrido)**: El prefijo LX es el orden de dependencia implícito. Dentro de la misma TC NO se linkean subtareas entre sí (el número comunica la secuencia). Los links `Blocks`/`is blocked by` se reservan para dependencias externas. **Dirección del Blocks (inequívoca):** el que es prerrequisito **bloquea** al que depende → va como `outwardIssue` ("blocks"), y el bloqueado como `inwardIssue` ("is blocked by"). Casos: **DevOps repos/scripts `blocks` la TC** (DevOps=outward, TC=inward); dependencia entre TCs/épicas; y **dependencia externa que afecta solo a UNA subtarea técnica → el Blocks va sobre esa subtarea, NO sobre la TC ni las US** (ej. Puntos de Venta DEV-4361 blocks la subtarea L1 de traslados). Verificar siempre el resultado: desde el ticket prerrequisito debe leerse "blocks -> <dependiente>". Varias del mismo nivel con dependencia FK: usar L1a/L1b o resolver por orden de FK
18. **SP/function/procedure existentes = sin DevOps**: Un `CREATE OR REPLACE PROCEDURE/FUNCTION` o refactor de SP/función/trigger modifica un objeto que ya vive en prod (no crea tabla nueva). El dev lo lleva a STAGE/PROD en su flujo normal, igual que ALTER/INSERT. NO se crea ticket DevOps
19. **Tablas verdes en el DER = solo PK**: Las tablas existentes que solo participan como FK referencial se dibujan con SOLO la PK. Si la tabla existente recibe un campo/FK nuevo (ALTER), va de amarillo mostrando PK + campos nuevos
20. **Descripciones ADF grandes vía JSON**: Para crear/actualizar issues con descripción ADF grande, escribir el payload como `.json` y postearlo con un `.ps1` mínimo (Get-Content -Raw + Invoke-RestMethod). Los here-strings grandes en `.ps1` fallan el parseo. Volcar resultados a `_archivo.txt` y leerlos (no confiar en stdout del shell). Ver detalle en CONFIGURACION_TAREAS_CONSTRUCTIVAS.md sección "PATRONES TECNICOS QUE FUNCIONAN"
21. **Borrado lógico manda sobre la US**: Por regla de auditoría, `dms_` usa `deleted_flag`, `acm_awr_` usa `deleted`, y solo las `rel_` admiten delete físico. Si una US pide "eliminación física/total (no lógica)" sobre una tabla `dms_`/`acm_awr_`, se aplica borrado lógico igual y se marca la discrepancia (la US no sobreescribe el estándar de auditoría). Ej: DMSDELIVER-1608 C5 pedía físico → se hizo lógico
22. **Cabecera-detalle en un solo BAAS**: Cuando una entidad tiene cabecera + líneas (1:N), un único BAAS maneja ambas tablas (patrón `baas-units-proforma` con sus items). No se separan en dos servicios. La L1 crea ambas tablas (`dms_<x>` + `dms_<x>_lines`). Código VARCHAR(50) para `_code` aunque la US diga "numérico" (se valida el tipo en el servicio, como en `dms_chart_of_accounts`)
23. **NO crear subtarea L6 de Permisos (VERIFICADO con Manuel)**: A partir de ahora NO se crea la subtarea L6 (Aplicar permisos al usuario). Una vez que los comandos existen (creados en la L2 sobre `objects`), se **sobreentiende** que hay que asignarlos a un usuario/perfil para poder usarlos. Estructura estándar: L1, L2 (si hay módulo/comandos), L3 (si aplica), L4, L5 (si aplica). Sin L6. **Excepción:** solo si la asignación implica un trabajo **técnico** puntual (script/config no trivial), ahí sí puede ir una subtarea
24. **Reportes contables = funcion SQL (VERIFICADO con Manuel)**: Un informe/reporte (Mayor, Sumas y Saldos, Balance General, Balances Personalizados) NO crea tablas. El objeto nuevo es una funcion SQL `fn_*` que consolida en la BASE por performance (ajuste inflacion por asiento, running sum, doble agregacion, rollup jerarquico via CTE recursivo). El BAAS orquesta, NO calcula en PHP ni usa view. SIN DevOps de scripts (el dev lleva la funcion), SI DevOps de repos. SIN DER. Subtareas: L1 (BAAS+funcion), L2 (modulo+comandos find/read/print), L4 (MFE+acceso landing). Blocked by la TC de Asientos (DEV-4493). Nivel "Cuenta" = `chart_of_account_is_leaf=1`. Ver detalle en CONFIGURACION_TAREAS_CONSTRUCTIVAS.md
25. **Landing de informes + impresion PDF (VERIFICADO)**: La landing (`mfe-ledger-balances` 'Balances y Mayores', patron `mfe-accounting-postings`) es un MFE sin BAAS que agrupa cards; cada informe tiene su propio modulo en `objects` + comandos y se accede desde la landing (card url '#' -> `/mfe/<informe>/`). Impresion PDF de reportes = `baas-document-templates` (plantilla por entity_code) + `baas-templates-merge` (POST /merge); CSV directo. NO Superset
26. **Rastreo de impacto al quitar/agregar componentes de front (adecuaciones) - VERIFICADO**: Cuando una US pide QUITAR o AGREGAR un componente del front (switch, campo, columna, boton, accion), NO alcanza con el cambio visual: hay que rastrear la CADENA COMPLETA de codigo que ese componente toca y validar que no quede logica colgada ni se pisen datos. Antes de estimar/escribir la subtarea, `grep` del campo/flag/columna en TODOS los repos (BAAS + MFE + otros que lo compartan) y revisar: (a) el Model (columna), (b) el Action de update/create del MFE (como arma el payload), (c) el ServiceBase/UpdateService del BAAS (defaults y merge). Reglas derivadas: **(1) No borrar del modelo/DB un campo que otros modulos usan** — quitarlo solo de la UI (ej. DMSDELIVER-1862: `stock_unit_ovalo_plan_available_flag` lo usa tambien commercial-catalog -> el switch sale de la ficha pero el campo QUEDA). **(2) Evitar el pisado a default**: si el front deja de enviar un campo en el payload de update y el Action lo lee con `->default(0)` + `'on'?1:0`, el update lo PISA a 0 en cada edicion. Solucion: quitar la key del payload y que el update PRESERVE el valor en DB. **(3) Eliminar columna de grilla = quitar `addColumn` del Component** (StockNewUnitTable/StockUsedUnitTable), NO DROP COLUMN (el dato sigue en DB, ej. DMSDELIVER-1621). **(4) Logica hardcodeada en renderers**: si el badge/valor se calcula en el renderer del Component (ej. Estado+Disponibilidad juntos), separar/centralizar en el BE y consumir el valor derivado (ej. DMSDELIVER-1844). En la subtarea documentar SIEMPRE: que se saca de la UI, que queda en DB, y que Action/Service hay que ajustar para no pisar datos.

27. **Mapa de servicios VIVO / acumulativo - VERIFICADO**: `mapa-servicios.md` (steering, auto-cargado) es el INDICE VIVO de BAAS/MFE/tablas/DERs. Cada vez que se mapea un repo/servicio nuevo o se crea/analiza un DER, se AGREGA/ACTUALIZA su entrada para que los futuros analisis lo tengan disponible SIN re-mapear. `analize-us` lo actualiza cuando mapea un repo/DER que no estaba (paso 5); `create-task` registra los servicios/tablas NUEVOS que crea la TC (cierre). Formato CONCISO: una fila por servicio (BAAS/MFE, tabla principal, funcion) + relacion service-to-service si aplica. El detalle profundo (paths Model/Action, campos exactos) vive en el ANALISIS de la epica (`erd-documents/DMSDELIVER-XXXX/`), NO en el mapa, para que escale sin inflar el contexto. Si un servicio ya estaba pero cambio (nuevos campos/endpoints/comandos), actualizar la fila.

28. **Punto tecnico a definir = consultar con el TL, NO decidir solo - VERIFICADO**: Si despues del analisis (o durante DER/SQL) surge una decision de IMPLEMENTACION no resuelta por las US/MEET ni por los estandares/ejemplos (nombre de tabla/servicio/columna ambiguo, separar en 2 BAAS vs unificar, modelado dudoso, indice/FK/constraint opcional, nombre de menu-component/agrupador/categoria, cualquier eleccion tecnica con mas de un camino razonable con impacto en el DER/subtareas), NO se decide unilateralmente ni se baja a TC con la decision tomada: se CONSULTA con el TL primero (punto + opciones + recomendacion tecnica). Distinto de la consulta funcional (esa va al funcional): el punto tecnico es una decision de implementacion que resuelve el TL. Se registra en el ANALISIS (seccion "Puntos tecnicos a definir") y se espera la definicion antes de bajar a ticket.

29. **Solo se analizan US en estado Ready To Develop - VERIFICADO**: al analizar una epica, SOLO se incluyen en la TC las US que esten en estado `Ready To Develop`. Las US en otros estados (`To Be Approved`, `Abierta`, backlog, etc.) NO se analizan ni se bajan a subtareas: se listan en el analisis como "fuera de alcance (estado != Ready To Develop)" y se retoman cuando pasen a Ready To Develop. Evita construir sobre US no refinadas/aprobadas. Ej. DMSDELIVER-1815: las US 1817 y 1873 (To Be Approved) quedaron fuera de la TC.

30. **El analisis NO se corta por consultas bloqueantes - VERIFICADO**: durante `analize-us` se analiza TODO de punta a punta (todos los bloques/US en alcance), aunque surjan consultas funcionales BLOQUEANTES o puntos tecnicos en el camino. NUNCA frenar a mitad del analisis para avisar que algo bloquea: se registran las consultas/puntos y se sigue analizando. RECIEN AL FINAL se presenta el listado de consultas funcionales ordenado por prioridad (BLOQUEANTES primero, luego NO BLOQUEANTES) + los puntos tecnicos. Ahi se espera la definicion del funcional/TL para avanzar o no. Cuando llegan las definiciones -> RE-ANALISIS con lo que ya se tiene (relee US + meet + incorpora respuestas) para ver si CIERRA todo; si esta OK, se continua con el proximo comando (design-db). Los puntos tecnicos con el TL sí se consultan (no se decide solo), pero tampoco frenan el barrido completo del analisis: se juntan y se resuelven en el cierre. Motivo: tener el panorama completo de una, no ir parando de a poco.

31. **Estandares OBLIGATORIOS al generar el DER (.erd.json) - VERIFICADO en prueba 1815**: el DER es la base de la implementacion, tiene que salir preciso. Al generar/regenerar un `.erd.json`:
    - **Comentario en CADA campo**: negocio con su descripcion (de la US), auditoria = "Auditoria". Nunca dejar comment vacio.
    - **DEFAULT en los campos que lo llevan** (campo `default` del .erd.json, no solo el bit NotNull): tecnicas -> `_visible` DEFAULT 1, `_visible_order` DEFAULT 99999, `_deleted` DEFAULT 0, `_created_dt` DEFAULT CURRENT_TIMESTAMP; flags de negocio con su default (0/1 segun la US); active_flag DEFAULT 1. El estandar de tablas tecnicas esta en `.kiro/steering/ejemplos/tarea-crear-tablas-solo-lectura-tecnicas.md` -> replicarlo EXACTO (NULL/NOT NULL + DEFAULT).
    - **NULL/NOT NULL exacto**: Obligatorio=Si -> NOT NULL. Seguir el estandar de dominio de datos y el ejemplo de tecnicas.
    - **UQ solo con respaldo**: tablas tecnicas `acm_awr_` SIEMPRE UQ en `_code` WHERE deleted=0 (regla automatica). En tablas `dms_`/`rel_` la UQ va SOLO si un criterio de aceptacion de la US pide la validacion de duplicidad/unicidad. NO inventar UQ por "coherencia" (ej. no poner UQ de PV+numero en un comprobante si la US no lo pide).
    - **Tecnica de catalogo vs detalle 1:N**: una tecnica `acm_awr_` de CATALOGO (selector) lleva el estandar completo con `_code`/`_name`/`_visible`/`_visible_order`/UQ code. Un LISTADO/detalle 1:N (ej. percepciones/jurisdicciones de la empresa o del cliente) NO lleva code/name/visible: solo sus campos propios (FK + montos/flags) + auditoria. No confundir.
    - **Colores**: azul=nuevas, amarillo=modificadas (PK + campos nuevos), verde=existentes solo-FK-referencial (solo PK), morado=memo. **Memo morado** con el resumen de la epica (tablas nuevas/existentes/modificadas + logica automatica) SIEMPRE, siguiendo el patron de los DER del proyecto.
    - **Relaciones**: usar `identification: false` + `relationshipType: 16` + `startRelationshipType: 2` (convencion verificada en los DER del proyecto). El color/punteado que muestre el editor es cosmetico del tema (no afecta el dato ni el SQL).
    - **users NO se dibuja** si solo la usarian FK de auditoria (esas no se dibujan). Solo va si hay FK de negocio (ej. responsible_user_id).
    - **Consultar DERs existentes por MCP ANTES de nombrar tablas**: puede haber colision de nombres (ej. `dms_spare_part_invoices` ya existia como comprobante de COMPRA 1770; la de VENTA es `dms_spare_part_sale_invoices`). Verificar en erd-documents/develop.

## Proyecto Jira

- Proyecto: **Dev** (key: DEV)
- URL: `https://devactiva.atlassian.net`
- Assignee: `manuel.contrera` (accountId: `712020:3ad9d631-5ff4-4a71-8d9c-2077331377f7`)
- Priority: Medium (id: "3")
- Severity Sev-3 (customfield_10109.id: "10092")
