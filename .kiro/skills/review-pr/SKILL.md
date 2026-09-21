---
name: review-pr
description: Code review de los Pull Requests de un repo DMS (BAAS / MFE / batch / SQL) del workspace fordar en Bitbucket. Se invoca desde un TICKET de desarrollo Jira DEV-XXXX (tipo Tarea o Subtask -> resuelve las ramas/PRs linkeados via dev-status API) o desde un PR directo. Los DMSDELIVER-XXXX (US funcionales) NO se usan para review de PR (no tienen ramas/PRs, solo se vinculan por implements). Revisa el DIFF contra las convenciones/arquitectura del proyecto (patron ADR, nomenclatura, borrado logico, selectores, estandar de datos, seguridad, DDP) y, si hay US/TC, contra sus criterios de aceptacion. Usar cuando el usuario diga "review-pr DEV-XXXX", "review-pr <repo> <id>" o "review-pr <url-del-PR>". Dominio DMS Delivery. NO es generativo (no crea TC ni tablas): es EVALUATIVO (produce un informe de review).
---

# Skill: review-pr (code review evaluativo)

Invocacion: "review-pr <DEV-XXXX>" (desde el ticket de desarrollo Tarea/Subtask, via canonica) o "review-pr <repo> <id-del-PR>" / "review-pr <url del PR>" (desde el PR directo). Los DMSDELIVER-XXXX (US) NO aplican: no tienen ramas/PRs.
No pertenece a la cadena generativa (analyze-us -> ... -> create-task). Es un flujo APARTE, EVALUATIVO:
lee el diff de los PR y lo contrasta contra las reglas del proyecto, emitiendo un informe de hallazgos.

## Diferencia con el flujo constructivo
- Los skills analyze-us/design-db/generate-sql/create-task PRODUCEN artefactos (analisis, DER, SQL, TC).
- `review-pr` NO produce artefactos de construccion: LEE codigo ya escrito y lo JUZGA contra el steering + la US.
- Comparte el contexto tecnico (mismo steering) y el MCP de Bitbucket, pero el rol es de REVISOR, no de constructor.

## Precondiciones
- MCP Bitbucket disponible (workspace `fordar`). El repo debe existir en fordar.
- Leer el checklist de review (NO auto-cargado): `read` sobre `.kiro/steering/checklist-code-review.md`.
  Ese archivo tiene las reglas evaluativas + la clasificacion de hallazgos + el formato del informe.
- El steering NUCLEO (proyecto-dms, config-TC, mapa-servicios) ya esta en contexto: es la base de las reglas.

## Proceso
1. **Resolver el/los PR a revisar.** Hay DOS puntos de entrada:

   **(A) Desde el TICKET (via canonica en DMS - la rama se crea desde el tkt de Jira).**
   El ticket para review de PR es SIEMPRE un `DEV-XXXX` (tipo Tarea o Subtask): son los que tienen rama/PR
   linkeados. Los `DMSDELIVER-XXXX` son US funcionales (solo se vinculan por link `implements`) y NO se pasan
   a review-pr: no tienen ramas/PRs propios. Si dan un DMSDELIVER, pedir el DEV-XXXX correspondiente.
   1. `jira_get /rest/api/3/issue/DEV-XXXX?fields=status,summary` -> obtener el **id numerico** del issue (campo `id`).
   2. `jira_get /rest/dev-status/latest/issue/detail?issueId=<id>&applicationType=bitbucket&dataType=branch` -> devuelve las **ramas linkeadas** + los **pullRequests** (con `source.branch`, `destination.branch`, `status`, `repositoryName`, `url`, `id`, `reviewers`).
   3. **Seleccionar los PR a revisar (regla confirmada):**
      - Revisar **TODOS los PR con `status: OPEN`** (un ticket puede tener varios: backend + frontend + batch a la vez).
      - **Ambiente por destino de rama:**
        - PR **`develop -> stage`** = pase a **STAGE** -> DDP esperado `DDP_STAGE_<nro>` (o `DDP_STAGE_PROD_<nro>`).
        - PR **`stage -> master`** = pase a **PROD/MASTER** -> DDP esperado `DDP_PROD_<nro>` / `DDP_MASTER_<nro>`.
      - Los PR **MERGED/DECLINED** NO se revisan (informativos). La rama de feature (nombre del ticket) -> develop suele venir ya MERGED; el PR que importa para el review/pase es el `develop->stage` (y luego `stage->master`).
      - `repositoryName` viene como `fordar/<repo>` -> extraer `<repo>` para los `bb_get`.

   **(B) Desde el PR directo.** Si dan `<repo> <id>` o una URL de PR: `bb_get /repositories/fordar/<repo>/pullrequests/<id>` (titulo, descripcion, source/destination.branch, state, autor).

   En ambos casos, para cada PR seleccionado seguir con los pasos 2-8.
