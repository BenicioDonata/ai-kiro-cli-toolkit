---
name: review-us
description: Re-revision / ampliacion de una epica DMSDELIVER que YA tiene analisis y Tarea Constructiva creados. Detecta el DELTA (US que recien pasaron a Ready To Develop, meets nuevas, comentarios/definiciones nuevas) y lo baja AMPLIANDO los artefactos existentes (TC/subtareas/SQL) en vez de crear todo de cero. Usar cuando el usuario diga "review-us XXXX" (XXXX = numero de epica DMSDELIVER) sobre una epica ya trabajada, tipicamente cuando llega una nueva tanda de refinamiento (meet -B/-C) o US que antes no estaban en RTD. Dominio DMS Delivery.
---

# Skill: review-us (re-revision / ampliacion de una epica ya bajada)

Invocacion: "review-us XXXX" donde XXXX es el numero de la epica funcional (`DMSDELIVER-XXXX`).

Es el comando para el caso NO cubierto por el flujo lineal (analyze-us -> design-db -> generate-sql -> create-task):
una epica que YA fue analizada y bajada a una Tarea Constructiva, y a la que **llega algo nuevo** que hay que
incorporar SIN rehacer lo ya hecho. Casos tipicos:
- Una **nueva tanda de refinamiento** (una meet nueva, ej. `MEET-DMSDELIVER-XXXX-B.docx`) sobre US que antes estaban fuera de alcance.
- **US que recien pasaron a `Ready To Develop`** (antes estaban en `To Be Approved`/backlog y quedaron fuera).
- **Comentarios/definiciones nuevas del funcional** en US ya bajadas que pueden impactar lo construido.

Principio: **detectar el DELTA y AMPLIAR** (editar subtareas/SQL no ejecutados, agregar subtareas/links/comentarios),
no regenerar. La fuente de verdad de "que revisar" es **Jira** (estado de las US), NO el nombre de las meets.

## Diferencia con analyze-us
- `analyze-us` = primer analisis de una epica (o re-analisis de la MISMA con respuestas del funcional). Apunta a crear una TC nueva.
- `review-us` = la epica YA tiene ANALISIS + TC. Se busca el delta y se INYECTA en lo existente.
- Si al invocar `review-us` NO existe analisis/TC previa de la epica -> avisar y redirigir a `analyze-us` (no es el comando correcto).

## Precondiciones
- Existe `erd-documents/DMSDELIVER-XXXX*/ANALISIS-DMSDELIVER-XXXX*.md` (analisis previo) y/o una TC en Jira que implementa US de la epica.
  - Ubicar el OUTPUT previo: buscar carpetas `erd-documents/DMSDELIVER-XXXX*` (puede tener sufijo, ej. `-A`).
  - Ubicar la TC: por los links `implements` de las US de la epica (una US ya bajada tiene link Polaris "is implemented by" hacia la TC DEV-XXXX), o preguntando al TL cual es la TC.
- Repo `erd-documents` disponible en el workspace (mismo check que analyze-us). Si falta, frenar.

## CONVENCION DE MEETS MULTI-TANDA (regla robusta - leer TODAS por patron)
El nombre de la meet es SOLO una etiqueta para agrupar/ordenar; **no carga logica oculta**. El skill NO infiere
cuantas tandas "deberian" existir ni asume huecos por la letra.
- **Patron de deteccion:** leer TODAS las transcripciones que matcheen `transcripciones-meets/MEET-DMSDELIVER-XXXX*.doc(x)`
  (con o sin sufijo). Ej: `MEET-DMSDELIVER-1815.docx`, `MEET-DMSDELIVER-1815-A.docx`, `MEET-DMSDELIVER-1815-B.docx`,
  `MEET-DMSDELIVER-1815-2026-09-08.docx` -> todas se leen.
  - **OJO (verificado):** listar la carpeta con `read` (mode Directory), NO con `glob`. La tool `glob` respeta
    `.gitignore` y esa carpeta suele ignorar los `.doc(x)`, con lo que `glob` devuelve vacio aunque las meets existan.
