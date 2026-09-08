Maestro Trabajo de  taller
(DEV-4051)
[DEV-4055] L4 - Como desarrollador FE debo crear el MFE para la gestiÃ³n de Trabajos de Taller
Creada: 31/jul/26                    Actualizada: 20/ago/26
Estado: |
En curso |
Proyecto: |
Dev |
Componentes: |
Ninguno
Versiones afectadas: |
Ninguno
Versiones corregidas: |
Ninguno
Principal: |
Maestro Trabajo de  taller |
Tipo:
Subtask
Prioridad:
Medium
Informador:
manuel.contrera
Persona asignada:
Silvio Arcich
ResoluciÃ³n:
Sin resolver
Votos:
0
Etiquetas:
Ninguno
Trabajo restante estimado: |
5 hours
Tiempo Trabajado: |
Desconocido
EstimaciÃ³n original: |
5 hours
Sprint: |
Sprint 45 |
ClasificaciÃ³n: |
0|i018bp:
Developer: |
Silvio Arcich
DescripciÃ³n
Se requiere crear el MFE mfe-admin-lookup-workshop-works con Slim4 con PHP 8.2 implementando el patrÃ³n ADR, como asÃ­ tambiÃ©n las reglas bÃ¡sicas de desarrollo y buenas prÃ¡cticas.
Requerimiento
Crear el MFE mfe-admin-lookup-workshop-works ->https://devactiva.atlassian.net/browse/DEV-4048
Tablas Asociada y campos obligatorios
acm_awr_workshop_works
workshop_work_type_id            INTEGER      NOT NULL,
workshop_work_user_speciality_id INTEGER      NOT NULL,
workshop_work_user_skill_id      INTEGER      NOT NULL,
workshop_work_code               VARCHAR(50)  NOT NULL,
workshop_work_name               VARCHAR(100) NOT NULL,
workshop_work_description        VARCHAR(200),
workshop_work_is_active_flag     NUMERIC(1)   NOT NULL DEFAULT 1,
Reutilizar Servicios BE
baas-lookup-workshop-works
Criterios de AceptaciÃ³n
https://devactiva.atlassian.net/browse/DMSDELIVER-1613
https://devactiva.atlassian.net/browse/DMSDELIVER-1594
Nota a tener en cuenta en esta tarea las especialidades siguen siendo atadas al OPERARIO (TIPO DE FUNCION)
Generado a las Fri Aug 21 12:59:53 UTC 2026 por manuel.contrera usando JIRA 1001.0.0-SNAPSHOT#100293-rev:51db16d09affda6811b2365b55ba1c8ab381e058.