2. **Traer el diff**: PRIMERO `bb_get /repositories/fordar/<repo>/pullrequests/<id>/diffstat` para ver los archivos tocados y su tamaño. Luego el `.../diff`.
   - **Diffs grandes / scaffolding:** si el diffstat muestra un PR enorme (scaffolding inicial de un repo, o muchos `new file`), NO traer el diff completo de una: filtrar. **EXCLUIR del analisis los archivos generados/dependencias:** `composer.lock`, `package-lock.json`, `vendor/`, `node_modules/`, assets minificados, autoload. Son ruido, no se revisan.
   - Si el PR es un **scaffolding inicial** (skeleton del MFE/BAAS: composer.json base, .env, README, bin/console, config framework), marcarlo como tal y revisar SOLO lo sustantivo del dominio (Actions/Services/Models/Repositories/Constant/Routes/Twig/JS propios), no el andamiaje del framework.
   - El review se ancla SOLO en lo que el diff cambia de codigo propio del dominio.
3. **Clasificar el tipo de cambio**: BAAS / MFE / batch / SQL / mixto (por los paths tocados: `src/Action`, `src/Domain`, `src/Constant`, `config/Routes.php`, `.sql`, Components/Twig del MFE, etc.).
4. **Contextualizar**:
   - **US/TC:** si se entro por ticket, ya se tiene (traer la US que la TC implementa via link `implements` para el review funcional). Si se entro por PR, buscar la referencia `DMSDELIVER-XXXX`/`DEV-XXXX` en titulo/descripcion/rama del PR y traerla con `jira_get`. Si no hay ninguna, review de convenciones/arquitectura solamente, y marcarlo.
   - Si el repo esta en `mapa-servicios.md`, releer su fila (funcion declarada) y sus relaciones service-to-service (`mapa-servicios-relaciones.md`, bajo demanda) para juzgar coherencia.
   - Si hace falta contexto de un archivo NO incluido en el diff (ej. el Model completo, el CommandConstant, la view `_vw`), traerlo por `bb_get /repositories/fordar/<repo>/src/<rama-origen>/<path>`.
5. **Aplicar el checklist** (`.kiro/steering/checklist-code-review.md`) seccion por seccion segun el tipo:
   - Transversal (A) siempre. B si toca BAAS. C si toca SQL/DDL. D si toca MFE. E (consistencia con el mapa) siempre que toque un servicio mapeado.
   - Cada hallazgo: `archivo:linea` del diff + regla que aplica + por que + como se corrige. Clasificar BLOQUEANTE / SUGERENCIA / NIT.
   - NO inventar reglas: si algo no lo respalda el steering ni una US, es a lo sumo SUGERENCIA/NIT.
