Maestro Trabajo de  taller
(DEV-4051)
[DEV-4054] L3 - Como desarrollador BE debo crear el BAAS para la gestiÃ³n de Trabajos de Taller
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
4 hours
Tiempo Trabajado: |
Desconocido
EstimaciÃ³n original: |
4 hours
Enlaces de incidencias:
Blocks
blocks
DEV-4060
L5 - Implementar un batch para realiz...
Tareas por hacer
Sprint: |
Sprint 45 |
ClasificaciÃ³n: |
0|i018bh:
Developer: |
Silvio Arcich
DescripciÃ³n
Como desarrollador Backend, quiero crear el servicio baas-lookup-workshop-works en Slim4 con PHP 8.2 implementando el patrÃ³n ADR, como asÃ­ tambiÃ©n las reglas bÃ¡sicas de desarrollo y buenas prÃ¡cticas.
Requerimiento
Crear el siguiente servicio de acuerdo a la tabla acm_awr_workshop_works
crear el baas-lookup-workshop-works-> https://devactiva.atlassian.net/browse/DEV-4048
Crear la siguiente Tabla acm_awr_workshop_works
CREATE TABLE acm_awr_workshop_works
(
workshop_work_id                 INTEGER GENERATED ALWAYS AS IDENTITY NOT NULL,
workshop_work_type_id            INTEGER      NOT NULL,
workshop_work_user_speciality_id INTEGER      NOT NULL,
workshop_work_user_skill_id      INTEGER      NOT NULL,
workshop_work_code               VARCHAR(50)  NOT NULL,
workshop_work_name               VARCHAR(100) NOT NULL,
workshop_work_description        VARCHAR(200),
workshop_work_is_active_flag     NUMERIC(1)   NOT NULL DEFAULT 1,
workshop_work_visible            NUMERIC(1)   NOT NULL DEFAULT 1,
workshop_work_visible_order      INTEGER      NOT NULL DEFAULT 99999,
workshop_work_deleted            NUMERIC(1)   NOT NULL DEFAULT 0,
workshop_work_created_dt         TIMESTAMP    NOT NULL DEFAULT CURRENT_TIMESTAMP,
workshop_work_created_user_id    INTEGER      NOT NULL,
workshop_work_updated_dt         TIMESTAMP   ,
workshop_work_updated_user_id    INTEGER     ,
workshop_work_deleted_dt         TIMESTAMP   ,
workshop_work_deleted_user_id    INTEGER
);
ALTER TABLE acm_awr_workshop_works ADD PRIMARY KEY (workshop_work_id);
ALTER TABLE acm_awr_workshop_works ADD CONSTRAINT fk_work_types_TO_acm_awr_workshop_works FOREIGN KEY (workshop_work_type_id) REFERENCES acm_awr_workshop_works_types(workshop_work_type_id);
ALTER TABLE acm_awr_workshop_works ADD CONSTRAINT fk_user_specialities_TO_acm_awr_workshop_works FOREIGN KEY (workshop_work_user_speciality_id) REFERENCES acm_awr_user_specialities(user_speciality_id);
ALTER TABLE acm_awr_workshop_works ADD CONSTRAINT fk_user_skills_TO_acm_awr_workshop_works FOREIGN KEY (workshop_work_user_skill_id) REFERENCES acm_awr_user_skills(user_skill_id);
ALTER TABLE acm_awr_workshop_works ADD CONSTRAINT fk_users_TO_acm_awr_workshop_works_created_user FOREIGN KEY (workshop_work_created_user_id) REFERENCES users(user_id);
ALTER TABLE acm_awr_workshop_works ADD CONSTRAINT fk_users_TO_acm_awr_workshop_works_updated_user FOREIGN KEY (workshop_work_updated_user_id) REFERENCES users(user_id);
ALTER TABLE acm_awr_workshop_works ADD CONSTRAINT fk_users_TO_acm_awr_workshop_works_deleted_user FOREIGN KEY (workshop_work_deleted_user_id) REFERENCES users(user_id);
CREATE UNIQUE INDEX UX_acm_awr_workshop_works_code ON acm_awr_workshop_works(workshop_work_code) WHERE (workshop_work_deleted = 0);
CREATE INDEX IDX_acm_awr_workshop_works_types_id ON acm_awr_workshop_works(workshop_work_type_id) ;
CREATE INDEX IDX_acm_awr_workshop_works_user_specialities_id ON acm_awr_workshop_works(workshop_work_user_speciality_id) ;
CREATE INDEX IDX_acm_awr_workshop_works_user_skills_id ON acm_awr_workshop_works(workshop_work_user_skill_id) ;
Criterio de aceptaciÃ³n:
https://devactiva.atlassian.net/browse/DMSDELIVER-1613
https://devactiva.atlassian.net/browse/DMSDELIVER-1594
Nota a tener en cuenta en esta tarea las especialidades siguen siendo atadas al OPERARIO (TIPO DE FUNCION)
Generado a las Fri Aug 21 12:53:55 UTC 2026 por manuel.contrera usando JIRA 1001.0.0-SNAPSHOT#100293-rev:51db16d09affda6811b2365b55ba1c8ab381e058.
