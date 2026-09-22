---
inclusion: manual
---
# Checklist de Code Review - DMS Delivery (REFERENCIA / bajo demanda)

> Reglas EVALUATIVAS para revisar PRs de repos DMS (BAAS / MFE / batch / SQL) del workspace `fordar`.
> Lo lee el skill `review-pr`. NO se auto-carga (ahorro de tokens). Complementa el steering NUCLEO:
> `proyecto-dms.md` (arquitectura + criterio contable), `configuracion-tareas-constructivas.md`
> (nomenclatura, borrado logico, selectores, estandar de datos, DevOps) y `mapa-servicios.md`.
>
> **Origen:** fusion del checklist riguroso del ecosistema Pilot (workspace ai-kiro-workspace) ADAPTADO a DMS
> y VERIFICADO contra repos reales de fordar (patron ADR confirmado en baas-offset-accounts: Action final +
> constructor injection + try-catch con excepciones tipadas FordAr/App + StandardResponse->setOutput +
> BackendSecurityCommandService->canCreate + DSN primer parametro + loadEntityFromParamsOrFail en Service).

## Filosofia
1. **El diff manda:** revisar SOLO lo que el PR cambia; contextualizar con archivos vecinos por `bb_get` si hace falta, pero anclar el hallazgo en lineas del diff.
2. **Standards are law:** el steering define la norma. Pero NO inventar reglas: si algo no lo respalda el steering NUCLEO ni una US, es a lo sumo SUGERENCIA/NIT, nunca BLOQUEANTE.
3. **Security first:** cualquier issue de seguridad es BLOQUEANTE.
4. **Ante duda de negocio:** preguntar al autor, no asumir ni bloquear.
5. **Gate humano:** por defecto NO se escribe en Bitbucket; el veredicto se entrega al TL (ver skill review-pr).
6. **Preexistente != introducido por el PR (VERIFICADO en calibracion DEV-4216):** distinguir si un hallazgo lo INTRODUCE el diff o ya ESTABA en el codigo (contexto que se trajo por `bb_get`). En un review de diff acotado (un bugfix, un feature chico), un problema PREEXISTENTE (no tocado por el PR) NO se marca BLOQUEANTE del merge: se registra como SUGERENCIA/observacion o deuda tecnica, aclarando "preexistente, no lo introduce el PR". Solo bloquea lo que el PR agrega/rompe. (Excepcion: si el PR toca esa misma linea/bloque y podia arreglarlo, o si es un agujero de seguridad activo, si aplica el criterio normal.)
7. **No asumir el patron de una capa en otra (VERIFICADO en calibracion DEV-4216):** el error-handling/estructura de un MFE puede diferir del de un BAAS (ej. un API Action de MFE con un unico `catch (\Throwable)` que responde por JsonRenderer, vs la cascada tipada + StandardResponse del BAAS). Antes de marcar BLOQUEANTE una desviacion de patron en un MFE usando la regla del BAAS (o viceversa), VERIFICAR el patron propio de esa capa/repo por `bb_get` (Actions vecinos del mismo MFE). Si el patron del repo es consistente con lo que hace el PR, no es hallazgo; si el PR se desvia del patron del PROPIO repo, ahi si aplica. Las secciones B (BAAS) y D (MFE) de este checklist son las guias por capa.

## Clasificacion de hallazgos
- **BLOQUEANTE (rojo):** bug, vulnerabilidad, breaking change, perdida de datos, o violacion de regla dura del proyecto INTRODUCIDA por el PR. No se aprueba hasta resolver.
- **SUGERENCIA (amarillo):** violacion de arquitectura, validacion faltante, naming, diseño suboptimo (o hallazgo preexistente relevante). No frena el merge pero se recomienda fuerte.
- **NIT (verde):** estilo, optimizacion menor, legibilidad.

Cada hallazgo cita: `archivo:linea` (del diff) + regla que aplica + por que + como se corrige + si es INTRODUCIDO por el PR o PREEXISTENTE.

**Regla de veredicto (propuesta, ajustable por el TL):** >=1 BLOQUEANTE -> CAMBIOS REQUERIDOS; solo SUGERENCIAS -> APROBAR CON SUGERENCIAS; solo NITS / nada -> APROBAR. (El de Pilot rechaza tambien con 1 amarillo o 5 verdes; en DMS lo dejamos a criterio del TL hasta calibrar.)

---

## Zero-Tolerance -> BLOQUEANTE automatico

### Seguridad
- SQL injection: concatenar input en queries. Debe usar el ORM/Model del framework (where/find/findOneBy/create/update/softDelete) o binding.
- Credenciales hardcodeadas (passwords, tokens, API keys, connection strings). Variables sensibles via el factory de entorno / `$_ENV`, nunca en codigo.
- Permisos faltantes: Action de escritura (create/update/delete) SIN `BackendSecurityCommandService->can{Create,Update,Delete}($dsn, $userId)` como primera operacion del try.
- XSS: `|raw` en Twig con datos de usuario; `innerHTML` con datos dinamicos en JS (usar `textContent`).
- Input sin validar server-side (aunque el front valide).
- DSN hardcodeado o de fuente no confiable (rompe multi-tenant).