6. **Validacion del DDP / deploy (EVALUATIVO - no altera el armado de TC):** esta validacion es del REVIEW; NO cambia las reglas de construccion de config-TC (cuando se crea un ticket DevOps de scripts sigue igual: solo tablas nuevas). Regla del review: siempre que el ticket/PR traiga `.sql` a ejecutar en un ambiente (CREATE/ALTER/funcion/SP/INSERT), verificar que exista el DDP con la nomenclatura del ambiente segun el destino de la rama (`develop->stage` = `DDP_STAGE_<nro>`; `stage->master` = `DDP_PROD_/DDP_MASTER_<nro>`), que TODOS los `.sql` adjuntos figuren en el DDP en el ORDEN de ejecucion, y que sean idempotentes (ver seccion "Validacion del DDP" del checklist). La existencia del DDP NO depende de que haya ticket DevOps. Si hay MCP de CloudBeaver disponible, verificar ademas si el/los script(s) YA se ejecutaron en STAGE (para no re-ejecutar / detectar drift).
   - **Descargar el DDP del ticket** (`Get-JiraAttachment` o Invoke-WebRequest sobre `/rest/api/3/attachment/content/<id>`), y extraer el texto del `.docx` (es un zip; leer `word/document.xml`) para ver la seccion "Tiene traducciones?" y "Tiene Scripts de base de datos?".
6b. **Validacion de traducciones (labels/codes) - si el PR agrega/usa keys de traduccion:** NO alcanza con mirar el `.json` del repo (es solo seed). Verificar en **iaas-translations** (ver seccion "Validacion de traducciones" del checklist). Pasos: (a) tomar el `code` del domain de la seccion "Tiene traducciones? (Nombre del Dominio)" del DDP; (b) por cada key nueva que el diff introduce (busca `->dominio('lbl_...')` en Actions), consultar `GET http://iaas-translations.<env>.devactiva.io/domains/<code>/keys/<key>` por shell (Invoke-RestMethod, volcar a `_archivo.txt` y leer); (c) **entorno segun destino del pase**: `develop->stage`/DDP_STAGE -> `.dev.`; `stage->master`/DDP_PROD|MASTER -> `.stage.`. Si la key devuelve `success:true` -> cargada (sin hallazgo). Si no existe y el Action la invoca -> BLOQUEANTE (el usuario veria el code crudo). Documentar en el informe que keys se verificaron, en que entorno y el resultado.
7. **Review funcional** (si hay US referenciada O si la SUBTASK tecnica trae criterios de aceptacion en su descripcion): por cada criterio relevante al diff, marcar cubierto / no cubierto / parcial, con nota. **IMPORTANTE (VERIFICADO 17/09):** las subtasks tecnicas `DEV-XXXX` normalmente traen sus PROPIOS criterios de aceptacion en la `description` (secciones "Criterios de aceptacion", "Nota tecnica", US-XXXX con su detalle) -> traer la description con `jira_get` y validar el diff contra ESOS criterios, no solo contra la US DMSDELIVER linkeada. La description de la subtask suele tener notas tecnicas de riesgo (ej. DEV-4554: "no pisar ovalo_plan_available_flag a 0") que son criterio de review directo. No exigir criterios de OTRAS US fuera del alcance del PR.
6c. **Cadena de dependencias del DDP:** revisar la seccion "¿Depende de otros Tickets?" del DDP. Si referencia otro DEV-XXXX, seguir la CADENA (ese tkt puede depender de otro en su propio DDP) y evaluar el estado de cada prerrequisito (orden: CODE REVIEW -> RTD QA -> IN QA -> PRE-RTD). Si el prerrequisito esta igual o mas avanzado -> continuar el CR. Si es bloqueante y esta menos avanzado -> NO hacer el CR: dejar comentario de coordinacion en Jira (no en el PR) avisando que necesita avanzar primero. Ver seccion "Dependencia entre tickets declarada en el DDP" del checklist.
8. **Armar el informe** con el formato del checklist (bloqueantes / sugerencias / nits / review funcional / veredicto). Si se reviso mas de un PR (ticket con varios OPEN), un informe por PR + un resumen consolidado del ticket.

