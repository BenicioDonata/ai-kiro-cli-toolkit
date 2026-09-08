Maestro Trabajo de  taller
(DEV-4051)
[DEV-4052] L1 - Como desarrollador BE + DB debo crear el BAAS para la lectura de Tipos de trabajo de taller
Creada: 31/jul/26                    Actualizada: 22/ago/26
A entregar: 24/ago/26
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
Maestro Trabajo de  taller |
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
3 hours
EstimaciÃ³n original: |
3 hours
Adjuntos:
DDP_STAGE_4052.docx
Sprint: |
Sprint 45, Sprint 46 |
ClasificaciÃ³n: |
0|i018b1:
Developer: |
Facundo Gil
DescripciÃ³n
Como desarrollador Backend, quiero crear el servicio baas-lookup-workshop-works-types en Slim4 con PHP 8.2 implementando el patrÃ³n ADR, como asÃ­ tambiÃ©n las reglas bÃ¡sicas de desarrollo y buenas prÃ¡cticas.
Requerimiento
Crear el siguiente servicio de acuerdo a la tabla acm_awr_workshop_works_types
crear el baas-lookup-workshop-works-types-> https://devactiva.atlassian.net/browse/DEV-4048
Crear la siguiente Tabla acm_awr_workshop_works_types
CREATE TABLE acm_awr_workshop_works_types
(
workshop_work_type_id              INTEGER GENERATED ALWAYS AS IDENTITY NOT NULL,
workshop_work_type_code            VARCHAR(50)  NOT NULL,
workshop_work_type_name            VARCHAR(100) NOT NULL,
workshop_work_type_description     VARCHAR(200),
workshop_work_type_visible         NUMERIC(1)   NOT NULL DEFAULT 1,
workshop_work_type_visible_order   INTEGER      NOT NULL DEFAULT 99999,
workshop_work_type_deleted         NUMERIC(1)   NOT NULL DEFAULT 0,
workshop_work_type_created_dt      TIMESTAMP    NOT NULL DEFAULT CURRENT_TIMESTAMP,
workshop_work_type_created_user_id INTEGER      NOT NULL,
workshop_work_type_updated_dt      TIMESTAMP   ,
workshop_work_type_updated_user_id INTEGER     ,
workshop_work_type_deleted_dt      TIMESTAMP   ,
workshop_work_type_deleted_user_id INTEGER
);
ALTER TABLE acm_awr_workshop_works_types ADD PRIMARY KEY (workshop_work_type_id);
ALTER TABLE acm_awr_workshop_works_types ADD CONSTRAINT fk_users_TO_acm_awr_workshop_works_types_created_user FOREIGN KEY (workshop_work_type_created_user_id) REFERENCES users(user_id);
ALTER TABLE acm_awr_workshop_works_types ADD CONSTRAINT fk_users_TO_acm_awr_workshop_works_types_updated_user FOREIGN KEY (workshop_work_type_updated_user_id) REFERENCES users(user_id);
ALTER TABLE acm_awr_workshop_works_types ADD CONSTRAINT fk_users_TO_acm_awr_workshop_works_types_deleted_user FOREIGN KEY (workshop_work_type_deleted_user_id) REFERENCES users(user_id);
CREATE UNIQUE INDEX UX_acm_awr_workshop_works_types_code ON acm_awr_workshop_works_types(workshop_work_type_code) WHERE (workshop_work_type_deleted = 0);
Pre carga
DO $$
BEGIN
IF EXISTS (
SELECT 1 FROM information_schema.tables
WHERE table_schema = 'public' AND table_name = 'acm_awr_workshop_works_types'
) THEN
EXECUTE 'TRUNCATE TABLE public.acm_awr_workshop_works_types RESTART IDENTITY CASCADE';
INSERT INTO public.acm_awr_workshop_works_types
(workshop_work_type_code, workshop_work_type_name, workshop_work_type_description, workshop_work_type_visible, workshop_work_type_visible_order, workshop_work_type_deleted, workshop_work_type_created_dt, workshop_work_type_created_user_id, workshop_work_type_updated_dt, workshop_work_type_updated_user_id, workshop_work_type_deleted_dt, workshop_work_type_deleted_user_id)
VALUES
('tasks', 'Tareas', NULL, 1, 1, 0, NOW(), (SELECT  udf_super_admin_user_id()), NULL, NULL, NULL, NULL),
('services', 'Servicios', NULL, 1, 2, 0, NOW(), (SELECT  udf_super_admin_user_id()), NULL, NULL, NULL, NULL),
('pre_deliveries', 'Preentregas', NULL, 1, 3, 0, NOW(), (SELECT  udf_super_admin_user_id()), NULL, NULL, NULL, NULL),
('campaigns', 'CampaÃ±as', NULL, 1, 4, 0, NOW(), (SELECT  udf_super_admin_user_id()), NULL, NULL, NULL, NULL);
END IF;
END
$$;
Criterios de AceptaciÃ³n
https://devactiva.atlassian.net/browse/DMSDELIVER-1614
Generado a las Sun Aug 23 00:48:17 UTC 2026 por manuel.contrera usando JIRA 1001.0.0-SNAPSHOT#100293-rev:51db16d09affda6811b2365b55ba1c8ab381e058.