### Bugs criticos
- Null dereference: acceso a metodo sobre valor posiblemente null (ej. `findOneBy` que puede devolver null) sin check.
- `return`/`throw` dentro de `finally`.
- Loop infinito / unreachable code que oculta logica.

### Error handling (patron ADR verificado en fordar)
- **Action SIN try-catch** envolviendo la logica -> BLOQUEANTE.
- **`catch (\Exception $e)` generico** en vez de excepciones tipadas del proyecto -> BLOQUEANTE. En DMS las tipadas son: `App\Exception\SecurityCommandException`, `FordAr\Component\RequestParameter\Exceptions\RequiredParameterException`, `App\Exception\DBException`, `FordAr\Component\Sql\Exceptions\DataBaseException` (+ las del dominio) y `Throwable` como fallback final.
- **Sin `catch (Throwable $th)` como ultimo catch** -> BLOQUEANTE.
- **Datos sensibles al cliente:** el catch de `Throwable` no debe filtrar SQL/paths/stack/connection strings; usar subcode generico (`unhandled_error`) como en el patron real.
- Catch vacio que se traga la excepcion; exception swallowed en Service (catch sin re-throw).

### Arquitectura (ADR)
- Logica de negocio en el Action (debe vivir en `src/Domain/<Entity>/Service` + `Data/<Entity>BusinessRulesValidator`). El Action solo parsea params -> valida permisos -> llama Service -> catch -> `StandardResponse`.
- Repository con SQL manual concatenado (debe usar el Model/ORM).
- Response directa sin `StandardResponse->setOutput(...)`.
- Cache no invalidado tras una mutacion (si el servicio usa cache por DSN).
- Borrado FISICO donde debe ser logico (ver Data Access).

### Deploy / SQL
- El diff requiere cambios de BD (nueva columna/tabla/SP/vista/command) pero NO hay script SQL (ni en el PR ni referenciado). -> BLOQUEANTE.
- CREATE TABLE nueva sin el DevOps de scripts correspondiente (ver config-TC).

---

## Checklist por capa

### A. Transversal (todo PR PHP)
- Patron ADR respetado (Action thin / Service con logica / Repository via Model / Routes.php).
- Nomenclatura: codigos tecnicos snake_case ingles; columnas `<prefijo_entidad>_<atributo>`; constantes UPPER_SNAKE_CASE; clases PascalCase `final` (salvo Abstracts). Nombres visibles en espanol SIN acentos.
- Type safety: params y retornos tipados; nullable `?` donde corresponde.
- Sin codigo muerto / comentado / imports sin usar. Sin `var_dump`/`dd()`/`die()`/`print_r`/`console.log` (debug) -> BLOQUEANTE si llega al PR.
- `===`/`!==` (no `==`). Early return sobre else anidado.
- Dependencias nuevas en composer/package pinneadas y conocidas (no typosquatting).
- **Validacion de input por tipo/formato/seguridad (SANITIZACION):** todo campo que requiera formato, encriptacion o seguridad se valida y SANITIZA server-side. No permitir datos potencialmente maliciosos.
  - **Campo `code`:** minuscula snake_case, validado con el patron del proyecto `const VALID_CODE_PATTERN = '/^[a-zA-Z0-9-_]+$/';` (esta en los tkts que manejan `code`, lado BE). No usar el `id` de tablas en la logica: usar el `code` (unique) para identificar (modulos admin).
  - **Campo `name`:** puede tener may/min/numeros, PERO SANITIZARLO (BE) — no permitir contenido malicioso.
- **Credenciales / identidad:** se sacan del tkt de sesion (SessionManager), nunca hardcodeadas ni de fuente no confiable. Sin datos sensibles en el codigo (usar variables de entorno / mecanismos seguros).
- **No hardcodear ids** (ni de negocio ni de objetos/parent). Excepcion unica: `object_parent_id = 0` (raiz).
- **`catch (Throwable)` obligatorio:** todo `try/catch` debe tener una clausula final `catch (\Throwable $th)` para capturar cualquier Excepcion/Error sin catch especifico y evitar que un Fatal error cancele la ejecucion.
- **Excepciones personalizadas customizadas:** `throw new <Company>Exception(...)` con el error propio; la excepcion debe SUBIR COMPLETA (no sobreescribir/aplastar el error original). En `public function` evitar lanzar excepcion directa (manejar/derivar).
- **No arrays como parametros** (de funciones/endpoints): tipar parametros concretos, no pasar arrays genericos.
- **Sin referencias a repositorios personales** en el codigo: todo debe estar en los repos oficiales de DMS FordAr.
- **Mensajes de commit descriptivos.**
- **README.md del servicio:** debe llevar una descripcion minima de la funcionalidad.
- **Agrupacion de imports por workspace** (dependencias agrupadas por origen/workspace).
- **Standard de pilot cli:** seguir el standard (el repo base se obtiene de Bitbucket segun pilot cli).

