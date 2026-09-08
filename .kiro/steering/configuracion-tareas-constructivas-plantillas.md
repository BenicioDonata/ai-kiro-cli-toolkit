---
inclusion: manual
---
# Plantillas literales de Tareas Constructivas (REFERENCIA / bajo demanda)

> **Plantillas de texto** (moldes literales) de las subtareas y DevOps de una Tarea Constructiva.
> Este archivo es REFERENCIA: lo lee el skill `create-task` en el momento de redactar los tickets.
> NO se auto-carga (para ahorrar tokens en el analisis, que no las necesita).
> Las REGLAS (cuando crear cada subtarea, nomenclatura, comandos, DevOps si/no, colores DER,
> estandares de datos, patrones tecnicos) viven en `configuracion-tareas-constructivas.md` (auto-cargado).

---

## Estructura de la subtarea L2 (Admin)

```
Requerimiento:
1. Crear el agrupador "Nombre del Agrupador" (si es nuevo)
2. Agregar al menú de admin dentro del agrupador "Nombre" un sub-item llamado "Nombre Item" 
   (que apunte a mfe-admin-lookup-<nombre-tabla>)

| object_parent_id | object_name | object_description | object_type_id |
|------------------|-------------|-------------------|----------------|
| del submenú X    | nombre.read | Permite leer...   | 2              |
| del submenú X    | nombre.create | Permite crear... | 2              |
| ...              | ...         | ...               | ...            |
```

---

## Estructura de la subtarea L2 (DMS)

Cuando el modulo debe aparecer dentro de una categoria existente, el INSERT de `objects` usa
`object_title` para indicar la categoria:

```sql
INSERT INTO public.objects
(object_id, object_parent_id, object_name, object_description, object_path_menu_module, object_icono_menu_module, object_title, object_faq_path, object_param5, object_param6, object_isenabled, object_isdeleted, object_ispublic, object_type_id, object_visual_order, audit_dt, audit_usr)
VALUES(xxx, 0, 'mfe_nombre_tabla', 'Descripcion', 'Nombre Visible', 'bi bi-gear', 'NOMBRE_CATEGORIA', NULL, NULL, '/mfe/nombre-tabla/', 1, 0, 0, 1, orden, NOW(), 1);
```

Estructura de la subtarea:

```
Requerimiento:
- Agregar en la tabla objects un registro de tipo modulo DMS (object_type_id = 1) para mfe-<nombre-tabla> 
  que sea "Nombre Visible". Este registro debe incluir object_title = 'NombreCategoria' 
  para que aparezca dentro de la categoria correspondiente. -> link al tkt devops de repos

Comandos a crear (object_type_id = 2):

| object_parent_id | object_name | object_description | object_type_id |
|------------------|-------------|-------------------|----------------|
| del módulo mfe-<nombre-tabla> | nombre.read | Permite leer...   | 2              |
| del módulo mfe-<nombre-tabla> | nombre.find | Permite listar... | 2              |
| ...              | ...         | ...               | ...            |
```

**IMPORTANTE:** Siempre especificar en la description:
1. Que el registro del módulo es `object_type_id = 1` (este cuelga de la raíz: `object_parent_id = 0`)
2. El valor de `object_title` con la categoría donde debe aparecer
3. Los comandos son `object_type_id = 2` y su `object_parent_id` es el **`object_id` del registro del módulo creado** (NO `0`)

---

## Estructura de la subtarea L1 (BAAS unificado con tabla)

```
Como desarrollador Backend, quiero crear el servicio <nombre-baas> en Slim4 con PHP 8.2 
implementando el patrón ADR, como así también las reglas básicas de desarrollo y buenas prácticas.

Requerimiento:
- Crear el siguiente servicio de acuerdo a la tabla <nombre_tabla_completo>
  - crear el <nombre-baas> -> link al tkt devops de repos (DEV-XXXX)
- Crear la siguiente Tabla <nombre_tabla_completo>

[SQL COMPLETO embebido como code block: CREATE TABLE + ALTER TABLE PK + FK + UQ + INDEX]

[Si es tabla técnica: incluir también la Pre carga como segundo code block con el DO $$]

Servicios involucrados:
- baas-xxx (descripcion)
- baas-yyy (descripcion)

Criterio de aceptación:
- link a US 1
- link a US 2

Nota a tener en cuenta: [si hay algo relevante]
```