## GATE HUMANO (parada obligatoria antes de escribir en Bitbucket)
- Por DEFECTO, `review-pr` **NO escribe en Bitbucket**: entrega el informe para que el TL lo lea (equivalente a los 3 primeros pasos del flujo constructivo que no tocan Jira).
- Publicar comentarios en el PR (`bb_post .../comments`), aprobar (`.../approve`) o pedir cambios (`.../request-changes`) es una accion SEPARADA que se hace **solo si el TL lo confirma explicitamente** tras leer el informe. Presentar el informe y ESPERAR el OK.
- Al publicar (si se confirma): comentarios anclados por archivo/linea cuando el hallazgo lo permita; o un comentario general con el informe. Encoding sin unicode (usar `->`, no flechas).
- **CUANDO comentar en el PR (VERIFICADO 17/09):** solo se agrega comentario en el PR cuando el PR **NO esta para aprobar** (veredicto CAMBIOS REQUERIDOS). Si el veredicto es APROBAR o APROBAR CON SUGERENCIAS (sugerencias NO bloqueantes) -> **NO se comenta el PR**; se aprueba (tras OK del TL) y el detalle queda solo en el informe del chat.
- **DOS comentarios cuando NO se puede aprobar (VERIFICADO 17/09):** cuando el veredicto es CAMBIOS REQUERIDOS, dejar **dos** comentarios en el PR: (1) **POSITIVO** -> lo que esta bien / se cumple (criterios cubiertos, buenas resoluciones); (2) **NEGATIVO/BLOQUEANTE** -> lo que impide aprobar y como corregirlo. Cada uno <= 500 caracteres.
- **LARGO del comentario en el PR:** maximo **500 caracteres** cada uno. Sintetico y accionable; el detalle largo queda en el informe del chat.
- **Impacto cross-service (tener SIEMPRE presente al evaluar un bloqueante):** verificar que el cambio NO rompa/impacte de forma directa a OTRO servicio que consuma lo modificado (un falso positivo que funciona en este repo pero rompe un consumidor). Ante un cambio de contrato (campo/endpoint/subcode/columna/`_vw`), rastrear quien lo consume (mapa-servicios + `grep` en repos) antes de aprobar.

## Estados del PR y acciones permitidas (patron verificado en Pilot, adaptado a fordar)
| Estado del PR | Se revisa? | Se comenta / aprueba? |
|---------------|-----------|-----------------------|
| OPEN | Si | Si (tras OK del TL) |
| MERGED | Solo informativo | No (ya integrado) |
| DECLINED | No | No |

## Casuisticas de cierre sin PR reviewable (VERIFICADO 17/09 - tickets tipo Error/bug)
Cuando el ticket DEV-XXXX esta en CODE REVIEW pero NO hay un PR OPEN que revisar, se cierra desde el review
con un comentario en Jira (tras OK del TL). Dos casos tipicos:

> **LARGO de los comentarios en JIRA (VERIFICADO 17/09):** los comentarios que se dejan en Jira (cierre, coordinacion, dependencias) NO superan los **300 caracteres**. Sinteticos. (El comentario en el PR de Bitbucket es max 500; el de Jira max 300.)

**Caso 1 - PR(s) ya MERGEADO(s), sin scripts para ejecutar (ej. DEV-4210):**
- Todos los PR del ticket estan MERGED (verificar por Bitbucket directo `.../pullrequests?state=OPEN` que no quede ninguno OPEN; dev-status puede listar los merged).
- Comentario de cierre en el ticket. **Listar SOLO los PR a `stage` y a `master`** (los PR a `develop`, rama de feature intermedia, NO suman: no se mencionan).
- Si el cambio NO lleva SQL: decir "no tiene scripts para ejecutar" (NO mencionar "sin DDP": genera confusion, el DDP es del ticket).
- No se comenta/aprueba en Bitbucket (ya integrado).
- Texto molde: `Code review: los PRs de este ticket (repo <repo>) ya fueron MERGEADOS hasta master (PR #X develop->stage, PR #Y stage->master). No hay ningun PR en estado OPEN y el cambio no tiene scripts para ejecutar. No queda nada por revisar.`