### B. BAAS (backend + datos)
- **CommandConstant:** operacion nueva -> constante `<entidad>.<accion>` en `src/Constant/CommandConstant.php`; seguridad validada en `BackendSecurityCommandService`. No crear comandos que ninguna US respalde.
- **Cascada de excepciones** en el orden correcto (SecurityCommand -> RequiredParameter -> DB/negocio -> Throwable).
- **Model vs View:** si el Model consulta una `_vw` y el PR cambia columnas de la tabla base, la view debe seguir alineada (o actualizarse). ALTER que rompe la `_vw` -> BLOQUEANTE.
- **Data Access:** solo metodos del Model/ORM; paginacion en listados (no `find(1, 9999)` ni limite hardcodeado); `select()` explicito; sin N+1.
- **Borrado logico manda** (config-TC 21): `dms_` -> `deleted_flag`; `acm_awr_` -> `deleted`; solo `rel_` fisico. Delete fisico sobre dms_/acm_awr_ -> BLOQUEANTE.
- **Auditoria:** create setea `_created_dt`/`_created_user_id`; update `_updated_*`; delete logico `_deleted_*`. No pisar a default campos que otros modulos usan (regla 26).
- **Cabecera-detalle en un solo BAAS** (patron units-proforma): partir en 2 servicios sin motivo -> SUGERENCIA.
- **Logica automatica al confirmar** (kardex/ficha/movimientos): en el Service y transaccional (si falla no deja estado inconsistente).
- **Routes.php:** cada Action ruteado; verbo HTTP correcto (GET find/read, POST create, PUT update, DELETE delete).
- **StandardResponse** con HTTP code y subcode trazable (`{entidad}_{accion}_{tipo}`). Nota: el MS suele devolver 200 con `success:false` + subcode; el **subcode** es la guia para ubicar el error personalizado en el MS.
- **Security command atado a tkt de comandos:** si existe un tkt de comandos para la entidad (ej. DEV-4428), el Action de escritura DEBE implementar la validacion (`$this->security->canCreate($dsn, $userId)` / `hasCreate` / `hasCommand`, etc.) como primera operacion del try. Falta -> BLOQUEANTE.
- **DONDE va la seguridad en un BAAS (VERIFICADO con el TL 21/09):** en el BAAS la validacion de comando/permiso va en el **Action** (patron `BackendSecurityCommandService->can{Create,Update,Delete,Find,Read,...}($dsn, $userId)` como primera operacion del try, + el `Security` registrado en `config/Container.php`). **`ModuleSecurityMiddleware` y `SessionManagerMiddleware` son del MFE, NO del BAAS** -> NO marcar su ausencia como hallazgo en un BAAS (eso pertenece a la seccion D/MFE). En un BAAS, si las Actions (sobre todo las de escritura) no chequean el comando y/o no hay `Security`/`BackendSecurityCommandService`, ESE es el hallazgo (BLOQUEANTE), no la falta de middlewares de sesion.
- **Comandos en AMBAS capas MFE + BAAS (regla dura, VERIFICADO con el TL 21/09):** los comandos se validan TANTO en el MFE como en el BAAS, pero SOLO cuando (a) la US los requiere Y (b) existen los comandos registrados para ese modulo (en `objects`). Si ambas condiciones se cumplen, la ausencia del chequeo en cualquiera de las dos capas es hallazgo: en el BAAS Action de escritura sin `can{...}` -> BLOQUEANTE; en el MFE la accion protegida sin `hasCommand`/gate de UI -> hallazgo (SUGERENCIA o BLOQUEANTE segun criticidad). NO exigir ni inventar comandos que la US no pida o que no existan para el modulo. Ej. epica 1760: US-1762 C12 define work_orders.find/read/stop/print y el modulo existe -> deben validarse en MFE y BAAS; si el MFE valida `hasPrint` pero no `hasStop`, y el BAAS no valida ninguno, son hallazgos de la MISMA regla en cada capa.
- **config/Middleware.php:** el error middleware NO debe quedar comentado -> `$errorMiddleware = $app->addErrorMiddleware(true, true, true);` y `$errorMiddleware->setDefaultErrorHandler($customErrorHandler);` activos.
- **config/Routes.php:** validar el input en el endpoint/agrupador cuando se espera un tipo especifico (ej. `$app->group('/{id:[0-9]+}', function (RouteCollectorProxy $app) {...}`), no aceptar cualquier valor.
- **config/SettingsProd.php:** flags en `false` -> `'display_error_details' => false` y `'log_errors' => false`.
- **Archivos settings sin duplicar / sin pisar defaults:** en los settings por ambiente (local/dev/stage/prod) NO reinicializar `$settings = []` (pisa lo que define `settings.default.php`); deben SOBREESCRIBIR solo lo especifico. `$settings = []` que pierde los defaults -> hallazgo. Y no duplicar archivos de settings.

