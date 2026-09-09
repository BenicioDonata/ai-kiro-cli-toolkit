---
name: design-db
description: Paso 2 del flujo de Tarea Constructiva. Toma el analisis ya generado por analyze-us y confecciona el DER en formato .erd.json (plugin ERD Editor). Usar cuando el usuario diga "design-db XXXX" (XXXX = numero de epica DMSDELIVER). Dominio DMS Delivery.
---

# Skill: design-db (paso 2 - DER)

Invocacion: "design-db XXXX" (XXXX = numero de epica -> DMSDELIVER-XXXX).
Segundo comando de la cadena: analyze-us -> **design-db** -> generate-sql -> create-task.
Genera SOLO el DER (.erd.json). NO genera el .sql (eso es generate-sql) ni crea nada en Jira.

## Precondicion (verificar antes de arrancar)
- Verificar que el repo `erd-documents` este disponible en el workspace (carpeta `erd-documents/` en la raiz). Si no, avisar y frenar.
- Debe existir la carpeta `erd-documents/DMSDELIVER-XXXX/` con el `ANALISIS-DMSDELIVER-XXXX.md` (output de analyze-us).
- Si NO existe el analisis, avisar: "Falta el analisis. Corre primero analyze-us XXXX." y FRENAR.
- Leer el **TIPO DE EPICA** del ANALISIS:
  - Si es `reporte-funcion` (sin tablas) -> NO corresponde DER. Avisar y sugerir pasar directo a `generate-sql` (que generara la funcion fn_*).
  - Si es `alter` sin FK a tabla externa -> puede no requerir DER (solo memo). Confirmar con el analisis.
  - Si es `tablas-nuevas` / `mixto` / `alter con FK externa` -> generar DER.
- Leer el ANALISIS y (si se necesita mas detalle) releer las US por MCP (jira_get) y DERs existentes por MCP (bb_get erd-documents) para respetar tablas ya existentes.

## Proceso
1. Leer `ANALISIS-DMSDELIVER-XXXX.md`: tablas nuevas/modificadas, campos, FK, UQ, relaciones.
2. Consultar DERs existentes por MCP (bb_get /repositories/fordar/erd-documents/src/develop/...) para las tablas referenciadas que ya existen (reutilizar nombres/PK exactos). **El repo erd-documents usa la rama `develop`** (master/main da 404).
3. Confeccionar el `.erd.json` (formato ERD Editor v3), respetando (VER regla 31 de proyecto-dms.md - estandares obligatorios):
   - **Comentario en CADA campo** (nunca vacio): negocio con su descripcion de la US, auditoria = "Auditoria".
   - **DEFAULT en el campo `default`** de cada columna que lo lleva: tecnicas -> visible=1, visible_order=99999, deleted=0, created_dt=CURRENT_TIMESTAMP; flags de negocio con su default; active_flag=1. NO alcanza con el bit NotNull, hay que poner el default explicito.
   - **NULL/NOT NULL exacto** segun US (Obligatorio=Si -> NOT NULL) + estandar de dominio de datos + ejemplo `.kiro/steering/ejemplos/tarea-crear-tablas-solo-lectura-tecnicas.md`.
   - **BITMASK del campo `options` de cada columna (CRITICO, VERIFICADO 07/09 contra DER real del proyecto)**: el ERD Editor del proyecto usa **2 = PrimaryKey, 4 = Unique, 8 = NotNull** (NO es 1/2/4). Ejemplos correctos: PK IDENTITY -> `options: 10` (PK 2 + NN 8); columna `_code` de tecnica -> `options: 12` (UQ 4 + NN 8); columna NOT NULL comun (FK, monto, visible, deleted, created_dt/user) -> `options: 8`; columna nullable (description, updated_*, deleted_*) -> `options: 0`. Ademas `ui.keys`: 1=PK, 2=FK, 0=comun. Si se pone el bit equivocado (ej. 2 para NotNull) el editor NO muestra el NotNull (lo interpreta como PrimaryKey). SIEMPRE verificar contra un `.erd.json` existente de erd-documents antes de generar.
   - **Colores**: azul (#2196F3)=tablas nuevas; amarillo (#CDDC39)=existentes modificadas (mostrar solo PK + campos nuevos); verde (#4CAF50)=existentes solo-FK-referencial (solo PK); morado (#9C27B0)=memos/notas.
   - **Tecnica de catalogo vs detalle 1:N**: tecnica `acm_awr_` de catalogo (selector) -> estandar completo con code/name/visible/visible_order/UQ code. Detalle/listado 1:N (percepciones/jurisdicciones de empresa o cliente) -> NO lleva code/name/visible, solo campos propios (FK + montos/flags) + auditoria.
   - **Orden de campos**: PK primero, luego FK, luego campos de negocio (texto, flags, montos, %, cantidades, fechas), campos acm_awr_ (visible/visible_order), y auditoria al final (deleted/created/updated/deleted_user).
   - **FK de auditoria** (created/updated/deleted_user_id) NO se dibujan (se sobreentiende -> users). Solo se dibuja users si hay FK de negocio (responsible_user_id, etc). Si users quedaria sin ninguna relacion visible, NO ponerla.
   - **UQ solo con respaldo**: tecnicas acm_awr_ SIEMPRE UQ en `_code` WHERE deleted=0 (bit 4 + indexEntities). En dms_/rel_ SOLO si un criterio de aceptacion pide la validacion de unicidad. NO inventar UQ por coherencia.
   - **MEMO morado OBLIGATORIO** con el resumen de la epica (tablas nuevas azul / modificadas amarillo / existentes verde / logica automatica), siguiendo el patron de los DER del proyecto.
   - **Relaciones**: `identification: false` + `relationshipType: 16` + `startRelationshipType: 2` (convencion del proyecto). El color/punteado del editor es cosmetico.
   - **Tablas modificadas sin FK a tablas nuevas**: NO se dibujan (solo memo). Si el ALTER agrega FK a tabla externa, si se dibuja (amarillo) + la referencial (verde, solo PK).
4. El DER debe ser un REFLEJO EXACTO de lo que sera el SQL (mismos campos, tipos, FK, UQ, DEFAULTs). Coherencia total.
5. Validar que el `.erd.json` sea JSON parseable.

## Punto tecnico a definir (consultar, NO decidir solo)
Si al diseñar el DER surge una decision de implementacion NO resuelta por el analisis/US/MEET/estandares
(ej. separar en 2 tablas vs una, rel_ vs FK directa, un indice/constraint opcional, nombre ambiguo),
**consultarla con el TL ANTES de plasmarla en el DER**. Presentar el punto + opciones + recomendacion.
No decidir unilateralmente ni bajar a ticket con la decision tomada.

## Output
- `erd-documents/DMSDELIVER-XXXX/<nombre>.erd.json` (nombre descriptivo del dominio/entidad principal).

## Cierre
- Avisar al usuario que el DER esta listo y que debe **exportar el .png manualmente desde ERD Editor** a la misma carpeta (create-task lo necesitara). El .png NO se genera automaticamente.
- Sugerir el siguiente paso: `generate-sql XXXX`.

## Nota (tipo de epica)
La decision de generar o no DER sale del TIPO DE EPICA del ANALISIS (ver precondicion). Si es `reporte-funcion`, no hay DER y se pasa a generate-sql.