**Caso 2 - Bug SIN rama/PR propio + el dev comento que ya funciona (ej. DEV-4622):**
- El ticket no tiene rama ni PR (dev-status vacio y sin PR que lo mencione). Revisar la descripcion/comentarios: si el dev indica que el bug ya no se reproduce (a veces corregido en otro ticket), no hay diff que revisar.
- **Comentario de cierre** pidiendo al **informador** que valide en el ambiente donde hallo el bug (ver "Ambiente" en la descripcion, tipicamente Stage) para dar el OK final.
- **Arrobar (cc) al informador Y al desarrollador** en el comentario (mention ADF con sus accountId) para que queden notificados.
- **Transicionar el ticket a QA** segun el ambiente donde se hallo el bug. En este flujo es una **DOBLE transicion**: `CODE REVIEW -> RTD QA` (transicion id `13` "To Deploy in QA") y luego `RTD QA -> IN QA` (transicion id `3` "Ready to QA"). Consultar `/transitions` en cada paso (los ids pueden variar por workflow).
- **Reasignar al informador (reporter) como ULTIMO paso**, DESPUES de las transiciones: la transicion "Ready to QA" tiene un post-function que reasigna el ticket a otro dev (pisa el assignee). Verificar el assignee final tras reasignar.
- Texto molde: `Code review: este ticket no tiene rama ni PR propio (no hubo cambios de codigo asociados a DEV-XXXX). Segun lo indicado por el dev, el bug ya no se reproduce y habria quedado corregido en el marco de DEV-YYYY. No hay scripts para ejecutar. Se solicita que el informador del ticket pueda revisar en el ambiente donde encontro el bug (Stage) para dar el OK final.` + linea `cc: @informador @desarrollador`.

## Aprobar / pedir cambios en Bitbucket (solo tras OK del TL)
- Preferir el MCP Bitbucket (`bb_post /repositories/fordar/<repo>/pullrequests/<id>/approve` o `.../request-changes`).
- **Fallback** si el MCP falla (el de Pilot tenia un bug conocido en approve): usar `curl` con Basic Auth tomando las credenciales del propio MCP (email + token del bloque bitbucket). Verificar el resultado (`"approved": true`).
- **Operaciones destructivas en el diff** (`DELETE`/`DROP`/`TRUNCATE` en SQL, borrado de recursos): NUNCA aprobar automatico; informar al TL y esperar decision explicita.

## SonarQube (graceful degradation)
- DMS hoy NO tiene MCP de SonarQube. El check de Quality Gate queda pendiente: documentar en el informe "SonarQube no verificado (no configurado)" y seguir con review manual. Si a futuro se suma el MCP, incorporar el gate (new code en ERROR -> BLOQUEANTE) como indica el checklist.

## Output
- Por defecto, el informe se entrega en el chat. Si el TL quiere persistirlo, escribir `erd-documents/reviews/<repo>-PR<id>.md` (o la ruta que indique). NO se crea nada en Jira/Bitbucket sin confirmacion.

## Reglas de negocio (heredadas del proyecto, aplican al juzgar)
- Borrado logico manda (dms_=deleted_flag, acm_awr_=deleted, rel_ fisico). Selector multi-valor extensible = tabla tecnica (no VARCHAR+CHECK), salvo flag binario. code VARCHAR(50) aunque la US diga numerico. Cabecera-detalle en un solo BAAS. Comandos: no crear los que ninguna US respalde. Nomenclatura snake_case ingles, nombres visibles sin acentos. Estandar de dominio de datos por sufijo.
- Solo se exige contra US en `Ready To Develop`; si el PR implementa algo de una US que no esta RTD, marcarlo como observacion, no como bloqueante funcional.

## Cierre
- Presentar: resumen del PR, hallazgos por severidad, review funcional (si aplica), veredicto (APROBAR / APROBAR CON SUGERENCIAS / CAMBIOS REQUERIDOS).
- Recordar que la publicacion en Bitbucket queda pendiente de confirmacion del TL.
