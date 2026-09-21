# ================================================================
# >>> REVIEW-PR: REGLAS NUEVAS CALIBRADAS EN SESION (17/09) <<<
# ================================================================

## Que se hizo (17/09) - calibracion del skill review-pr con casos reales
Se corrieron varios `review-pr` sobre tickets DEV reales y de ahi salieron reglas que se documentaron en
`.kiro/steering/checklist-code-review.md` + `.kiro/skills/review-pr/SKILL.md` (ambos NO auto-cargados; el skill
los lee al iniciar cada review). El steering NUCLEO (proyecto-dms) NO se toco: esas reglas son del flujo
constructivo, las de review viven en su checklist/skill.

### Reglas agregadas (todas VERIFICADO 17/09)
1. **Casuisticas de cierre sin PR reviewable** (SKILL): (a) PR ya MERGEADO sin scripts -> comentario en Jira listando SOLO los PR a stage y master (los de develop no suman) + "sin scripts para ejecutar" (NO mencionar DDP); (b) bug sin PR + dev confirma que funciona -> comentario pidiendo al informador validar en el ambiente del bug, cc informador + dev, DOBLE transicion CODE REVIEW -> RTD QA (id 13) -> IN QA (id 3), y reasignar al INFORMADOR como ULTIMO paso (la transicion "Ready to QA" pisa el assignee). Casos: DEV-4210, DEV-4622.
2. **Validacion de traducciones contra iaas-translations** (checklist + SKILL paso 6b): el `.json` del repo es solo SEED; la fuente real es iaas-translations. Endpoint `GET http://iaas-translations.<env>.devactiva.io/domains/<code>/keys/<key>`. El `<code>` sale de la seccion "Tiene traducciones?" del DDP. ENTORNO por destino del pase: develop->stage/DDP_STAGE -> `.dev.`; stage->master/DDP_PROD|MASTER -> `.stage.`. Marcar "faltan traducciones" mirando solo el json es FALSO POSITIVO (caso DEV-4569).
3. **Dependencia entre tickets declarada en el DDP** (checklist + SKILL paso 6c): seguir la cadena de "¿Depende de otros Tickets?" del DDP; estados de menos a mas avanzado CODE REVIEW -> RTD QA -> IN QA -> PRE-RTD. Prerrequisito igual o mas avanzado -> continuar CR; bloqueante y menos avanzado -> NO hacer CR, dejar comentario de coordinacion en Jira. Caso DEV-4554 (depende de DEV-4553; cadena termina en PRE-RTD -> se continuo).
4. **Criterios de aceptacion en la SUBTASK tecnica** (SKILL paso 7): las subtasks DEV-XXXX traen sus propios criterios de aceptacion + notas tecnicas de riesgo en la `description` -> validar el diff contra ESOS, no solo la US linkeada. Caso DEV-4554 (US-1774/1862/1622 + nota "no pisar ovalo_plan_available_flag").
5. **Comentarios en el PR** (checklist + SKILL GATE): comentar SOLO cuando el PR NO esta para aprobar (CAMBIOS REQUERIDOS). APROBAR / APROBAR CON SUGERENCIAS -> no se comenta el PR (detalle en el informe del chat). Cuando NO se aprueba: DOS comentarios (POSITIVO lo que cumple + NEGATIVO/BLOQUEANTE). Cada comentario PR <= 500 chars; comentario Jira <= 300 chars. Al evaluar un bloqueante, verificar impacto CROSS-SERVICE (que no rompa un consumidor).
6. **Cache-busting `hash_version`** (checklist seccion D MFE): el `hash_version` de `settings.default.php`/`SettingsDefault.php` es el cache-busting de los assets estaticos (`public/static/`), se regenera al tocarlos (githook + `bin/update-hash-version.php`); migracion CDN -> repo. Cambio solo del hash = RUIDO ESPERADO. Tocar `public/static/` sin actualizar el hash = SUGERENCIA. Caso DEV-4670.

### Reviews corridos (17/09)
- DEV-4210 (cerrado, PRs mergeados), DEV-4622 (sin PR, a IN QA + reasignado informador), DEV-4569 (APROBAR C/SUG, traducciones OK), DEV-4670 mfe-cost-centers (APROBAR C/SUG, `|| true` de Sonar intencional), DEV-4554 L7 stock-units (APROBAR C/SUG), DEV-4666 (APROBAR), DEV-4665 (APROBAR).
- Comentarios publicados en PRs de DEV-4569, DEV-4670, DEV-4554 (fueron antes de fijar la regla de "solo comentar si no se aprueba"; se dejan, la regla aplica de aca en adelante).

### Archivos tocados (17/09)
- EDITADOS: .kiro/steering/checklist-code-review.md, .kiro/skills/review-pr/SKILL.md, .kiro/ESTADO-SESION-SUITE.md
- Commit: pendiente (lo maneja el TL, git manual).

# ================================================================


# ================================================================
# >>> OPTIMIZACION DE TOKENS + PROMPT DEL AGENTE (08/09) <<<
# ================================================================

## Que se hizo esta sesion (08/09) - refactor de contexto auto-cargado + reversion del prompt
Objetivo: bajar tokens del contexto auto-cargado SIN perder detalle ni romper el flujo. Todo verificado.

### Fase 1 - Split de plantillas de config-TC (bajo demanda)
- NUEVO `.kiro/steering/configuracion-tareas-constructivas-plantillas.md` (inclusion: manual = bajo demanda) con las PLANTILLAS LITERALES de subtareas (L2 Admin, L2 DMS, L1 BAAS, L4 MFE, L5 Batch) y DevOps (scripts, repos).
- En `configuracion-tareas-constructivas.md` esos bloques de plantilla se reemplazaron por PUNTEROS ("Plantilla literal en ...-plantillas.md, la lee create-task"). TODAS las REGLAS quedaron (object_title, object_parent_id nunca 0, links clickeables, Figma, servicios involucrados, DDP, Linkeo, REGLA OBLIGATORIA, patrones tecnicos, estandar de datos). config-TC: 52.7 -> 49.9 KB.
- `create-task/SKILL.md`: la seccion "Ejemplos de subtareas (MOLDE)" ahora indica leer el nuevo archivo de plantillas con la tool read.
- `.example` (_comment_resources) y README (estructura + tabla componentes + blockquote modelo de carga) actualizados. El archivo nuevo NO va en resources (es bajo demanda).

### Fase 2 - Mover relaciones service-to-service duplicadas del mapa
- Los 6 bloques `**Relaciones service-to-service (XXXX):**` (1671, 1679, 1683, 1687, 1807, 1815) se MOVIERON de `mapa-servicios.md` (auto-cargado) a `mapa-servicios-relaciones.md` (bajo demanda), en la seccion "Relaciones por epica (informes y facturacion)". En el mapa quedo un puntero de una linea por cada uno.
- Verificado: los 6 quedaron INTEGROS en el archivo de relaciones ANTES de sacarlos del mapa (regla: primero agregar en destino, verificar, recien borrar del origen). mapa-servicios.md: 74.5 -> 71.8 KB. relaciones (bajo demanda): 12.2 KB.
- NO se hizo la "opcion 2" (densificar notas): DESCARTADA por bajo beneficio (~3-5 KB) y ALTO riesgo silencioso (perder un dato al reescribir, sin verificacion posible). El grueso del mapa es INDICE acumulado (conocimiento que solo vive ahi, NO se versiona el analisis) -> no se comprime. Si el mapa crece, la mejor via futura es ARCHIVAR epicas cerradas a un mapa-servicios-historico.md (bajo demanda), no reescribir.