- **El sufijo es libre y descriptivo** (letra `-A/-B/-C`, fecha, o US cubiertas). Sirve para no pisar la meet anterior y para trazar; NO para que el skill deduzca alcance.
- **Que US se refinaron NO sale de la meet, sale de Jira** (ver "Deteccion del delta"). La meet aporta el PORQUE/alcance/casos borde de esas US.
- **Registrar explicitamente** en el analisis de esta tanda QUE meets se leyeron (lista de archivos) para que quede trazado en texto.
- Si NO hay ninguna meet nueva, seguir igual: el delta puede venir solo de cambios de estado/comentarios en Jira (avisar que no se hallaron meets nuevas).
- Extraccion del .doc/.docx: mismo mecanismo que analyze-us (es HTML exportado o Word; se lee el texto).

## Proceso
1. **Cargar el estado previo:** leer el/los `ANALISIS-DMSDELIVER-XXXX*.md` previos (que US ya estan bajadas, que modelo se diseño, que consultas quedaron, que TC/subtareas/DevOps se crearon). Es la linea base contra la que se compara el delta.
2. **Releer Jira (fuente de verdad del delta):** `jira_get` de la epica + US hijas (jql `parent=DMSDELIVER-XXXX` o issuelinks Polaris). Para cada US obtener estado, descripcion (ADF), tabla de campos, criterios y comentarios.
3. **Detectar el DELTA** (que hay de nuevo respecto al analisis previo):
   - **US nuevas en alcance:** US que ahora estan en `Ready To Develop` y NO figuran como bajadas en el analisis previo (estaban `To Be Approved`/backlog). Estas son las que se incorporan.
   - **Meets nuevas:** transcripciones que matchean el patron y no estaban registradas en el analisis previo (ver convencion arriba).
   - **Comentarios/definiciones nuevas:** comentarios del funcional (posteriores al analisis previo) en US YA bajadas, que puedan cambiar logica/calculo/editabilidad de lo construido. Registrarlos aunque no se actue: pueden requerir revisar subtareas ya creadas.
   - **REGLA DE ALCANCE POR ESTADO:** solo se incorporan US en `Ready To Develop`. Las que sigan fuera de RTD se listan como pendientes y se retoman en una futura review.
4. **Analizar el delta como lider tecnico + criterio contable**, TRIANGULANDO contra lo existente: US nuevas (verdad) + meets nuevas (porque) + **el modelo/DER/SQL ya diseñado en la tanda previa** (que se REUTILIZA, que se AGREGA, que CAMBIA). Mapear por MCP (bb_get) solo los repos/tablas que el delta toque y que no esten ya mapeados.
5. **Determinar el impacto del delta:**
   - **Solo logica/flujo** (sin cambios de modelo): lo mas comun en ampliaciones (nuevas formas de disparar la misma operacion). -> subtareas L1/L4 nuevas, sin tablas.
   - **Cambio de modelo** (campo/tabla/FK nuevos): evaluar si es tabla nueva (DER+DDL+DevOps) o ALTER/campo sobre lo existente.
   - **Comandos:** NO crear comandos nuevos si el delta reutiliza operaciones ya definidas (ej. otra forma de emitir = mismo `create`). Solo crear si el delta trae una operacion/permiso que ninguna US previa respalda (regla: no inventar comandos sin US).
   - **DevOps:** normalmente NO se crean nuevos (repos ya pedidos; scripts ya existentes). Ver gate de DevOps abajo.
6. **GATE HUMANO 1 - Destino (TC nueva vs ampliar TC existente):** decision de gestion del TL. Presentar la recomendacion y ESPERAR:
   - **Ampliar la TC existente** (recomendado si la TC sigue en to do/en curso y el delta es continuacion del mismo trabajo): se agregan subtareas a la TC existente + links `implements` a las US nuevas.
   - **TC nueva** (linkeada a la misma Epic de DEV, `implements` a las US nuevas): si se prefiere separar el seguimiento.
7. **GATE HUMANO 2 - Estado del DevOps de scripts (solo si el delta cambia el modelo/SQL):** preguntar/verificar si el DevOps de scripts de la tanda previa YA se ejecuto en STAGE/PROD:
   - **Pendiente (no ejecutado):** SUMAR el cambio al SQL existente (editar el `.sql` de la tanda previa + el SQL embebido de la subtarea L1 correspondiente + re-adjuntar el `.sql` al DevOps de scripts). NO se crea DevOps ni ALTER nuevo.
   - **Ya ejecutado:** el cambio va como **ALTER nuevo** en una subtarea de la ampliacion (el dev lo lleva; sin DevOps si es ALTER sobre tabla existente).
   - Verificar el estado real del ticket DevOps por `jira_get` antes de decidir.