### C. SQL / DDL
- **Estandar de dominio de datos** (config-TC): `_id` INTEGER, `_amt` NUMERIC(18,3), `_flag` NUMERIC(1), `_dt` TIMESTAMP, `_date` DATE, `_qty` INTEGER, `_code` VARCHAR(50), `_percentage` NUMERIC(5,2), `_name` VARCHAR(100), `_description` VARCHAR(200), `_comments` VARCHAR(4000).
- PK `GENERATED ALWAYS AS IDENTITY`; FK auditoria a `users(user_id)` + FK negocio; UQ parcial `WHERE deleted/deleted_flag = 0`; INDEX en FK.
- **Estructura estandar completa** (regla 34): toda tabla nueva `dms_`/`acm_awr_` lleva el bloque de auditoria completo + (acm_awr_) `_visible`/`_visible_order`, aunque no se edite/borre.
- **Selector = tabla tecnica** (regla 5): campo multi-valor elegible y extensible = FK a `acm_awr_`, NO VARCHAR+CHECK. Excepcion: 2 valores binarios estables = flag NUMERIC(1). CHECK con lista de valores donde deberia haber tabla tecnica -> SUGERENCIA/BLOQUEANTE.
- Scripts idempotentes (`IF NOT EXISTS` / `DO $$`); orden claro (tablas -> vistas -> SP -> data); sin `DROP` destructivo sin justificacion.
- **Nombres sin acentos** en INSERT de precarga.
- **DevOps coherente:** CREATE TABLE nueva -> DevOps de scripts. ALTER/INSERT sobre tabla existente o `CREATE OR REPLACE` de SP/fn -> lo lleva el dev, sin DevOps.
- **Reporte = funcion fn_*** (regla 24): un informe no crea tablas.
- **Operaciones destructivas** (`DELETE`/`DROP`/`TRUNCATE`): NUNCA aprobar automatico; requiere OK humano explicito. Soft delete (`UPDATE ... SET deleted_flag = 1`) es el patron normal.

### D. MFE (frontend)
- **Consumo BAAS:** Repository con `private const CONST_MS_NAME = '<baas>'`; llamadas via `MicroserviceClient` (`->get/->post/->put/->delete`); verificar el resultado tras cada llamada. No fetch directo ni URLs hardcodeadas.
- **Actions:** Page Actions renderizan (HTML); API Actions retornan JSON (StandardResponse). `loadFromState` para armar el estado; sin logica de negocio pesada en el Action.
- **Constantes de seguridad:** accion protegida -> constante de comando existente y usada para mostrar/ocultar (UI condicional). Formato `{module_code}.{accion}`.
- **Command + validacion en el MFE (si existe tkt de comandos, ej. DEV-4428):** el MFE debe tener su clase de commands (ej. `src/Commands/<Entidad>Command.php`) y validar la existencia del comando (ej. `$this->security->hasCommand(CommandConstant::UPDATE_COMMAND)`) antes de la accion.
- **Middlewares del MFE (verificar presencia de los necesarios):** `TwigMiddleware`, `addBodyParsingMiddleware()`, `ValidationExceptionMiddleware`, `addRoutingMiddleware()`, `BasePathMiddleware`, `ShowTranslationsMiddleware` (atributos para el action), `ValidateInputParameterMiddleware` (control generico de params entrantes), `ModuleSecurityMiddleware` (requiere sesion activa), `SessionManagerMiddleware`, `XrayMiddleware` (requiere atributos de JwtAuthentication), `ErrorMiddleware`. Falta de un middleware de seguridad/parseo -> hallazgo.
- **parent_id NO hardcodeado (objects):** recuperar el `object_id` del parent a partir del `object_name` (query sobre la tabla `objects`), no hardcodear el id. Unica excepcion: `0` (raiz).
- **Adecuaciones (quitar/agregar componente)** (regla 26): quitar columna de grilla = quitar `addColumn` del Component (no DROP en DB si otros la usan); quitar campo del payload de update = que el Service PRESERVE el valor (no pisar a default). Rastrear cadena Model->Action->Service.
- **JS:** llamadas HTTP por el helper del proyecto (no `fetch()` directo); traducciones por el sistema i18n (no hardcodear); `textContent` para datos dinamicos; `===`; sin `console.log`; sin `eval()`/`Function()` (BLOQUEANTE). Deshabilitar submit durante request.
- **Twig/accesibilidad:** templates sin logica de negocio; markup accesible; sin `|raw` con datos de usuario.
- **Textos de UI por i18n, NO hardcodeados (regla dura, VERIFICADO con el TL 21/09):** todo texto visible al usuario (labels de menu, botones, titulos, mensajes, columnas) debe salir del sistema de traducciones (`translation->loadDomain([...])` + `->dominio('...')` en PHP, `gl_translation_class.getKey(...)` en JS), NO literales en Action/Component/Twig/JS. Si OTROS servicios/componentes DEL MISMO TIPO ya usan i18n, aca NO es excepcion -> el hardcode es HALLAZGO (no sugerencia opcional). Ej. DEV-4430: `mfe-work-orders-menu-component` hardcodea los labels del menu en `IndexAction::getMenuItems()`, mientras el otro menu-component `mfe-sps-menu-component` (mismo patron DEV-3728) los resuelve por i18n (`loadDomain(['menu_component'])` + `translate('button_label_...')`) -> hallazgo. Corolario: las keys nuevas se corroboran en iaas-translations (regla 38).
- **COMPARACIONES/EJEMPLOS del mismo tipo (VERIFICADO con el TL 21/09):** al justificar un hallazgo citando "otro servicio ya lo hace asi", usar SIEMPRE un par del MISMO TIPO: menu-component vs menu-component, MFE de pantalla vs MFE de pantalla, BAAS vs BAAS, batch vs batch. NO comparar un menu-component contra un MFE de ABM (son distinto tipo) -> la comparacion no es valida. Verificar el ejemplo por `bb_get` antes de citarlo (no asumir que el otro repo lo hace bien).
- **Cache-busting de assets estaticos (`hash_version`) - VERIFICADO 17/09:** el campo `hash_version` en `config/settings.default.php` / `config/SettingsDefault.php` es el cache-busting de los JS/CSS estaticos del MFE (`public/static/`). Se REGENERA (cambia su valor) cada vez que se tocan esos assets, para que el CDN/navegador no sirva la version cacheada vieja. Contexto: los assets se estan MIGRANDO de un proyecto CDN aparte a `public/static/` del propio MFE (servidos por S3/CDN por repo via el pipeline); el mecanismo (githook pre-commit + `bin/update-hash-version.php`) se vio en DEV-4670 (mfe-cost-centers). En un review: un cambio SOLO del valor de `hash_version` (+1/-1) que acompaña cambios en `public/static/` es **RUIDO ESPERADO, NO es hallazgo**. Si el PR toca assets estaticos (`public/static/`) pero NO actualiza el `hash_version` -> **SUGERENCIA** (el CDN podria servir el asset viejo). El githook regenera el hash con `random_bytes`; si se depende de el, cada dev debe tenerlo instalado (deuda: mejor generarlo en el pipeline).

