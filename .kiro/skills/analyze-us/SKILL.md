---
name: analyze-us
description: Paso 1 del flujo de Tarea Constructiva. Analiza las US de una epica DMSDELIVER como lider tecnico senior + criterio contable y genera el archivo de analisis. Usar cuando el usuario diga "analyze-us XXXX" (XXXX = numero de epica DMSDELIVER). Es el punto de control: se valida que el analisis cierre antes de seguir con design-db. Dominio DMS Delivery.
---

# Skill: analyze-us (paso 1 - Analisis)

Invocacion: "analyze-us XXXX" donde XXXX es el numero de la epica funcional (se resuelve a `DMSDELIVER-XXXX`).
Es el PRIMER comando de la cadena: analyze-us -> design-db -> generate-sql -> create-task.
NO crea nada en Jira ni genera DER/SQL. Solo lee, analiza y deja el analisis escrito para revision.

## Precondicion
- Ninguna de pasos previos (es el primer paso). Solo se necesita el numero de epica.
- Verificar que la epica `DMSDELIVER-XXXX` existe en Jira (jira_get). Si no existe o no tiene US, avisar y frenar.
- **Check del entorno de OUTPUT**: verificar que el repo `erd-documents` este disponible en el workspace donde corre la tool (buscar la carpeta `erd-documents/` en la raiz del workspace). Si NO esta, avisar al usuario: "No encuentro el repo erd-documents en el workspace. Clonalo/abrilo antes de continuar (ahi se escribe el OUTPUT)." y frenar (o preguntar donde escribir).

## Herramientas
- **Lectura US**: MCP Jira (jira_get). NO usar extract_single (fallback historico).
- **Mapeo de repos/DERs existentes**: MCP Bitbucket (bb_get /repositories/fordar/<repo> y /repositories/fordar/erd-documents). **OJO: el repo erd-documents usa la rama `develop`** (no master/main) -> leer los DERs por `bb_get /repositories/fordar/erd-documents/src/develop/<DOMINIO>/...`.
- Contexto estable ya cargado por el agente: standards de dominio de datos, config TC, mapa de servicios (.kiro/steering).

## Re-analisis (si ya existe un ANALISIS de esta epica)
Si el usuario pide RE-ANALIZAR una epica que ya tiene `ANALISIS-DMSDELIVER-XXXX.md`:
- **Volver a leer las US en Jira** por MCP (pueden haber cambiado desde el analisis previo).
- **Volver a mirar el directorio `transcripciones-meets/`** por si ahora esta la `MEET-DMSDELIVER-XXXX.doc(x)` que antes no estaba (o una version nueva).
- Si hay un `CONSULTAS-FUNCIONALES-*` con respuestas del funcional cargadas, incorporarlas.
- Regenerar/actualizar el ANALISIS con lo que cambie (campos, FK, alcance, tipo de epica, consultas).
- Volver a presentar (mismo cierre/checkpoint).

## Proceso
1. Leer la epica: `jira_get /rest/api/3/issue/DMSDELIVER-XXXX` (summary, description, status).
2. Leer las US hijas (intentar de las DOS maneras):
   - **Primero** `jira_get /rest/api/3/search/jql` con jql `parent=DMSDELIVER-XXXX`.
   - **Si no trae hijas**, leer los `issuelinks` de la epica (`jira_get /rest/api/3/issue/DMSDELIVER-XXXX?fields=issuelinks`) y seguir los links Polaris (`is implemented by` / `implements`) para obtener las US.
   - Para cada US: descripcion (ADF), tabla de campos, criterios de aceptacion y adjuntos (fields.attachment[].filename + .content URL - solo registrar, NO descargar aca).
   - **REGLA DE ALCANCE POR ESTADO**: SOLO se analizan/incluyen en la TC las US en estado **`Ready To Develop`**. Las US en otros estados (ej. `To Be Approved`, `Abierta`, backlog) NO se analizan ni se bajan a TC -> se listan en el analisis como "fuera de alcance (estado != Ready To Develop)" y se retoman cuando pasen a Ready To Develop. Esto evita construir sobre US aun no refinadas/aprobadas.