### Reversion del PROMPT del agente
- Reescrito el `"prompt"` en `.kiro/agents/dms-dev.json.example` (JSON validado OK, promptLen=2990): identidad anclada a los PATRONES REALES verificados (BAAS Slim4/PHP8.2 ADR con src/Action + src/Domain/<Entity>/{Model,Service,Data/BusinessRulesValidator} + CommandConstant + Routes; MFE ADR via MicroserviceClient/CONST_MS_NAME + Actions loadFromState + Twig; AWS S3/SQS/lambda/playbooks; MongoDB) + criterio de modelado y CONTABLE + triangulacion US/MEET/codigo + no inventar alcance + marcar discrepancias + consultar puntos tecnicos con el TL + flujo 4 pasos con 2 gates + herramientas MCP/scripts.
- CLAVE de performance: el prompt NO duplica reglas del steering ("las reglas viven en el steering, seguilas de ahi, no las memorices"); corrige la contradiccion vieja del "no leas archivos" (ahora dice leer bajo demanda con read). Sin bloque de patrones-reglas para no duplicar.
- **PENDIENTE LADO USUARIO:** el prompt ACTIVO esta en `~/.kiro/agents/dms-dev.json` (global, con tokens) - NO se pudo tocar (credenciales). El TL debe copiar el prompt nuevo del .example al global y reiniciar la sesion para que lo tome.

### Archivos tocados (08/09)
- NUEVO: .kiro/steering/configuracion-tareas-constructivas-plantillas.md
- EDITADOS: .kiro/steering/configuracion-tareas-constructivas.md, .kiro/steering/mapa-servicios.md, .kiro/steering/mapa-servicios-relaciones.md, .kiro/skills/create-task/SKILL.md, .kiro/agents/dms-dev.json.example, README.md
- Commit: pendiente (lo maneja el TL). Sin cambios en Jira ni en el flujo funcional.

# ================================================================


# ================================================================
# >>> DMSDELIVER-1815 - FINALIZADA (TC + subtareas + DevOps creados en Jira) <<<
# ================================================================

## Estado: CERRADA
Flujo completo corrido de punta a punta para **DMSDELIVER-1815** (Repuestos: Emision de Facturas):
analyze-us OK + design-db OK (2 DERs) + generate-sql OK (validado en Docker) + create-task OK.
**TC creada DEV-4597** (bajo Epic DEV-4587 "FACTURA COMPRA"). Subtareas: L1a=DEV-4598, L1b=DEV-4599,
L1c=DEV-4600, L1d=DEV-4601, L2=DEV-4602, L4=DEV-4603. DevOps: DEV-4595 (repos), DEV-4596 (scripts).
Registrada en mapa-servicios.md (entrada "TC CREADA"). Nada pendiente de esta epica.

Pendiente MENOR (no bloqueante, comunicacion funcional): avisar al funcional que el TEXTO de C4/C5 de
US-1843 quedo "(100/Alicuota)" y no coincide con su Excel de totales -> se implemento segun el Excel.

## Contexto de la epica 1815 (referencia historica, ya bajada a Jira)
- **Tipo:** mixto (tablas nuevas + ALTER + logica de calculo). Primera funcionalidad de FACTURACION de venta.
- **14 US en alcance** (Ready To Develop). 1817 (desde OV) y 1873 (Contado) FUERA (To Be Approved). NC/ND = otra epica.
- **Tabla nucleo:** `dms_spare_part_sale_invoices` (VENTA) - NO confundir con `dms_spare_part_invoices` (COMPRA/ingreso, epica 1770, ya existe en erd-documents/COMPRAS/COMPROBANTE-REPUESTOS/). Repos NUEVOS: `baas-spare-part-sale-invoices` + `mfe-spare-part-sale-invoices`.
- **3 consultas funcionales: TODAS RESUELTAS** (ver CONSULTAS-FUNCIONALES-DMSDELIVER-1815.md):
  - C1 (bloqueante): tabla de comprobantes = DOS TABLAS DISTINTAS (venta separada de compra). RESUELTA -> dms_spare_part_sale_invoices.
  - C2: formulas de totales -> Clara corrigio la US-1843 + adjunto Excel (Ejemplo-totales-Factura-emitida.xlsx en la carpeta). Formula: Monto IVA = Base*Alicuota/100; Subtotal c/desc = Subtotal*(100-desc)/100; Total = Subtotal c/desc + Perc IVA + Perc IIBB (sin re-sumar IVA). Pendiente menor: avisar a Clara que el TEXTO de C4/C5 quedo "(100/Alicuota)" que no coincide con su Excel -> implementar segun Excel.
  - C3: Forma de Ingreso = TABLA TECNICA `acm_awr_spare_part_sale_invoice_entry_types` (puede extenderse, NO flag). RESUELTA.

## OUTPUT generado en erd-documents/DMSDELIVER-1815/
- `ANALISIS-DMSDELIVER-1815.md` (completo, 3 bloques + re-analisis + correccion nombre tabla)
- `CONSULTAS-FUNCIONALES-DMSDELIVER-1815.md` (3 consultas resueltas)
- `nucleo-comprobante-venta.erd.json` (18 tablas, 19 rels, 1 UQ + memo) - cabecera/detalle/percepciones/cuotas/entry_types/rel + verdes

## generate-sql 1815 - COMPLETADO Y VALIDADO (07/09)
SQL generado en erd-documents/DMSDELIVER-1815/ y VALIDADO contra Postgres 16 en Docker (los 3 pasan):
- `emision-facturas-repuestos.sql` -> DDL maestro, 10 tablas NUEVAS (VALIDO):
  tecnicas: acm_awr_spare_part_sale_invoice_entry_types, acm_awr_collection_condition_due_types,
  acm_awr_iibb_alicuota_types, acm_awr_billing_statuses; ABM: acm_awr_collection_conditions;
  1:N: dms_partner_iibb_perceptions, acm_awr_company_iva_perceptions, acm_awr_company_iibb_jurisdictions;
  nucleo: dms_spare_part_sale_invoices (cabecera) + _items (detalle) + _perceptions + _installments;
  rel: rel_albaran_spare_part_sale_invoices (N:M remito-factura).
- `emision-facturas-repuestos-alter.sql` -> ALTER de tablas existentes (VALIDO con stubs):
  dms_partners (+iva_perception_flag), acm_awr_company (+iibb, activity_start_date, 2 flags agente),
  acm_awr_branches (+province_id FK, locality, postal_code, email), dms_albaran (+billing_status_id FK, +proforma_id nullable sin FK).
  -> ALTER van con el DEV (SIN DevOps de scripts).
- `emision-facturas-repuestos-datos-tablas-tecnicas.sql` -> precargas 4 tecnicas (VALIDO):
  entry_types (spare_parts/descriptive), due_types (invoice_date/fortnight),
  iibb_alicuota_types (fixed/padron), billing_statuses (not_billed/partially_billed/billed).
- `analisis-comandos.txt` -> modulo DMS mfe-spare-part-sale-invoices (Inventarios y Suministros) con
  read/find/create/update/print (sin delete); Admin>Comprobantes subitem collection-conditions con read/find/create/update/delete.
Nota: create cubre la emision (US-1818, logica automatica al confirmar). NC/ND y delete de factura fuera de alcance.
DevOps: repos NUEVOS SI (baas-spare-part-sale-invoices + mfe + baas-lookup-collection-conditions + mfe-admin-lookup + baas-lookup de las tecnicas). Scripts SI (tablas nuevas del maestro + precargas). Los ALTER NO van a DevOps.