### E. Cross-file consistency (cuando el PR toca varias capas)
- **Backend Model <-> Entity <-> Service:** campo nuevo en Model -> getter/setter en Entity; si es required -> validado en el Service (`loadEntityFromParamsOrFail` / `->required()`); tipo del Model coincide con la validacion (INTEGER->toInt, etc.).
- **Frontend Data <-> Repository <-> Template:** campo nuevo del backend -> en `Data::loadFromState()` (y en `toArray()` si se envia); campo mostrado -> columna en la Table; campo editable -> en el template del form.
- **Contrato backend<->frontend:** `Entity::toArray()` retorna lo que `Data::loadFromState()` espera; nombres snake_case en ambos lados; endpoint nuevo en backend routes -> el Repository del MFE tiene el metodo que lo llama; paginacion consistente.

### F. Consistencia con el mapa de servicios
- Si el PR toca un servicio de `mapa-servicios.md`, el cambio debe ser coherente con su funcion declarada y sus relaciones (`mapa-servicios-relaciones.md`, bajo demanda).
- Si crea/renombra un servicio o tabla, marcar que el `mapa-servicios.md` deberia actualizarse (no lo hace el review).

---

## Deteccion de necesidad de scripts SQL (cruzar diff -> deploy)
Si el diff muestra CUALQUIERA de estos, PUEDE necesitarse un script SQL (aplicar la regla de abajo para decidir si su ausencia es hallazgo):
- Nueva columna en el Model / nuevo campo en Entity o VwModel (ALTER sobre tabla existente).
- Nuevos security commands en CommandConstant (INSERT en objects).
- Referencia a SP/funcion nuevos; cambios en views; nueva tabla.

### Regla de scripts en pases develop->stage / stage->master (VERIFICADO con el TL 21/09) - IMPORTANTE
> Corrige el criterio previo de "cambio de BD sin script = BLOQUEANTE". En los PRs de PASE
> (`develop->stage` y `stage->master`) NO todo cambio de BD lleva `.sql`:

- **CREATE TABLE nuevo (con o sin precarga INSERT):** NO requiere `.sql` adjunto ni figurar en el DDP.
  La creacion de tablas nuevas y sus precargas las lleva el **TL/DevOps** por su flujo (igual que en la TC).
  -> Un PR/ticket cuyo unico cambio de BD sea CREATE TABLE (+ precarga) y el DDP diga "sin scripts" es
  **CORRECTO, NO es hallazgo**. NO marcar BLOQUEANTE por "falta el script de la tabla".
- **ALTER TABLE (agregar columna/FK/indice sobre tabla existente):** SI requiere su `.sql` **idempotente**
  en el ticket y listado en el DDP. Su ausencia -> **BLOQUEANTE**.
- **INSERT/UPDATE de precarga o de comandos (`objects`) sobre tablas existentes / SP-fn `CREATE OR REPLACE`:**
  los lleva el dev en su flujo; van con `.sql` idempotente si se ejecutan en el pase, pero NO llevan ticket DevOps.