3. **MEET de refinamiento (directorio de transcripciones)**: mirar el directorio `transcripciones-meets/` (en la raiz del toolkit/workspace) buscando el archivo `MEET-DMSDELIVER-XXXX.doc` o `MEET-DMSDELIVER-XXXX.docx` (misma epica).
   - **Si existe**: leerlo/extraerlo y sumarlo como contexto de refinamiento (el porque, alcance, casos borde, aclaraciones de como se cargan los campos). Es un `.doc`/`.docx` (HTML exportado o Word).
   - **Si NO existe**: continuar el analisis SIN meet (NO frenar), y AVISAR al usuario: "No encontre transcripcion de meet en `transcripciones-meets/MEET-DMSDELIVER-XXXX.doc(x)`. Si hay una, dejala ahi y pedime un re-analisis; si no, sigo solo con las US."
   - Tambien considerar meets adjuntas a la epica/US en Jira si las hubiera (fuente secundaria).
4. Analizar como lider tecnico senior + criterio contable. Triangular: US (fuente de verdad del modelo) + MEET (porque/alcance) + DER existentes (bb_get erd-documents) + repos/MAPA_SERVICIOS.
5. Mapear servicios existentes por MCP (bb_get): Model (campos/FK/JOINs/views _vw), CommandConstant (permisos existentes), Routes (endpoints), Actions. Rama: master > stage > develop.
   - **MAPEO ACUMULATIVO (conocimiento persistente)**: si en este analisis se mapea un repo/servicio que NO esta en `.kiro/steering/mapa-servicios.md`, o un DER existente que no estaba registrado, AGREGAR/ACTUALIZAR su entrada. Separar indice de detalle para no inflar el auto-cargado: (a) la FILA COMPACTA (BAAS/MFE, tabla principal, funcion) va en `mapa-servicios.md` (INDICE, se auto-carga); (b) las RELACIONES service-to-service (quien consume a quien y para que) van en `mapa-servicios-relaciones.md` (REFERENCIA, NO se auto-carga - leerlo/editarlo con la tool `read`/`write` bajo demanda). El detalle profundo (paths exactos de Model/Action, campos) queda en el ANALISIS de la epica, no en el mapa. Mantener el formato conciso para que el indice escale sin inflar el contexto. Si el servicio ya estaba pero cambio, actualizar la fila.
6. Leer las tablas de campos de las US (reglas del modelo):
   - Obligatorio=Si -> NOT NULL.
   - Selector con valores -> FK a tabla tecnica acm_awr_ (NUNCA VARCHAR con CHECK). Excepcion: 2 valores binarios -> flag NUMERIC(1).
   - Carga Automatica derivada de otro campo -> NO se guarda (se obtiene por JOIN en runtime).
   - Es fuente externa=Si -> FK a esa tabla.
7. Detectar validaciones de unicidad en los C.A. -> se traduciran a UNIQUE INDEX.
8. Detectar procesos automaticos "al confirmar" -> logica interna del BAAS (documentar para la L1).
9. Marcar discrepancias contable vs US/MEET (sin frenar): dejar nota en el analisis y, si es grande, un PENDIENTE-VALIDACION-*.md.
10. Identificar dependencias/bloqueos externos (tablas/servicios que aun no existen) -> nota MAPEO-BLOQUEO-*.md.
11. **Determinar el TIPO DE EPICA** (define que haran design-db y generate-sql). Clasificar en una o varias de:
    - `tablas-nuevas` -> hay CREATE TABLE (habra DER + DDL + DevOps repos/scripts).
    - `alter` -> solo ALTER sobre tablas existentes (DER solo si el ALTER agrega FK a tabla externa; sin DevOps).
    - `reporte-funcion` -> informe contable, funcion SQL fn_* sin tablas (NO hay DER; DevOps repos si, scripts no).
    - `mixto` -> combinacion (ej. tablas nuevas + ALTER + precarga).
    Dejar esta clasificacion EXPLICITA al inicio del ANALISIS (design-db y generate-sql la leen para decidir si generan DER, DDL o funcion).