## Contexto de la epica 1815 (para retomar sin releer todo)
- **Tipo:** mixto (tablas nuevas + ALTER + logica de calculo). Primera funcionalidad de FACTURACION de venta.
- **14 US en alcance** (Ready To Develop). 1817 (desde OV) y 1873 (Contado) FUERA (To Be Approved). NC/ND = otra epica.
- **Tabla nucleo:** `dms_spare_part_sale_invoices` (VENTA) - NO confundir con `dms_spare_part_invoices` (COMPRA/ingreso, epica 1770, ya existe en erd-documents/COMPRAS/COMPROBANTE-REPUESTOS/). Repos NUEVOS: `baas-spare-part-sale-invoices` + `mfe-spare-part-sale-invoices`.
- **3 consultas funcionales: TODAS RESUELTAS** (ver CONSULTAS-FUNCIONALES-DMSDELIVER-1815.md):
  - C1 (bloqueante): tabla de comprobantes = DOS TABLAS DISTINTAS (venta separada de compra). RESUELTA -> dms_spare_part_sale_invoices.
  - C2: formulas de totales -> Clara corrigio la US-1843 + adjunto Excel (Ejemplo-totales-Factura-emitida.xlsx en la carpeta). Formula: Monto IVA = Base*Alicuota/100; Subtotal c/desc = Subtotal*(100-desc)/100; Total = Subtotal c/desc + Perc IVA + Perc IIBB (sin re-sumar IVA). Pendiente menor: avisar a Clara que el TEXTO de C4/C5 quedo "(100/Alicuota)" que no coincide con su Excel -> implementar segun Excel.
  - C3: Forma de Ingreso = TABLA TECNICA `acm_awr_spare_part_sale_invoice_entry_types` (puede extenderse, NO flag). RESUELTA.

## OUTPUT ya generado en erd-documents/DMSDELIVER-1815/
- `ANALISIS-DMSDELIVER-1815.md` (completo, 3 bloques + re-analisis + correccion nombre tabla)
- `CONSULTAS-FUNCIONALES-DMSDELIVER-1815.md` (3 consultas resueltas)
- `nucleo-comprobante-venta.erd.json` (18 tablas, 19 rels, 1 UQ + memo) - cabecera/detalle/percepciones/cuotas/entry_types/rel + verdes
- `ampliaciones-config.erd.json` (13 tablas, 10 rels, 4 UQ + memo) - collection_conditions + tecnicas + ALTERs (partners/company/branches/albaran)
- `Ejemplo-totales-Factura-emitida.xlsx` (referencia de formulas de Clara)
- Generadores de los DER: `.tmp/_gen_der_nucleo.py` y `.tmp/_gen_der_ampliaciones.py` (por si hay que regenerar).
- **FALTA:** los 2 `.png` (exportar manual desde ERD Editor tras validar el SQL), el `.sql`, `analisis-comandos.txt`.

## Estructura de subtareas prevista (para create-task)
- L1 BAAS+tabla nucleo (baas-spare-part-sale-invoices + 4 tablas) con logica automatica al confirmar.
- L1 tecnicas (baas-lookup-collection-conditions + due_types + entry_types + iibb_alicuota_types + billing_statuses) con precarga.
- L1 ALTER (partners/company/branches/albaran + detalle 1:N + rel). Los ALTER van con el dev (sin DevOps scripts); las tablas NUEVAS si van a DevOps scripts.
- L2 modulo DMS "Comprobantes" (Inventarios y Suministros) + comandos; Admin>Comprobantes subitem Condiciones de Cobro.
- L4 mfe-spare-part-sale-invoices + mfe-admin-lookup-collection-conditions + ajustes MFE de partners/companies/branches/albaran. Prototipos: 1816, 1841, 1843 (descargar de las US).
- DevOps repos SI (baas/mfe nuevos). DevOps scripts SI (tablas nuevas). Sin L5/L6.
- **Epic DEV destino de la TC: PREGUNTAR antes de create-task** (no definida aun).

## REGLAS/ESTANDARES agregados esta sesion (ya aplicados, NO rehacer)
- **Regla 29** (proyecto-dms): solo se analizan US en Ready To Develop.
- **Regla 30** (proyecto-dms): el analisis NO se corta por consultas bloqueantes; se analiza TODO y al final se listan ordenadas por prioridad; con las respuestas -> re-analisis; si cierra -> siguiente comando.
- **Regla 31** (proyecto-dms): estandares OBLIGATORIOS al generar el DER (comentario en cada campo, DEFAULTs, NULL/NOT NULL exacto, UQ solo con respaldo, tecnica-catalogo vs detalle-1:N, memo morado, relaciones identification:false, consultar DERs existentes antes de nombrar). Reforzado tambien en skill design-db.
- analyze-us: cierre reescrito (lista consultas ordenadas por prioridad al final). make-tc Gate 1 alineado.
- Generalizacion de roles: "el TL" (antes Manuel) y "el funcional" (antes Clara). Assignee Jira sigue siendo manuel.contrera.
- mapa-servicios.md: agregada la entrada de la epica 1815 (regla 27 - mapa vivo).

## Errores cometidos en la prueba (aprendizajes, ya corregidos en reglas):
1. Fui frenando el analisis de a poco en cada consulta -> debe analizarse TODO primero (regla 30).
2. El DER salio sin comentarios de campo, sin defaults, sin UQ -> regla 31 + design-db reforzado.
3. Puse UQ inventadas (PV+numero, rel) sin respaldo de US -> solo UQ con respaldo.
4. Dibuje `users` huerfana (solo FK auditoria) -> no se dibuja si no hay FK de negocio.
5. Casi uso `dms_spare_part_invoices` (ya existia, compra) -> consultar DERs existentes antes de nombrar.

## Pendiente de verificar en la prueba (no resuelto):
- Relaciones azul-sin-puntear vs rojo-punteada en el editor: es cosmetico del tema (el JSON usa identification:false + relationshipType:16 igual que los DER del proyecto). NO afecta SQL. Queda validar visualmente si molesta.
- Flags de negocio (installments_flag, active_flag, advance_flag, etc.) con DEFAULT: revisar al generar el DDL en generate-sql que lleven su default correcto.

# ================================================================



## >>> PRUEBA REAL EN CURSO - analyze-us 1815 (07/09) <<<
- Se esta probando el flujo con la epica DMSDELIVER-1815 (Repuestos: Emision de Facturas). analyze-us corrio OK: leyo epica+16 US por MCP, detecto y extrajo la MEET (transcripciones-meets/MEET-DMSDELIVER-1815.docx, via python-docx), aplico reglas (RTD -> 1817/1873 fuera; selectores->tabla tecnica; criterio contable), consulto puntos tecnicos con el TL, genero ANALISIS + CONSULTAS-FUNCIONALES en erd-documents/DMSDELIVER-1815/.
- Analisis completo de las 14 US en alcance (3 bloques). BLOQUEADO para design-db por Consulta 1 (tabla de comprobantes: unificacion repuestos/cliente/venta). Consultas 2 y 3 no bloqueantes. Esperando definiciones del funcional -> luego RE-ANALISIS.
- **REGLA NUEVA 30 (VERIFICADA en la prueba)**: el analisis NO se corta por consultas bloqueantes; se analiza TODO de punta a punta y RECIEN AL FINAL se listan las consultas ordenadas por prioridad (bloqueantes primero). Con las definiciones -> re-analisis con lo que ya se tiene; si cierra, se sigue con design-db. Agregada a proyecto-dms.md (regla 30), analyze-us (cierre reescrito) y make-tc (Gate 1). Correccion de comportamiento: en esta prueba fui frenando de a poco en cada consulta -> debe analizarse todo primero.
- Tambien se agrego: cierre de analyze-us lista consultas ordenadas por prioridad SIEMPRE (bloqueantes primero); regla 29 (solo US Ready To Develop).


# ESTADO DE LA SESION - Suite Kiro (MCP + reestructuracion) - 2026-09-04