- **Todo `.sql` adjunto (de cualquier tipo) debe ser idempotente** (`IF NOT EXISTS` / `DO $$` / `CREATE OR REPLACE`
  / guardas de columna/indice). Un `.sql` no idempotente -> hallazgo.

**Resumen para el review:** solo es BLOQUEANTE la falta de `.sql` cuando hay un **ALTER** (o cambio sobre objeto
existente que se ejecuta en el pase) sin script. CREATE TABLE nuevo + precarga = lo coordina el TL/DevOps, sin `.sql`
en el ticket, y el DDP puede decir "sin scripts" legitimamente. (Coherente con config-TC: CREATE TABLE nueva -> DevOps
de scripts; ALTER/INSERT/CREATE OR REPLACE -> lo lleva el dev.)

---

## Validacion del DDP (Documento de Pase / Deploy) - siempre que haya scripts SQL a ejecutar
> **REGLA (confirmada por el TL):** SIEMPRE que haya un `.sql` adjunto al ticket que va a ejecutarse en un
> ambiente (STAGE/PROD), ese script DEBE estar listado en el DDP, en el ORDEN de ejecucion indicado. Aplica a
> CUALQUIER tipo de script: `CREATE TABLE`, `ALTER TABLE`, `CREATE OR REPLACE FUNCTION`, stored procedures,
> `INSERT` de precarga, vistas, etc. El DDP NO depende de que exista un ticket DevOps: es el Documento de Pase de
> la ejecucion en si. (Ojo: el ticket DevOps de scripts es otra cosa -config-TC define cuando se crea uno- y NO
> condiciona la existencia del DDP; un ALTER o una funcion que el dev lleva sin DevOps IGUAL va con su DDP.)

- **Existencia:** si el ticket trae `.sql` a ejecutar y NO hay DDP adjunto -> BLOQUEANTE.
- **Nomenclatura:** el DDP se nombra `DDP_STAGE_PROD_<nro_tkt>.docx` (o `.odt`).
- **Coincidencia + ORDEN (regla dura):** cada `.sql` adjunto debe figurar en la seccion "Scripts" del DDP, y el ORDEN del DDP es el orden de ejecucion. Un `.sql` adjunto que NO esta en el DDP, un nombre en el DDP sin su `.sql`, o un orden incoherente con las dependencias (ej. una FK/CREATE antes que la tabla referida, una funcion antes que su tabla) -> BLOQUEANTE.
- **Idempotencia de cada script** (lo valida el workflow n8n): cada `.sql` idempotente (`DO $$ ... IF (NOT) EXISTS`, `CREATE ... IF NOT EXISTS`, `CREATE OR REPLACE`, guardas de columna/indice). Un script que falla al correrse dos veces -> SUGERENCIA (o BLOQUEANTE si puede dejar la BD inconsistente).
- **Instancias:** si el DDP declara instancias DMS con orden a respetar, verificar coherencia con las dependencias de los scripts.
- **Operaciones destructivas en el pase** (`DROP`/`DELETE`/`TRUNCATE`): NUNCA aprobar automatico; requiere OK humano explicito.
- **Nota:** el DDP se genera con `scripts/generate_ddp.py` (template en `.kiro/assets/ddp-stage-prod-template.docx`). Cruzar nombres DDP<->.sql hoy es manual (a futuro un `validate_ddp.py` lo automatiza, Fase 2). Si hay MCP de CloudBeaver disponible, verificar ademas si el/los script(s) YA se ejecutaron en STAGE (ver skill review-pr).

### Dependencia entre tickets declarada en el DDP (seccion "Depende de otros Tickets?") - VERIFICADO 17/09
> **REGLA (confirmada por el TL):** el DDP tiene una seccion "¿Depende de otros Tickets?" que puede referenciar
> otro DEV-XXXX. Antes de hacer el CR hay que seguir esa CADENA de dependencias (el ticket referenciado puede a
> su vez depender de otro en SU propio DDP) y evaluar el ESTADO de cada prerrequisito.

- **Orden de avance de estados (de menos a mas avanzado):** `CODE REVIEW` -> `RTD QA` -> `IN QA` -> `PRE-RTD` -> ... Un prerrequisito en un estado MAS avanzado que el ticket que estamos revisando ya va adelante en el flujo.
- **Criterio para continuar o frenar el CR:**
  - Si la dependencia declarada en el DDP esta en un estado **igual o mas avanzado** (ej. el ticket a revisar esta en CODE REVIEW y su prerrequisito en PRE-RTD) -> **se PUEDE continuar** con el review (la base ya avanza primero, el orden de deploy se respeta).
  - Si la dependencia es **bloqueante y esta MENOS avanzada** (o sin avanzar) que el ticket a revisar -> **NO se hace el CR**: se deja un **comentario en Jira** indicando que ese ticket no se puede revisar todavia por la dependencia declarada en el DDP de otro ticket, que necesita avanzar primero. (Es un comentario de coordinacion, va en Jira, no en el PR.)