**IMPORTANTE:**
- El SQL COMPLETO va siempre embebido en la description de la subtarea como code block (NO referir al adjunto)
- El dev debe poder ver la tabla sin salir del ticket
- Si es tabla técnica de solo lectura, incluir también el INSERT de precarga en un segundo code block

**TABLAS INVOLUCRADAS (para views/functions/informes):** Cuando la subtarea L1 involucra la creacion de views, functions o stored procedures para informes/reportes, incluir una seccion 'Tablas involucradas en la view/function' listando todas las tablas que la consulta necesita con una breve descripcion de que dato aporta cada una.

**PROCESOS AUTOMATICOS:** Cuando una US describe un proceso que se ejecuta automáticamente al confirmar una acción, esa lógica es **interna del BAAS** y se documenta en la misma subtarea L1 del servicio que la dispara (seccion "Logica automatica al confirmar:" listando acciones y tablas/servicios afectados). No se crea una subtarea separada.

---

## Estructura de la subtarea L4 (MFE)

```
Se requiere crear el MFE <nombre-mfe> con Slim4 con PHP 8.2 implementando el patrón ADR, 
como así también las reglas básicas de desarrollo y buenas prácticas.

Requerimiento:
- Crear el MFE <nombre-mfe> -> link al tkt devops de repos (DEV-XXXX)

Tablas Asociada y campos obligatorios:
- <nombre_tabla>
  [campos obligatorios del CREATE TABLE sin auditoría]

Reutilizar Servicios BE:
- <nombre-baas>

Criterios de Aceptación:
- link a US 1
- link a US 2

Nota a tener en cuenta: [si hay algo relevante]
```

**IMPORTANTE:** El link al ticket DevOps de repos se pone inline en el texto del requerimiento.

**LINKS CLICKEABLES EN DESCRIPTION:** Los criterios de aceptación y el link al DevOps de repos deben ser **links clickeables** (formato ADF con `marks: [{type: "link", attrs: {href: "URL"}}]`). No texto plano.

**FIGMA:** Si alguna US tiene link a Figma en su descripción, se incluye en la sección "Nota a tener en cuenta" como link clickeable.

**SERVICIOS INVOLUCRADOS:** En las subtareas de BAAS y MFE se agrega una sección listando los servicios existentes que interactúan/se consumen. Ejemplo:
```
Servicios involucrados:
- baas-workshop-appointments (lectura de turnos)
- baas-workshop-vehicles (buscador de vehiculos)
```

---

## Estructura de la subtarea L5 (Batch)

Nomenclatura: `batch-<accion>-<nombre-tabla>`

```
Requerimiento:
Implementar el <nombre-batch> -> (link al tkt devops de repos)
que tendrá la responsabilidad de [descripción de lo que hace]

endpoint para el procesamiento -> /<endpoint>

Comando de ejecución:
- Parámetros requeridos:
  - param1
  - param2
- docker exec -it dms-app sh -c ". /export.sh && php /srv/www/<nombre-batch>/public/index.php /<endpoint> -v -param1=valor -param2=valor"
```

---

## Estructura del DevOps Task - Ejecución de Scripts

```
Título: Solicitud de ejecución de scripts en STAGE y PROD
Descripción: Se solicita por intermedio de este tkt la ejecución en STAGE y PROD 
             de la query indicada en el ddp adjunto

Adjuntos:
- DDP_STAGE_PROD_XXXX.docx (donde XXXX = número del tkt)
- archivo1.sql
- archivo2.sql
```

**DDP:** contiene una sección "Scripts" con lista numerada. Los nombres en el DDP deben coincidir con los nombres de los archivos .sql adjuntos.

---

## Estructura del DevOps Task - Creación de Repos

```
Título: Solicitud de creación de repositorios
Descripción: Se solicita mediante este tkt la creación de los siguientes repositorios

- <nombre-baas> -> descripción
- <nombre-mfe> -> descripción
- <nombre-batch> (si aplica) -> descripción
```

**Un solo tkt DevOps para TODOS los repos necesarios.**