12. **Esbozar los comandos/permisos** del/los MFE (object_name = nombre del mfe sin "mfe-" con "_" + accion: read/find/create/update/delete + especiales de la US). No es el archivo final (eso lo cierra generate-sql en analisis-comandos.txt), pero SI dejar el esbozo en el ANALISIS para que quede definido de entrada.
13. **Detectar CONSULTAS FUNCIONALES (dudas para el funcional)**. Durante el analisis, marcar toda duda que NO se pueda resolver con las fuentes disponibles (US + MEET + DER + repos) y que necesite decision del funcional. Tipicamente:
    - Ambiguedad en un campo (obligatorio/opcional, tipo, de donde sale el dato, si es selector y que valores).
    - Regla de negocio o validacion no especificada (que pasa en un caso borde, que se hace ante duplicados, etc).
    - Contradiccion entre US y MEET, o entre dos US, o discrepancia contable que cambia el alcance (no la discrepancia menor que se implementa y se marca -> esa va en PENDIENTE-VALIDACION; la CONSULTA es cuando NO se puede avanzar sin la respuesta).
    - Alcance dudoso (si algo entra o no en esta epica).
    - Dependencia externa que no se sabe si estara lista.
    Cada consulta debe redactarse CLARA y AUTOCONTENIDA para mandarsela al funcional: enunciado de la duda + contexto (US/criterio de aceptacion que la origina) + por que bloquea/afecta + opciones/recomendacion tecnica si la hay. Numerarlas. Clasificar cada una como **BLOQUEANTE** (sin la respuesta no se puede disenar el DER/SQL correctamente) o **NO BLOQUEANTE** (se puede avanzar con un supuesto explicito, a confirmar despues).
14. **Detectar PUNTOS TECNICOS A DEFINIR (consultar con el TL, NO decidir solo)**. Distinto de la consulta funcional (esa va al funcional): un punto tecnico es una decision de IMPLEMENTACION que NO esta resuelta por las US/MEET ni por los estandares/ejemplos, y que hay que DEFINIR antes de bajar a ticket. Tipicamente:
    - Nombre de una tabla/servicio/columna cuando hay ambiguedad o varias opciones validas.
    - Si separar en 2 BAAS o unificar cabecera-detalle en uno (cuando el patron no es obvio).
    - Modelado dudoso tecnicamente (una tabla vs varias, rel_ vs FK directa, JSON vs columnas).
    - Un indice/FK/constraint opcional que agregaria pero la US no pide explicitamente.
    - Nombre del menu-component, agrupador de menu, o categoria cuando no esta claro.
    - Cualquier eleccion tecnica con impacto en el DER/subtareas donde haya mas de un camino razonable.
    **REGLA: si hay un punto tecnico a definir, NO decidirlo unilateralmente ni bajarlo a TC con la decision tomada. CONSULTAR con el TL primero**, presentando el punto claro + las opciones + la recomendacion tecnica. Registrarlos en el ANALISIS (seccion "Puntos tecnicos a definir") y listarlos en el cierre. Recien tras la definicion del TL se baja a ticket.

## Output (se escribe en el repo erd-documents del workspace)
Crear la carpeta `erd-documents/DMSDELIVER-XXXX/` si no existe, y escribir:
- `ANALISIS-DMSDELIVER-XXXX.md` con:
  - **TIPO DE EPICA** al inicio (tablas-nuevas / alter / reporte-funcion / mixto) - lo leen design-db y generate-sql.
  - Resumen de la epica y lista de US con su alcance.
  - Tablas nuevas/modificadas propuestas (campos, tipos, FK, UQ).
  - Servicios BAAS/MFE involucrados (nuevos y a modificar, con paths del mapeo de repos).
  - Esbozo de comandos/permisos (object_name.accion).
  - DevOps necesarios (repos si/no, scripts si/no y por que).
  - Discrepancias contables y bloqueos externos.
  - **Seccion "Puntos tecnicos a definir"** (si hay): decisiones de implementacion que hay que DEFINIR con el TL antes de bajar a TC, cada una con: el punto, las opciones, la recomendacion tecnica. NO decididas unilateralmente.
  - **Seccion "Consultas funcionales pendientes"**: resumen de las dudas para el funcional (si hay), indicando cuales son BLOQUEANTES. Referencia al archivo `CONSULTAS-FUNCIONALES-DMSDELIVER-XXXX.md`.