- **En el informe:** documentar la cadena de dependencias del DDP y el estado de cada prerrequisito, y la decision (continuar / frenar). Ej. DEV-4554: DDP depende de DEV-4553; la cadena termina en un tkt en PRE-RTD (mas avanzado que los dos en CODE REVIEW) -> se continua el CR.

---

## Validacion de traducciones (labels / codes) contra iaas-translations - VERIFICADO 17/09
> **REGLA (confirmada por el TL):** en DMS las traducciones NO se validan contra el `.json` del repo
> (ej. `resources/admin-crud-translations.json`): ese archivo es solo el SEED inicial. La fuente real de las
> traducciones es el servicio **iaas-translations**. Un PR que agrega/usa una key de traduccion (ej. el Action
> hace `translation->loadDomain([...])` + `translation->dominio('lbl_...')`) NO tiene la key faltante solo porque
> no este en el `.json`: hay que verificar en iaas-translations. **Marcar BLOQUEANTE "faltan traducciones" mirando
> solo el `.json` es un FALSO POSITIVO** (caso DEV-4569: las 3 keys nuevas no estaban en el json pero SI estaban
> cargadas en iaas-translations).

- **OBLIGATORIO (regla dura, VERIFICADO con el TL 21/09):** SIEMPRE que el diff use o agregue una key de traduccion (`translation->loadDomain([...])` + `->dominio('...')`, `gl_translation_class.getKey(...)` en JS, o labels en Actions/Components/Twig), el review DEBE corroborar cada key contra iaas-translations por HTTP ANTES de emitir veredicto. NO se puede cerrar un review con "traducciones no verificadas" cuando el diff toca keys: si el host es alcanzable, se consultan; solo si el host NO responde se documenta la degradacion. El resultado (key cargada / faltante, entorno consultado) SIEMPRE va en el informe. Aplica aunque el DDP diga "traducciones: NO" (puede reutilizar keys existentes -> igual se corroboran; o puede estar mal declarado).
- **De donde sale el domain (`code`):** de la seccion "Tiene traducciones? / Cuales? (Nombre del Dominio)" del **DDP** del ticket (ahi figura `code: <domain>` y `name`). Si el DDP dice "NO"/no trae code, el domain se deduce del propio codigo (`loadDomain([...])` / `->accounting_concepts(...)` -> domain `accounting_concepts`). Ese `code` es el `domain_code` que se consulta.
- **Endpoint para verificar UNA key:** `GET http://iaas-translations.<env>.devactiva.io/domains/<domain_code>/keys/<key>`.
  - Respuesta OK (key cargada): `success: true`, `code: 200`, `result` con `code`, `domain_code`, `default_text`, `auditdt`.
  - Si la key NO existe -> el servicio responde error / no `success` -> ahi SI aplica el hallazgo (BLOQUEANTE si el Action la invoca y el usuario veria el code crudo).
- **Endpoint para verificar el DOMAIN existe:** `GET .../domains/<domain_code>` (devuelve solo la cabecera id/code/name).
- **ENTORNO segun el destino del pase (regla dura):**
  - **DDP_STAGE** / rama **`develop -> stage`** -> validar en **`http://iaas-translations.dev.devactiva.io`** (`.dev.`).
  - **DDP_PROD / DDP_MASTER** / rama **`stage -> master`** -> validar en **`http://iaas-translations.stage.devactiva.io`** (`.stage.`).
  - Logica: se valida contra el ambiente ANTERIOR al destino (el pase a STAGE mira lo que ya esta en DEV; el pase a PROD mira lo que ya esta en STAGE).
- **Como ejecutar:** hoy sin MCP de Postman/iaas-translations -> `Invoke-RestMethod`/curl por shell (host de red interna devactiva.io, alcanzable). Volcar la respuesta a un `_archivo.txt` y leerla (patron verificado). Consultar cada key nueva que el diff introduce.
- **En el informe:** documentar que keys se verificaron, en que entorno (segun DDP/rama) y el resultado (cargada / faltante). Si estan todas cargadas -> SIN hallazgo de traducciones.

---

## Review funcional (solo si el PR referencia una US/TC)
- Traer la US (`jira_get`) y verificar que el diff implemente sus criterios de aceptacion (cubierto / no cubierto / parcial).
- Validaciones de unicidad de la US -> UNIQUE INDEX / validacion en Service. Obligatoriedad -> NOT NULL / `->required()`.
- Solo exigir contra US en `Ready To Develop`. Si el PR implementa algo de una US no-RTD, marcarlo como observacion, no como bloqueante.

---

## SonarQube (pendiente / opcional en DMS)
El ecosistema Pilot exige Quality Gate de SonarQube (new code failed = bloqueante). **En DMS hoy NO tenemos MCP de SonarQube configurado** -> el check queda como "graceful degradation": documentar en el informe "SonarQube no verificado (no configurado)" y seguir con review manual. Si a futuro se suma el MCP, incorporar: new code en ERROR -> BLOQUEANTE; overall en ERROR con new code OK -> SUGERENCIA.

---