8. **Validar SQL (si hubo cambio de DDL):** re-validar el `.sql` afectado contra Postgres en Docker (`scripts/validate_sql.py`) antes de tocar Jira. Si Docker no esta arriba, pedirlo; si no es posible, avanzar con revision estatica avisando y dejar nota de "validar en Docker antes de ejecutar el DevOps".
9. **Aplicar sobre artefactos existentes (escritura en Jira - equivalente a create-task pero AMPLIANDO):**
   - Editar subtareas ya creadas y NO ejecutadas (ej. SQL embebido de la L1) via PUT con payload ADF por JSON (patron verificado: no here-strings; volcar resultado a `_res.txt`).
   - Re-adjuntar `.sql`/DDP corregidos al DevOps existente (`Upload-FileToJira`; borrar el adjunto viejo por su id via DELETE de la API de Jira).
   - Crear las subtareas NUEVAS del delta (L1/L4/...) colgando de la TC destino, con label `kiro_tasks` y assignee manuel.contrera. Numerar con el siguiente indice libre (ej. L1e/L4b) para no colisionar con las existentes.
   - Crear links `implements` desde la TC hacia las US nuevas (direccion: inwardIssue=TC, outwardIssue=US; VERIFICAR luego que quede "implements -> US").
   - Registrar en Jira las consultas funcionales del delta (comentario en la US) y los criterios asumidos.
10. **Registrar pendientes que impacten lo YA bajado:** si aparecieron comentarios/definiciones que pueden cambiar logica/calculo de subtareas ya creadas, dejar/actualizar `PENDIENTES-VALIDACION-CLIENTE-DMSDELIVER-XXXX.md` con: US, que esta abierto, que parte impacta si cambia, supuesto adoptado. Esto NO frena; es memoria para revisar al llegar la definicion.

## Output (en erd-documents del workspace, junto al analisis previo)
- `ANALISIS-DMSDELIVER-XXXX-<sufijo>.md` de ESTA tanda (no pisar el previo). Debe incluir:
  - **Meets leidas** (lista de archivos que matchearon el patron).
  - **Delta detectado:** US nuevas en RTD incorporadas; comentarios/definiciones nuevas; que quedo fuera (y por que estado).
  - **Impacto:** reutiliza / agrega / cambia (modelo, logica, comandos, DevOps). Si hay cambio de modelo, el detalle del campo/tabla + donde se aplico (SQL de la tanda previa vs ALTER nuevo).
  - **Decisiones del TL:** destino (TC nueva vs ampliar) + estado DevOps (sumar a SQL vs ALTER).
  - **Subtareas creadas/editadas** (keys) y links `implements` nuevos.
  - **Consultas funcionales pendientes** del delta (si hay) -> `CONSULTAS-FUNCIONALES-*` o el `PENDIENTES-VALIDACION-CLIENTE-*`.
- Actualizar `PENDIENTES-VALIDACION-CLIENTE-DMSDELIVER-XXXX.md` si aplica.

## Cierre (punto de control)
- Analizar el delta COMPLETO antes de escribir en Jira (no cortar a mitad; juntar consultas/puntos tecnicos y presentarlos al final, bloqueantes primero) - misma regla que analyze-us.
- Los GATES 1 (destino) y 2 (estado DevOps) son PARADAS HUMANAS: no escribir en Jira hasta tenerlos definidos.
- Al terminar, presentar resumen: que se detecto, que se amplio (subtareas/SQL/links), consultas pendientes, y que quedo fuera (US aun no RTD, definiciones del cliente pendientes).

## Reglas de negocio (heredadas, aplican igual)
- Solo US en `Ready To Develop` entran. code VARCHAR(50) aunque la US diga numerico. Borrado logico manda (dms_=deleted_flag, acm_awr_=deleted, rel_ fisico).
- BAAS+tabla juntos; cabecera-detalle en un solo BAAS. Selector nombrado = tabla tecnica (salvo flag binario). Carga automatica derivada = no se persiste (JOIN runtime).
- DevOps solo si CREATE TABLE nuevas (scripts) o repos nuevos (repos). ALTER/INSERT/SP existente = sin DevOps. NO crear comandos que ninguna US respalde.
- Label `kiro_tasks` en TODO lo creado. Descripciones ADF grandes = payload JSON + PUT/POST minimo, resultado a `_res.txt`. Encoding: sin unicode (usar `->`), sin acentos en valores de DB.