- `CONSULTAS-FUNCIONALES-DMSDELIVER-XXXX.md` (SOLO si hay dudas para el funcional): lista numerada, clara y autocontenida para mandarsela al funcional. Formato por consulta:
  ```
  ## Consulta N - [titulo corto]  [BLOQUEANTE | NO BLOQUEANTE]
  - US/origen: DMSDELIVER-YYYY (criterio/campo que la origina)
  - Duda: enunciado claro de que hay que resolver
  - Por que importa: que parte del modelo/DER/SQL depende de esto
  - Opciones / recomendacion tecnica: (si aplica)
  - Respuesta del funcional: (a completar cuando responda)
  ```
- `PENDIENTE-VALIDACION-*.md` y/o `MAPEO-BLOQUEO-*.md` si aplican.

## Cierre (punto de control)
**REGLA CLAVE: el analisis NO se corta a mitad.** Analizar TODO de punta a punta (todos los bloques/US en alcance) aunque surjan consultas BLOQUEANTES o puntos tecnicos en el camino: se registran y se SIGUE. Recien cuando el analisis esta COMPLETO se presenta el cierre. NUNCA frenar de a poco para avisar cada bloqueo.

Al terminar el analisis completo, presentar:
1. Resumen del analisis (TIPO DE EPICA + alcance + bloques + tablas/servicios + decisiones tecnicas resueltas + discrepancias).
2. **Listado de CONSULTAS FUNCIONALES ordenado por prioridad** (SIEMPRE al final, claro y ordenado):
   - Primero las **BLOQUEANTES** (numeradas, cada una con una linea de que resuelve y por que frena).
   - Luego las **NO BLOQUEANTES** (numeradas, con el supuesto que se adopta mientras tanto).
   - Si no hay, indicarlo ("sin consultas funcionales").
   - Referencia al archivo `CONSULTAS-FUNCIONALES-DMSDELIVER-XXXX.md`.
3. **Puntos tecnicos a definir con el TL** (si quedaron algunos sin resolver en el camino): listarlos con opciones + recomendacion. (Los puntos tecnicos se consultan con el TL, no se deciden solos, pero tampoco frenan el barrido completo: se juntan y se resuelven aca.)
4. **ESPERAR** la definicion del funcional (consultas) y del TL (puntos tecnicos). Con consultas BLOQUEANTES abiertas NO se avanza a design-db.
5. **Re-analisis con las definiciones**: cuando el usuario traiga las respuestas, volcarlas en `CONSULTAS-FUNCIONALES-*` (campo "Respuesta del funcional") y RE-ANALIZAR con lo que ya se tiene (relee US + meet + incorpora respuestas) para ver si CIERRA todo. Si esta OK (sin bloqueantes abiertas y alcance confirmado), se continua con el proximo comando (design-db).

## Reglas de negocio a aplicar en el analisis
- BAAS + tabla van juntos (misma L1 en la etapa de tareas). Cabecera-detalle (1:N) = un solo BAAS. code VARCHAR(50) aunque la US diga numerico.
- Borrado logico manda: dms_=deleted_flag, acm_awr_=deleted, solo rel_ admite fisico. Si la US pide fisico sobre dms_/acm_awr_, se hace logico y se marca discrepancia.
- DevOps: solo si hay CREATE TABLE nuevas (scripts) o repos nuevos (repos). ALTER/INSERT/SP existente = sin DevOps.
- Reportes contables = funcion SQL fn_* (sin tabla, sin DevOps scripts, si DevOps repos). Blocked by la TC de Asientos (DEV-4493).
- Nivel "Cuenta" contable = chart_of_account_is_leaf=1. Ajuste inflacion por asiento.