> Arrancar con el agente dms-dev (Ctrl+Shift+D o kiro-cli chat --agent dms-dev).

## >>> RETOMAR AQUI (04/09 11:45) - RENOMBRE VERIFICADO + DOCS REESCRITAS <<<

### HECHO EN ESTA SESION (04/09 mediodia):
1. **Verificado que Kiro levanta OK en la ruta nueva `kiro-cli-toolkit`**: MCP Jira (myself -> manuel.contrera@devactiva.net) y Bitbucket (baas-partners) autentican OK. Estructura de raiz correcta.
2. **README.md REESCRITO** como guia de onboarding (9 secciones). Nombre de repo/carpeta = `kiro-cli-toolkit`. SIN refs al repo personal de GitHub.
3. **SETUP-MCP-CREDENCIALES.md REESCRITO** con el metodo Plan C REAL (agente global con tokens hardcodeados; descarta el metodo viejo $VAR).
4. **Limpieza refs historicas KIRO-MANU-TEAM**: prompt-kiro.md (10 rutas -> refs relativas a ejemplos), configuracion-tareas-constructivas.md L685 (ruta portable). KIRO-COMO-USAR-ESTA-MARAVILLA.txt ELIMINADO por Manuel. erd-documents/ SE QUEDA (para probar el flujo local).
5. **ORQUESTADOR creado**: `.kiro/skills/make-tc/SKILL.md`. Encadena los 4 pasos (analyze-us -> design-db -> generate-sql -> create-task) con 2 GATES humanos: (G1) validar analisis tras analyze-us; (G2) exportar el .png del DER a mano tras design-db+generate-sql (solo si hay DER). No toca Jira hasta el Tramo 4. Reusa los 4 skills, no duplica logica. El README ya menciona make-tc como el orquestador.
6. **Render automatico del .png DESCARTADO** (investigado a fondo): el web component @dineug/erd-editor renderiza en **closed shadow root** y su API publica NO expone export a PNG (solo getSchemaSQL). El plugin de VS Code solo registra comandos showSource/showEditor (sin export). Puppeteer no puede extraer el PNG de forma limpia/estable. DECISION: el .png sigue siendo MANUAL (Kiro/usuario lo exporta desde ERD Editor); el orquestador para en GATE 2 y lo pide. Se probo Puppeteer + esm.run (el custom element carga, pero shadowRoot=null por ser closed) y se descarto.
7. **Rama `develop` de erd-documents DOCUMENTADA**: verificado que master/main da 404 "Commit not found". Los DERs se leen de `bb_get /repositories/fordar/erd-documents/src/develop/<DOMINIO>/...`. Anotado en: analyze-us, design-db, make-tc (SKILL.md) + configuracion-tareas-constructivas.md + proyecto-dms.md.
8. **CONSULTAS FUNCIONALES en el flujo**: analyze-us ahora DETECTA dudas para el funcional, las redacta CLARAS y autocontenidas (numeradas, BLOQUEANTE/NO BLOQUEANTE) en `CONSULTAS-FUNCIONALES-DMSDELIVER-XXXX.md` (enunciado + origen US + por que importa + opciones/recomendacion + campo Respuesta). El cierre de analyze-us y el GATE 1 de make-tc: si hay BLOQUEANTES abiertas NO se avanza -> el usuario las pasa al funcional, trae respuestas, se vuelcan al archivo y se RE-ANALIZA; NO BLOQUEANTES permiten avanzar con supuesto explicito. Ajustado en analyze-us (paso 13 + output + cierre) y make-tc (Tramo 1 + tabla gates + reglas).
9. **DIRECTORIO transcripciones-meets/** (raiz del toolkit): creado con README + `.gitkeep`. Convencion `MEET-DMSDELIVER-XXXX.doc(x)`. analyze-us mira ese directorio: si esta la meet la suma como contexto de refinamiento; si no esta, sigue SIN meet (no frena), avisando. RE-ANALISIS: relee las US de Jira + vuelve a mirar el directorio (por si se dejo la meet) + incorpora respuestas de consultas funcionales. Ajustado en analyze-us (seccion Re-analisis + paso 3 MEET) + steering (proyecto-dms regla 16 y seccion MEET, configuracion-tareas-constructivas flujo + seccion MEET + tablas de fuentes). **Git: se VERSIONA la carpeta (README + .gitkeep) pero NO su contenido** (`.gitignore`: `transcripciones-meets/*` + excepciones README/.gitkeep). VERIFICADO con git check-ignore: la carpeta existe al clonar, las transcripciones .doc(x) quedan ignoradas.
10. **MAPA DE SERVICIOS VIVO / ACUMULATIVO**: `mapa-servicios.md` (steering, auto-cargado) es el INDICE VIVO. Regla: cada vez que se mapea un repo/servicio nuevo o se crea/analiza un DER, se AGREGA/ACTUALIZA su entrada para futuros analisis sin re-mapear. analyze-us lo actualiza al mapear (paso 5); create-task registra los servicios/tablas nuevos que crea la TC (cierre). Formato conciso (fila por servicio + relacion s2s); detalle profundo en el ANALISIS de la epica, no en el mapa (para que escale). Encabezado del mapa marcado como "Documento VIVO/acumulativo". Formalizado como regla 27 en proyecto-dms.md.
11. **VALIDADOR DE SQL (delegado a Postgres en Docker)**: creado `scripts/validate_sql.py`. Levanta un Postgres efimero, crea STUBS (solo PK) de tablas externas referenciadas por FK + funcion `udf_super_admin_user_id()`, corre el DDL con ON_ERROR_STOP=1 y reporta OK/error con linea. VERIFICADO: SQL valido -> exit 0 "SQL VALIDO" + nota de tablas externas; SQL con error -> exit 1 con el error exacto de Postgres. Integrado en generate-sql (paso "Validacion del SQL") y make-tc (Tramo 5b). Red de seguridad: si no hay Docker, avisa y continua (no bloqueo duro). Detecta errores de sintaxis/tipos/constraints antes de crear la TC.
12. **README: seccion ARQUITECTURA Y ORQUESTACION** agregada (seccion 2): componentes (agente/steering/skills/MCP/scripts), modelo de delegacion (que resuelve cada herramienta), diagrama de gates humanos, conocimiento acumulativo. Secciones renumeradas 1-10. validate_sql.py en tabla de scripts + estructura. (Nota: hubo que corregir mojibake por un Set-Content -Encoding UTF8; los diagramas quedaron en ASCII simple.)
13. **PUNTO TECNICO A DEFINIR = consultar con el TL, NO decidir solo**: si tras el analisis (o durante DER/SQL) surge una decision de IMPLEMENTACION no resuelta por US/MEET/estandares (nombre ambiguo, separar/unificar BAAS, modelado dudoso, indice/FK opcional, nombre menu-component/agrupador/categoria, etc.), se CONSULTA con el TL (punto + opciones + recomendacion) antes de decidir/bajar a TC. Distinto de consulta funcional (esa va al funcional). Agregado en: analyze-us (paso 14 + output "Puntos tecnicos a definir" + cierre 2b), design-db (seccion punto tecnico), generate-sql (seccion punto tecnico), make-tc (Gate 1 + regla transversal), proyecto-dms.md (regla 28), README (Gate 1 arquitectura).

14. **GENERALIZACION DE ROLES (04/09)**: (a) consultas funcionales van "al funcional" (sin nombre; antes "Clara"); (b) el rol que valida/decide y ejecuta la herramienta es "el TL" (Tech Lead; antes "Manuel"). OJO: el **assignee** de TC/subtareas/DevOps en Jira SIGUE siendo `manuel.contrera` (dato operativo, NO se toca). Cambiado en skills, steering (proyecto-dms + configuracion-tareas), README y agente example (JSON validado OK). Se conservan menciones historicas (VERIFICADO con Manuel, CONFIRMADO Clara, git, ejemplos) como trazabilidad.
15. **CORRECCION parent de la TC en create-task**: decia "parent = Epic DMSDELIVER-XXXX" (MAL). Corregido: la TC cuelga de la **Epic del proyecto DEV** que el TL indique (ej. COMPRAS DEV-4349); a las US de DMSDELIVER se linkea por `implements`. Precondicion ahora exige preguntar la Epic destino de DEV. README seccion 6 nueva "Valores y parametros de trabajo": las 2 epicas (funcional DMSDELIVER vs Epic DEV destino), datos fijos Jira (proyecto DEV, assignee manuel.contrera, priority/severity/label kiro_tasks), ramas (repos master>stage>develop, erd-documents develop), roles TL/funcional. Secciones renumeradas 1-11.

### PENDIENTE INMEDIATO (retomar aca):
1. **KIRO-COMO-USAR-ESTA-MARAVILLA.txt**: ELIMINADO por Manuel (04/09). OK.
2. **.git/config + .git/FETCH_HEAD**: apuntan al repo personal (BenicioDonata/KIRO-MANU-TEAM). NO es contenido versionable; Manuel configura el remote de la empresa (git remote set-url) aparte.
3. **Commit git** (lo maneja Manuel).
4. **Probar el flujo de 4 comandos** con epica nueva (usar `erd-documents/` local para el OUTPUT). Correr paso a paso, deteniendose en cada checkpoint.

### POR QUE NO SE ROMPE CON EL RENOMBRE (Opcion B - portabilidad, VERIFICADA 04/09):
- **Scripts portables** (detectan su raiz, NO tienen rutas absolutas):
  - `scripts/jira-utils.ps1` -> credenciales via `$PSScriptRoot` + `..` (Split-Path parent).
  - `scripts/generate_ddp.py` -> `TOOLKIT_ROOT` + `TEMPLATE_PATH` via `os.path.dirname(__file__)`. VERIFICADO: encuentra el template.
  - `scripts/create_devops_scripts.py` -> `TOOLKIT_ROOT` via `__file__`.
- **Agente global** (~/.kiro/agents/dms-dev.json): sin rutas absolutas (verificado, grep sin matches). Resources relativos al workspace.
- **Docs steering** actualizadas a rutas relativas (credenciales-jira.json "raiz del toolkit", carga modulo "<ruta-al-toolkit>", mapeo repos por MCP).
- **.git/config**: remote sigue GitHub BenicioDonata/KIRO-MANU-TEAM. Renombrar carpeta LOCAL no afecta el remote. Si se quiere renombrar el repo remoto -> hacerlo en GitHub + git remote set-url (OPCIONAL, aparte).

### PENDIENTE INMEDIATO (retomar aca):
1. **Commit git** (lo maneja Manuel). La estructura y los cambios de hoy estan untracked/modificados.
2. **Probar el flujo de 4 comandos (o make-tc)** con epica nueva (usar `erd-documents/` local para el OUTPUT). Correr paso a paso, deteniendose en cada gate.

### YA HECHO (no rehacer):
- README de onboarding reescrito (9 secciones + make-tc + transcripciones-meets + consultas funcionales + erd-documents en workspace + rama develop).
- SETUP-MCP-CREDENCIALES.md reescrito (metodo Plan C real).
- Limpieza refs KIRO-MANU-TEAM (prompt-kiro, configuracion-tareas-constructivas). KIRO-COMO-USAR-ESTA-MARAVILLA.txt eliminado por Manuel. n8n-workflows/ y DERs/ ya no estan en la raiz. erd-documents/ SE QUEDA (prueba local).

### MEJORA FUTURA - MCP de transcripcion de meets (Teams/SharePoint) [documentado, NO implementado]:
- Fuente de las grabaciones: **SharePoint/Stream del tenant devactiva** (reuniones de Teams, ej. REFINAMIENTOS). La URL es de stream.aspx (no descarga directa).
- Candidato: MCP `ITSpecialist111/MicrosoftGraph_Transcript_MCP` (trae transcripts de Teams via Microsoft Graph API, OAuth OBO). API oficial: Graph `List transcripts` / `Get callTranscript`.
- **BLOQUEANTE (requiere IT/admin del tenant):** app registrada en Azure AD/Entra ID (client ID + secret) + permisos Graph (`OnlineMeetingTranscript.Read.All`, `Files.Read.All`/`Sites.Read.All`) con **consentimiento de admin**. La doc de Graph aclara: "Access to this API is governed by tenant administrator settings". El acceso de USUARIO a SharePoint NO alcanza para la API.
- El transcript se obtiene por meetingId/transcriptId de Graph, NO por la URL de SharePoint -> habria que resolver el meeting.
- **DECISION (04/09): seguimos MANUAL** (bajar el Transcript desde Stream y pegarlo en `transcripciones-meets/MEET-DMSDELIVER-XXXX.docx`). Cuando IT provea la app de Azure AD, integrar el MCP al agente dms-dev (igual que Jira/Bitbucket) + un paso/skill de transcripcion que delegue en el MCP y deje el .doc en transcripciones-meets/, previo a analyze-us.

---


## >>> REESTRUCTURACION COMPLETA (04/09) - suite limpia <<<
El proyecto quedo reorganizado como "suite" pura (agente + skills + steering + scripts). Los DATOS de trabajo ya NO son carpetas locales: viven en Jira/Bitbucket/workspace y se acceden por MCP.

### Estructura final del repo local:
```
KIRO-MANU-TEAM/
├── .kiro/
│   ├── agents/dms-dev.json.example   (plantilla sin secretos; el real esta en ~/.kiro/agents/)
│   ├── steering/                     (contexto auto-cargado por el agente)
│   │   ├── proyecto-dms.md, mapa-servicios.md, configuracion-tareas-constructivas.md
│   │   ├── generar-registro-document-sequences.txt, como-se-genera-item-categoria-menu-dms.txt, prompt-kiro.md
│   │   └── ejemplos/                 (10 .md + 11 .doc, tareas ejemplo, minusculas-con-guiones)
│   ├── assets/                       (binarios: ddp-stage-prod-template.docx, ddp-stage-prod-xxxx.docx, estandar-dominio-de-datos.pdf, grafica-importar-exportar.jpg)
│   ├── skills/                       (analyze-us, design-db, generate-sql, create-task, make-tc)
│   └── ESTADO-SESION-SUITE.md, SETUP-MCP-CREDENCIALES.md, TODO-MCP-BITBUCKET.md, settings/
├── scripts/                          (jira-utils.ps1, generate_ddp.py, create_devops_scripts.py)
├── .gitignore, credenciales-jira.json (ignorada), README.md
└── .tmp/                             (ignorada: backups de las fases + legacy-temp)
```

### Modelo de datos (todo por MCP / workspace):
- **INPUT US** -> MCP Jira (`jira_get /rest/api/3/issue/DMSDELIVER-XXXX`).
- **Mapeo de repos** -> MCP Bitbucket (`bb_get /repositories/fordar/<repo>/src/<rama>/<path>`).
- **DERs existentes** -> MCP Bitbucket (`bb_get /repositories/fordar/erd-documents/...`).
- **OUTPUT (DER+SQL)** -> se escribe en el repo `erd-documents` del workspace del IDE: `erd-documents/DMSDELIVER-XXXX/`.
- **Adjuntos + DDP** -> siguen por script PowerShell (descarga con Invoke-WebRequest, subida con Upload-FileToJira, DDP con generate_ddp.py). El MCP no maneja binarios.

### Fases ejecutadas (04/09):
- **Fase A**: 18 temporales de debugging (_diag_*, _planc_*, etc) -> .tmp/legacy-temp/.
- **Fase B**: repos/, US-INPUT/, OUTPUT/, erd-documents/ -> .tmp/fase-b-backup/ (ahora por MCP/workspace).
- **Fase C**: CONTEXTO_TECNICO/ -> .kiro/steering/ (textos, renombrados minusculas) + .kiro/assets/ (binarios). Rutas actualizadas en: agente global (resources con globs, prompt a MCP, JSON validado, tokens len192 OK), dms-dev.json.example, generate_ddp.py, proyecto-dms.md, configuracion-tareas-constructivas.md, README.md. Backup en .tmp/fase-c-backup/.
- **Fase D**: verificado -> template DDP abre OK con python-docx (3 parrafos), CONTEXTO_TECNICO eliminada, estructura final correcta.

### Verificacion MCP (sigue OK - no se toco la config de tokens):
jira_get /myself OK, bb_get repos OK, jira escritura/delete OK (ver historial mas abajo).

### Pendientes menores (no criticos):
- prompt-kiro.md conserva 9 refs historicas a CONTEXTO_TECNICO/TAREA_*.doc (es la narracion original del flujo; no es instruccion activa).
- Adjuntos por MCP: sin validar (hipotesis: siguen por Upload-FileToJira).
- DERs/ y n8n-workflows/ en la raiz: residuales de etapa anterior, no molestan (evaluar si sacarlos).
- Commit pendiente: la estructura nueva esta untracked en git (remote GitHub BenicioDonata/KIRO-MANU-TEAM). credenciales-jira.json y .tmp/ estan ignoradas (OK).

### Temporales borrables (.tmp/): scripts _faseA/B/C/D_*.ps1, _agent_check*, _fase*_result.txt.

---

## >>> FLUJO SEPARADO EN 4 COMANDOS (04/09) - skills creados, PENDIENTE PROBAR <<<
El monolito make-tkt se separo en 4 skills individuales (make-tkt NO se toco, queda como referencia; el orquestador se vera mas adelante). Cada comando = un skill en `.kiro/skills/<nombre>/SKILL.md`. Se invocan por nombre: "analyze-us XXXX" (XXXX = numero de epica -> DMSDELIVER-XXXX).

### Cadena secuencial (cada paso verifica el output del anterior):
1. **analyze-us XXXX** -> lee epica+US por MCP (JQL parent, fallback issuelinks Polaris), mapea repos/DERs por MCP, analiza (lider tecnico + criterio contable). Determina el TIPO DE EPICA (tablas-nuevas/alter/reporte-funcion/mixto) y esboza comandos. Escribe `erd-documents/DMSDELIVER-XXXX/ANALISIS-DMSDELIVER-XXXX.md`. ES EL CHECKPOINT: presenta el analisis y espera confirmacion del usuario. NO toca Jira.
2. **design-db XXXX** -> lee el ANALISIS, confecciona el DER `*.erd.json` (segun TIPO: reporte-funcion no lleva DER). NO toca Jira. Recuerda exportar el .png manual.
3. **generate-sql XXXX** -> lee DER+analisis, genera `*.sql` (DDL maestro o funcion fn_*) + `*-datos-tablas-tecnicas.sql` + `analisis-comandos.txt`. NO toca Jira.
4. **create-task XXXX** -> verifica analisis+DER+SQL+.png, crea en Jira por MCP: DevOps (repos/scripts), TC + subtareas (L1-L5, sin L6), links (implements->US, is blocked by<-DevOps), adjuntos (por script: .png/.sql/DDP/prototipos). UNICO que escribe en Jira.

### Puntos de diseno clave:
- INPUT (US, repos, DERs) por MCP. OUTPUT en `erd-documents/DMSDELIVER-XXXX/` del workspace. Los 4 skills verifican que el repo erd-documents este en el workspace antes de escribir.
- El .png del DER es MANUAL del usuario (export desde ERD Editor). create-task lo verifica y frena si falta.
- El TIPO DE EPICA (definido en analyze-us) fluye a design-db y generate-sql para decidir DER/DDL/funcion sin ambiguedad.
- Los 3 primeros pasos NO tocan Jira (solo create-task escribe) -> se puede iterar/ajustar sin ensuciar Jira.

### PENDIENTE: probar el flujo completo con una epica nueva (Manuel la tendria hoy 04/09).
- ANTES de probar: reiniciar Kiro (para cargar los 4 skills nuevos + agente actualizado) y tener el repo erd-documents en el workspace.
- Recomendacion: correr paso a paso, deteniendose en cada checkpoint, para validar cada skill antes de encadenar. Si algo falla en un paso, se ajusta el skill (los 3 primeros no crearon nada en Jira).

---



## >>> MCP RESUELTO - PLAN C EXITOSO Y VERIFICADO (03/09 17:39) <<<
El MCP de Jira y Bitbucket FUNCIONA con el agente dms-dev. Verificado end-to-end esta sesion:

| Test | Comando | Resultado |
|------|---------|-----------|
| Jira auth | jira_get /rest/api/3/myself | OK -> manuel.contrera@devactiva.net (accountId correcto) |
| Jira lectura | (validado sesion previa + auth) | OK |
| Jira escritura | jira_post .../DEV-2480/comment | OK -> comentario id 53009 creado |
| Jira delete | jira_delete .../comment/53009 | OK -> borrado limpio (204) |
| Bitbucket auth | bb_get /repositories/fordar/baas-partners | OK -> {slug,name,is_private:true} |
| Bitbucket lectura codigo | bb_get /repositories/fordar/baas-partners/src/master/ | OK -> estructura del repo (bin,config,public,src,composer.json...) |

CONCLUSION: ya NO se depende de descargar US ni clonar repos. Se puede leer Jira + Bitbucket por MCP y escribir en Jira (crear/comentar/linkear/borrar).

### Que resolvio el problema (PLAN C):
- AGENTE GLOBAL `C:\Users\Usuario\.kiro\agents\dms-dev.json` CON bloque `mcpServers` hardcodeado (tokens reales, len 192 c/u, fuera del repo).
- Se elimino el `dms-dev.json` del WORKSPACE (repo). La doc oficial: "local agents (.kiro/agents/) take precedence over global". Con el del repo presente (sin mcpServers) ganaba y daba 0 servers. Al quitarlo, Kiro resuelve el dms-dev GLOBAL (que trae mcpServers con tokens literales -> no depende de interpolacion $VAR, que era el bug de fondo).
- Plantilla sin secretos para otros devs: `.kiro/agents/dms-dev.json.example` (con _comment_mcp).
- Repo sin secretos. Tokens reales SOLO en ~/.kiro.

### PENDIENTE MENOR - Adjuntos por MCP (no bloqueante):
- Falta validar si se pueden subir binarios (.png/.sql/.docx) por MCP (multipart) o si siguen por `Upload-FileToJira` del script.
- HIPOTESIS: adjuntos siguen por script (el MCP no maneja multipart). Validar cuando toque adjuntar algo real.

### Temporales borrables (limpiar cuando se quiera):
_planc_validate.ps1, _planc_validate.txt, _diag_auth*, _diag_global*, _validate_agent*, _diag_mcp*, _check_env.ps1, _env_result.txt, _agent_validate.txt (raiz del proyecto + scripts/).

--- (bloque previo, superado) ---
DIAGNOSTICO DEFINITIVO: **CASO B CONFIRMADO** (el agente NO interpola $VAR). Ya se aplico el fix. FALTA REINICIAR + VERIFICAR.

VERIFICADO ESTA SESION (03/09 16:15-16:20) via scripts _diag_auth.ps1 y _diag_global.ps1:
- MCP jira_get /rest/api/3/myself y bb_get /repositories/fordar/baas-partners -> AMBOS 401 (Client must be authenticated).
- PERO env vars VIVAS en el proceso de Kiro: email len29 (manuel.contrera@devactiva.net), jira len192, bb len192 (Process Y User).
- Tokens VALIDOS directo contra API: JIRA(user-token) BASIC OK, BB(user-token) BASIC OK.
- El mcp.json global tiene los MISMOS tokens que las env vars (GLOBAL==USER True/True) y AMBOS dan OK directo (GLOBAL-jira OK, GLOBAL-bb OK).
- CONCLUSION: tokens y env vars perfectos. El unico motivo del 401 es que kiro-cli con --agent dms-dev NO interpola el `$VAR` del bloque mcpServers del agente (pasa el literal al server). = CASO B.

FIX YA APLICADO (03/09 16:20):
- Se QUITO el bloque `mcpServers` del `.kiro/agents/dms-dev.json` (validado: JSON OK, mcpServers AUSENTE).
- La config MCP queda SOLO en el global `~/.kiro/settings/mcp.json` (C:\Users\Usuario\.kiro, fuera del repo, tokens reales hardcodeados y VERIFICADOS OK).
- Repo sigue sin secretos. `.kiro/settings/mcp.json.example` (placeholders) queda como plantilla para otros devs.

>>> ACCION AL REINICIAR: reiniciar Kiro con `kiro-cli chat --agent dms-dev` y correr:
  1. /mcp -> jira + bitbucket deben aparecer running/Initialized.
  2. jira_get /rest/api/3/myself -> debe devolver el email (ya NO 401).
  3. bb_get /repositories/fordar/baas-partners -> debe devolver {slug,name,is_private}.
- SI FUNCIONA: --agent SI toma el mcp.json global cuando el agente no define mcpServers. Objetivo cumplido. Seguir con "simplificaciones" (leer US/repos por MCP) y reestructuracion.
- SI SIGUE EN 0 servers (--agent NO toma el global): plan C -> convertir dms-dev en agente GLOBAL en `~/.kiro/agents/dms-dev.json` CON el bloque mcpServers hardcodeado (tokens reales, fuera del repo), y dejar en el repo `dms-dev.json.example` sin secretos. Asi --agent usa el agente global (que si trae su propio mcpServers con tokens literales, sin depender de interpolacion).

NOTA sobre "Mcp Approved Env Vars": la doc oficial NO lo menciona; con --agent + $VAR NO funciono igual. Por eso se abandona el esquema $VAR y se usa config global hardcodeada (fuera del repo).

3 env vars seteadas (setx User, siguen utiles para scripts .ps1 directos aunque el MCP ya no dependa de ellas): ATLASSIAN_USER_EMAIL, ATLASSIAN_API_TOKEN (Jira), BITBUCKET_API_TOKEN.

Temporales de esta sesion (borrables): _diag_auth.ps1, _diag_auth_result.txt, _diag_global.ps1, _diag_global_result.txt, _validate_agent.ps1, _validate_agent.txt.

--- HISTORIAL PREVIO ---

## Punto 03/09 16:05 (superado)
BUG: env usaba $VAR sin resolver -> se penso que ${VAR} lo arreglaba. Resulto que los tokens del proceso SON validos
(verificado directo). Se probo ${VAR} y luego se volvio a $VAR (doc oficial). Global quedo hardcodeado como respaldo.

## Punto anterior (03/09 15:47)
MCP LEVANTAN OK (jira 5 tools running, bitbucket 6 tools running). PROBLEMA ERA EL TOKEN DE JIRA (scopes).
CAUSA RESUELTA. FALTA SOLO **REINICIAR KIRO** para que el proceso tome el token de Jira nuevo, y re-testear por MCP.

DIAGNOSTICO FINAL (03/09 15:40-15:47) - verificado con scripts _diag_mcp*.ps1 (API directa, aisla token vs MCP):
- Interpolacion $VAR: NO era el problema. Las 3 env vars estan VIVAS en el proceso (email len29, jira/bb tokens len192, tanto Process como User). El fix del bloque mcpServers en el agente (formato $VAR) FUNCIONO: /mcp ahora muestra jira running (5 tools) + bitbucket running (6 tools).
- BITBUCKET: token OK. Probado directo contra api.bitbucket.org/2.0/repositories/fordar -> OK con Basic (email:token) Y con Bearer. El repo fordar es accesible. (El MCP bb_get daba 401 pero era por el token viejo cargado en el proceso; con reinicio deberia andar.)
- JIRA: el token viejo daba 401 (Basic) / 403 (Bearer = autentica pero SIN scopes). Era un API token scoped (ATATT3...) sin los scopes de Jira.
- Manuel REGENERO el token de Jira. El token NUEVO (leido de nivel User) FUNCIONA: `JIRA USER-token BASIC OK: manuel.contrera@devactiva.net`. El server MCP de Jira usa Basic auth (email:token) -> este token nuevo sirve.
- PERO: el PROCESO de Kiro todavia tiene el token VIEJO cargado (Process != User; setx NO actualiza procesos ya corriendo). Por eso los MCP siguen fallando auth hasta reiniciar.

APRENDIZAJE CLAVE (documentar): el server @aashari/mcp-server-atlassian-jira usa **Basic auth (email:token)**. Un API token scoped de Atlassian debe tener los scopes read:jira-work/write:jira-work/read:jira-user Y funcionar con Basic. El token nuevo de Manuel cumple (Basic OK). Email Atlassian confirmado: manuel.contrera@devactiva.net.

LO QUE HAY QUE HACER APENAS ARRANQUE LA SESION NUEVA:
1. **REINICIAR Kiro** arrancando con: kiro-cli chat --agent dms-dev  (para que el proceso tome el ATLASSIAN_API_TOKEN nuevo del registro User).
2. /mcp -> confirmar jira + bitbucket running.
3. Jira LECTURA por MCP: jira_get /rest/api/3/issue/DEV-4349 (Epic COMPRAS) -> debe devolver datos (ya no 401).
4. Bitbucket LECTURA por MCP: bb_get /repositories/fordar/baas-partners -> debe devolver datos (token BB ya validado directo).
5. Jira ESCRITURA (prueba controlada): jira_post comentario en un tkt de prueba.
6. ADJUNTOS: probar subir binario por MCP vs Upload-FileToJira. HIPOTESIS: adjuntos siguen por script.
7. Si todo OK -> "simplificaciones" (leer US y repos por MCP) y reestructuracion de carpetas (mas abajo).

ARCHIVOS TEMPORALES de esta sesion (borrables): _check_env.ps1, _env_result.txt, _agent_validate.txt, _diag_mcp.ps1, _diag_mcp2.ps1, _diag_mcp3.ps1, _diag_result.txt, _diag_result2.txt, _diag_result3.txt en la raiz del proyecto.

SEGURIDAD PENDIENTE: el token de Jira viejo quedo expuesto en texto plano (dms-dev.json viejo + chat) -> Manuel ya lo REGENERO (03/09). El viejo deberia revocarse en https://id.atlassian.com/manage-profile/security/api-tokens si aun no se hizo.

---

## OBJETIVO GENERAL
Convertir el proyecto en una "suite" con flujos por comando:
- `make-tkt <epica>` -> analisis + DER + SQL + creacion de TC en Jira (skill ya creado).
- `make-code-review <tkt>` -> a futuro, sin definir aun.
Y sumar MCP de Jira + Bitbucket para NO depender de descargar US ni clonar repos.

## HECHO EN ESTA SESION

### Fase 0 - Limpieza (COMPLETA)
- 40 temporales (temp_* raiz + _tmp_* scripts) movidos a `.tmp/legacy-temp/` (recuperables).
- `scripts/__pycache__` eliminado.
- `.gitignore` creado (ignora .tmp/, temporales, __pycache__, credenciales-jira.json).
- No hay git inicializado en la raiz (sin exposicion de credenciales).

### Skill make-tkt (CREADO - borrador a revisar)
- `.kiro/skills/make-tkt/SKILL.md` - captura el flujo de tareas constructivas (3 fases).
- Pendiente: revisarlo y, cuando el MCP de Jira funcione, actualizar el paso de "extraer US con extract_single.ps1" por "leer la epica por MCP de Jira".

### MCP configurado en dms-dev.json (LISTO, FALTA TOKEN + REINICIO)
### MCP - Esquema SIN secretos (REESTRUCTURADO 03/09, config global + env vars)
Se saco el bloque mcpServers hardcodeado del dms-dev.json (tenia tokens en texto plano).
Ahora la config MCP vive en el archivo GLOBAL de Kiro y usa referencias a env vars:
- `~/.kiro/settings/mcp.json` (global, por dev, NO versionado) con:
  - `jira` -> npx @aashari/mcp-server-atlassian-jira. env: ATLASSIAN_SITE_NAME=devactiva, ATLASSIAN_USER_EMAIL=${ATLASSIAN_USER_EMAIL}, ATLASSIAN_API_TOKEN=${ATLASSIAN_API_TOKEN}
  - `bitbucket` -> npx @aashari/mcp-server-atlassian-bitbucket. env: ATLASSIAN_USER_EMAIL=${ATLASSIAN_USER_EMAIL}, ATLASSIAN_API_TOKEN=${BITBUCKET_API_TOKEN} (mapea el token de BB a la env interna del server), BITBUCKET_DEFAULT_WORKSPACE=fordar
- `.kiro/settings/mcp.json.example` (repo, versionable, placeholders ${VAR}) para que cada dev lo copie.
- `.kiro/SETUP-MCP-CREDENCIALES.md` (repo) -> guia paso a paso: generar 2 tokens (Jira y Bitbucket por separado, Atlassian no permite scopes mixtos), setx de 3 env vars, aprobar "Mcp Approved Env Vars", reiniciar, test.
- dms-dev.json quedo SIN mcpServers (versionable, sin secretos). Conserva `skill://.kiro/skills/**/SKILL.md` en resources.
- CORRECCION 03/09 15:28: se REVIRTIO parcialmente esto -> el bloque mcpServers VOLVIO al agente dms-dev.json (con $VAR, sin secretos) porque con --agent dms-dev la CLI NO levantaba los servers del mcp.json global (/mcp daba 0). El global tambien quedo con $VAR. Ver bloque "RETOMAR AQUI" arriba.
- .gitignore actualizado: ignora mcp.json, .env, .env.* ; permite mcp.json.example y .env.example.
- Dos tokens SEPARADOS (Atlassian no deja Jira+Bitbucket en un mismo token con scopes):
  - Jira: read:jira-work, write:jira-work, read:jira-user -> env ATLASSIAN_API_TOKEN
  - Bitbucket: read:repository/read:workspace/read:pullrequest/write:pullrequest :bitbucket -> env BITBUCKET_API_TOKEN
- Runtimes verificados: node/npx OK, python OK, docker OK (uvx NO, no hace falta).

### CLAVE APRENDIDA (bug #5988 + doc oficial)
kiro-cli SI interpola ${VAR} en mcp.json PERO solo si la env var esta APROBADA en el setting "Mcp Approved Env Vars". Sin aprobar -> deja el literal y falla auth. Por eso antes parecia "no interpolar" y se termino hardcodeando. Ahora se usa ${VAR} + aprobacion.

### TESTS de MCP (03/09)
- Jira LECTURA: OK (leido DMSDELIVER-1807 "Aplicar Comprobantes" Epic + US hijas 1808 En curso / 1809 Blocked via JQL parent=1807).
- Bitbucket: FALLO 401 "API Token provided has no Bitbucket scopes" con el token viejo (era token simple sin scopes de BB). Manuel regenero token Bitbucket con los 4 scopes -> PENDIENTE re-test tras setear BITBUCKET_API_TOKEN + reiniciar.
- Jira ESCRITURA: PENDIENTE test (comentar en tkt de prueba).

### SEGURIDAD - ACCION PENDIENTE
El token de Jira que estaba hardcodeado en dms-dev.json quedo EXPUESTO en texto plano (aunque no hay git aun). RECOMENDADO: revocar/regenerar ese token de Jira en https://id.atlassian.com/manage-profile/security/api-tokens y setearlo por env var.

## PENDIENTE PARA RETOMAR (en orden)

### 1. Setear env vars + aprobar + reiniciar (LADO USUARIO) -- [DONE 03/09]
Superado por el PLAN C (agente global con mcpServers hardcodeado). Las env vars (setx) siguen utiles para scripts .ps1 directos, pero el MCP ya NO depende de ellas.

### 2. Re-test del MCP -- [DONE 03/09 17:39]
Jira auth/lectura/escritura/delete + Bitbucket auth/lectura de codigo: TODOS OK (ver tabla arriba). Solo queda validar ADJUNTOS por MCP (no bloqueante, hipotesis: siguen por Upload-FileToJira).

### 3. Simplificaciones (PROXIMO FOCO) -- MCP ya funciona
- make-tkt: leer US directo de Jira por MCP (sin extract_single.ps1 ni carpeta US-INPUT).
- Mapeo de servicios: leer repos de fordar por MCP (sin clonar en repos/).
- Sacar del working dir local: `repos/` y `erd-documents/` (ambos son bitbucket.org/fordar/*).
  Backup previo. Actualizar steering proyecto-dms.md y skill make-tkt.
- Evaluar reemplazar jira-utils.ps1 por llamadas MCP (create/update/link/comment).
  OJO: generate_ddp.py (genera .docx local) NO se reemplaza. Adjuntos: validar si MCP soporta multipart o si siguen por Upload-FileToJira.

### 4. Reestructuracion de carpetas (EN PAUSA)
- Se decidio hacerla DESPUES del MCP (si sale repos/ y erd-documents/, simplifica todo).
- Propuesta previa: CONTEXTO_TECNICO->knowledge/, scripts->tools/, OUTPUT+US-INPUT->work/<tkt>/{input,output}, etc.
- Riesgo: rutas hardcodeadas en dms-dev.json, steering, generate_ddp.py, jira-utils.ps1 (solo lee credenciales-jira.json de la raiz).
- Recomendacion: inicializar git ANTES del renombrado grande (para revertir).

### 5. make-code-review (SIN DEFINIR)
- Depende del MCP de Bitbucket (traer diff/PR). Se diseña mas adelante.

## DATOS UTILES
- Epic COMPRAS = DEV-4349. Ultima TC creada: DEV-4579 (Aplicar Saldos Proveedores) + DEV-4580/4581/4582 + DevOps DEV-4577/4578.
- Jira: proyecto DEV, site devactiva. Assignee manuel.contrera (712020:3ad9d631-5ff4-4a71-8d9c-2077331377f7).
- Bitbucket workspace: fordar. Repos y erd-documents cuelgan de bitbucket.org/fordar/.
- Servers MCP elegidos: @aashari/mcp-server-atlassian-jira (5 tools jira_get/post/put/patch/delete) y
  @aashari/mcp-server-atlassian-bitbucket (6 tools bb_get/post/put/patch/delete/clone). Ambos npx, Cloud only, token Atlassian.
- Plan MCP detallado tambien en .kiro/TODO-MCP-BITBUCKET.md