## CloudBeaver MCP - verificacion de ejecucion en STAGE (opcional / Fase 2)
> Verificado contra la doc oficial de DBeaver (dbeaver.com/docs/cloudbeaver/Model-Context-Protocol-Server).
> Permite que el review compruebe si un `.sql` del DDP YA se ejecuto en STAGE (evita re-ejecutar / detecta drift).
> HOY NO esta configurado en DMS -> graceful degradation: si el MCP no esta, se omite este check y se documenta.

- **Disponibilidad:** solo en CloudBeaver **Enterprise / AWS / GCP** (no Community). Requiere habilitarlo desde Administracion (AI Integration + AI MCP Server) y activarlo **por conexion** (STAGE, y PROD si se quisiera). Auth por API token u OAuth. El endpoint es especifico por conexion. -> Es gestion de infra/DevOps (permisos admin en el CloudBeaver de fordar), no lo configura el flujo.
- **Tools que expone (utiles para el review):**
  - `executeSQL` -> corre una query y devuelve CSV (consultar catalogo para ver si el objeto existe).
  - `getTableDetails` -> DDL de una tabla (columnas, constraints, indices, comments).
  - `listSchemaNames` / listar tablas / `getDatasourceInfo`.
- **Como se usaria por tipo de script del DDP (verificar si ya corrio en STAGE):**
  - ALTER que agrega columna -> `getTableDetails` y ver si la columna ya esta.
  - CREATE TABLE -> listar tablas del schema y ver si existe.
  - Funcion / SP -> `executeSQL` sobre `information_schema.routines` / `pg_proc`.
  - INSERT de precarga -> `executeSQL` contando filas en la tabla destino.
- **Uso en el veredicto:** si el script YA corrio en STAGE, NO es hallazgo (informar como "ya ejecutado en STAGE"); sirve para no pedir re-ejecucion y para detectar drift (DDP dice una cosa, STAGE tiene otra). Mismo criterio graceful degradation que SonarQube: si el MCP no esta disponible, se omite y se documenta "ejecucion en STAGE no verificada (CloudBeaver MCP no configurado)".

---

## Formato del informe (output del skill)
```
# Code Review - <repo> PR #<id> (<rama_origen> -> <rama_destino>)
US/TC referenciada: <DMSDELIVER-XXXX / DEV-XXXX o "ninguna">
Tipo de cambio: BAAS | MFE | batch | SQL | mixto
SonarQube: <no configurado en DMS / resultado si aplica>
Resumen: <2-3 lineas de que hace el PR>

## Bloqueantes (N)
- [archivo:linea] <regla> - <descripcion> -> <como corregir>

## Sugerencias (N)
- [archivo:linea] ...

## Nits (N)
- [archivo:linea] ...

## Review funcional (si hay US referenciada)
- C1: <cubierto / no cubierto / parcial> - <nota>

## Veredicto: APROBAR | APROBAR CON SUGERENCIAS | CAMBIOS REQUERIDOS
```

## Formato de comentarios (si el TL autoriza publicar en Bitbucket)
- **CUANDO comentar (VERIFICADO 17/09):** solo cuando el PR **NO esta para aprobar** (veredicto CAMBIOS REQUERIDOS). Si es APROBAR / APROBAR CON SUGERENCIAS (sugerencias NO bloqueantes) -> NO se comenta el PR (el detalle va en el informe del chat; el PR se aprueba tras OK del TL).
- **DOS comentarios cuando NO se puede aprobar:** (1) POSITIVO (lo que esta bien / se cumple); (2) NEGATIVO/BLOQUEANTE (lo que impide aprobar + como corregir). Cada uno <= **500 caracteres**.
- **Impacto cross-service (SIEMPRE al evaluar un bloqueante):** verificar que el cambio no rompa otro servicio que consuma lo modificado (falso positivo que anda en este repo pero rompe a un consumidor). Ante cambio de contrato (campo/endpoint/subcode/columna/`_vw`) rastrear consumidores (mapa-servicios + grep) antes de aprobar.
- **Comentario en Jira (cierre/coordinacion):** maximo **300 caracteres**.
- Inline por archivo:linea: `<severidad>: <descripcion en espanol>. <sugerencia de correccion>.`
- Encoding sin unicode (usar `->`, no flechas ni emojis que rompan). Firmar el review si se define una convencion.
- **Comentarios AUTOCONTENIDOS (VERIFICADO con el TL 21/09):** cada comentario del PR debe leerse como el hallazgo correcto y definitivo. Al EDITAR/corregir un comentario propio, dejar solo el contenido corregido; NO agregar meta-notas del tipo "correccion de mi comentario previo", "antes dije X", "aclaracion", etc. El comentario editado debe verse como si siempre hubiera estado bien. (El TL no quiere ruido de auto-correcciones en el PR.)
- **Publicar/aprobar/pedir cambios solo tras OK explicito del TL** (gate humano del skill review-pr). Verificar si el MCP Bitbucket de fordar aprueba bien; si falla, usar fallback curl con las credenciales del propio MCP.
