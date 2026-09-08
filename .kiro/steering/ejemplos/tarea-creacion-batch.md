Maestro Trabajo de  taller
(DEV-4051)
[DEV-4060] L5 - Implementar un batch para realizar el restore de la tabla maestra de trabajos de taller
Creada: 31/jul/26                    Actualizada: 19/ago/26
Estado: |
Tareas por hacer |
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
Desconocido
Tiempo Trabajado: |
Desconocido
EstimaciÃ³n original: |
Desconocido
Enlaces de incidencias:
Blocks
is blocked by
DEV-4234
L3 - Como desarrollador BE debo crear...
Tareas por hacer
is blocked by
DEV-4054
L3 - Como desarrollador BE debo crear...
En curso
Sprint: |
Sprint 45 |
ClasificaciÃ³n: |
0|i018e5:
DescripciÃ³n
Requerimiento
Implementar el batch-restore-workshop-worksn -> (https://devactiva.atlassian.net/browse/DEV-4064  ) que tendrÃ¡ la responsabilidad de ejecutar realizar una copia exacta de las tablas acm_awr_workshop_works, acm_awr_vehicle_repair_works y rel_spare_parts_workshop_repairs de la instancia TEMPLATE_DEFAULT en cada una de las difernetes intancias de DB donde ya existen dichas tablas
endpoint para el procesamiento â†’ /execute-restore-process
Comando de ejecuciÃ³n
ParÃ¡metros requeridos
dns
userId
sendEmailReport
docker exec -it dms-app sh -c ". /export.sh && php /srv/www/batch-restore-workshop-works/public/index.php /execute-restore-process -v -dsn=valor_dns  -userId=valor_userId -formatPath= -sendEmailReport=valor_sendEmailReport"
Generado a las Fri Aug 21 13:19:49 UTC 2026 por manuel.contrera usando JIRA 1001.0.0-SNAPSHOT#100293-rev:51db16d09affda6811b2365b55ba1c8ab381e058.
