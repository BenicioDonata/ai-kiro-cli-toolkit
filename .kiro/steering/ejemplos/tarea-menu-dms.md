Maestro Personal de Servicio
(DEV-3863)
[DEV-3864] L2 - Como desarrollador DB + BE necesito agregar un nuevo modulo DMS Personal de Servicio
Creada: 15/jul/26                    Actualizada: 20/ago/26
A entregar: 20/ago/26
Estado: |
RTD QA |
Proyecto: |
Dev |
Componentes: |
Ninguno
Versiones afectadas: |
Ninguno
Versiones corregidas: |
Ninguno
Principal: |
Maestro Personal de Servicio |
Tipo:
Subtask
Prioridad:
Medium
Informador:
manuel.contrera
Persona asignada:
Ariel Kapustiansky
ResoluciÃ³n:
Sin resolver
Votos:
0
Etiquetas:
Ninguno
Trabajo restante estimado: |
0 minutes
Tiempo Trabajado: |
30 minutes
EstimaciÃ³n original: |
30 minutes
Adjuntos:
DDP_STAGE_3864.docx
image-20260819-174351.png
001_pgsql_instances_add_new_dms_module.sql
Sprint: |
Sprint 43, Sprint 44, Sprint 45 |
ClasificaciÃ³n: |
0|i016kd:
Developer: |
Facundo Gil
DescripciÃ³n
Como desarrollador BE necesito agregar la opciÃ³n â€œPersonal de Servicioâ€ dentro del menÃº de mÃ³dulos DMS
Requerimiento
Agregar en la tabla objects }}un registro para el modulo {{mfe-services-staff que sea â€œPersonal de Servicioâ€ â†’ https://devactiva.atlassian.net/browse/DEV-4048
Se deberÃ¡n crear los scripts para insertar los siguientes comandos
object_parent_id |
object_name |
object_description |
object_type_id |
0 |
services_staff.read |
Permite leer un Personal de Servicio |
2 |
0 |
services_staff.find |
Permite listar todos los Personales de Servicios |
2 |
0 |
services_staff.update |
Permite editar un Personal de Servicio |
2 |
Comentarios
Comentado por
Facundo Gil
[
19/ago/26
]
Adjunto DDP a stage
Comentado por
Facundo Gil
[
19/ago/26
]
Generado a las Fri Aug 21 12:38:11 UTC 2026 por manuel.contrera usando JIRA 1001.0.0-SNAPSHOT#100293-rev:51db16d09affda6811b2365b55ba1c8ab381e058.
