# DERs - Diagramas Entidad Relación

## Flujo de trabajo para generar DERs desde US

### Pasos

1. **Exportar US desde Jira**
   - Copiar el contenido de las historias de usuario
   - Guardarlas en `../US-INPUT/<NOMBRE-EPICA>/` como `.md` o `.txt`

2. **Kiro lee y analiza las US**
   - Identifica entidades, atributos y relaciones
   - Propone el modelo de datos

3. **Validación y ajustes**
   - Se itera hasta que el modelo esté aprobado

4. **Generación de artefactos**
   - `.erd.json` → Para abrir en ERD Editor
   - `.sql` → DDL completo (CREATE TABLE, FK, INDEX, UQ, CHECK)
   - `-datos-tablas-tecnicas.sql` → INSERTs de tablas técnicas/configuración

### Estructura de carpetas

```
KIRO-MANU-TEAM/
├── erd-documents/          ← Repo existente con DERs versionados
├── US-INPUT/               ← Historias de usuario exportadas de Jira
│   └── <NOMBRE-EPICA>/
│       ├── US-001.md
│       ├── US-002.md
│       └── ...
└── DERs/                   ← Artefactos generados por Kiro
    └── <NOMBRE-EPICA>/
        ├── <nombre>.erd.json
        ├── <nombre>.sql
        └── <nombre>-datos-tablas-tecnicas.sql
```

---

## Formato DDL Estándar (.sql)

El archivo `.sql` generado debe seguir SIEMPRE este orden y formato:

### 1. Encabezado con tickets vinculados

```sql
-- Tkt vinculados
-- https://devactiva.atlassian.net/browse/DMSDELIVER-XXXX
```

### 2. Extensiones (solo si aplica)

```sql
CREATE EXTENSION IF NOT EXISTS btree_gist;
```

### 3. DROP de tablas existentes

```sql
DO $$ DECLARE
    r RECORD;
BEGIN
    FOR r IN (
        SELECT tablename
        FROM pg_tables
        WHERE schemaname = 'public'
          AND tablename IN (
                'tabla_1',
                'tabla_2'
                )
    ) LOOP
        EXECUTE 'DROP TABLE IF EXISTS public.' || quote_ident(r.tablename) || ' CASCADE';
    END LOOP;
END $$;
```

### 4. CREATE TABLE

- PK con `GENERATED ALWAYS AS IDENTITY`
- Sin constraints inline (ni PK, ni FK, ni CHECK)
- Columnas de auditoría siempre al final:
  - `_deleted` o `_deleted_flag` NUMERIC(1) NOT NULL DEFAULT 0
  - `_created_dt` TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP
  - `_created_user_id` INTEGER NOT NULL
  - `_updated_dt` TIMESTAMP (nullable)
  - `_updated_user_id` INTEGER (nullable)
  - `_deleted_dt` TIMESTAMP (nullable)
  - `_deleted_user_id` INTEGER (nullable)

```sql
CREATE TABLE nombre_tabla
(
  columna_id              INTEGER      NOT NULL GENERATED ALWAYS AS IDENTITY,
  columna_fk_id           INTEGER      NOT NULL,
  columna_dato            VARCHAR(100) NOT NULL,
  columna_deleted         NUMERIC(1)   NOT NULL DEFAULT 0,
  columna_created_dt      TIMESTAMP    NOT NULL DEFAULT CURRENT_TIMESTAMP,
  columna_created_user_id INTEGER      NOT NULL,
  columna_updated_dt      TIMESTAMP   ,
  columna_updated_user_id INTEGER     ,
  columna_deleted_dt      TIMESTAMP   ,
  columna_deleted_user_id INTEGER
);
```

### 5. PRIMARY KEYS (todas juntas después de los CREATE)

```sql
ALTER TABLE nombre_tabla ADD PRIMARY KEY (columna_id);
```

### 6. FOREIGN KEYS

Formato: `fk_<tabla_referencia>_TO_<tabla_actual>_<sufijo>`

**FK de auditoría (siempre presentes):**
```sql
ALTER TABLE nombre_tabla ADD CONSTRAINT fk_users_TO_nombre_tabla_created_user FOREIGN KEY (columna_created_user_id) REFERENCES users(user_id);
ALTER TABLE nombre_tabla ADD CONSTRAINT fk_users_TO_nombre_tabla_updated_user FOREIGN KEY (columna_updated_user_id) REFERENCES users(user_id);
ALTER TABLE nombre_tabla ADD CONSTRAINT fk_users_TO_nombre_tabla_deleted_user FOREIGN KEY (columna_deleted_user_id) REFERENCES users(user_id);
```

**FK de negocio:**
```sql
ALTER TABLE nombre_tabla ADD CONSTRAINT fk_tabla_ref_TO_nombre_tabla FOREIGN KEY (columna_fk_id) REFERENCES tabla_referencia(columna_pk);
```

### 7. CHECK CONSTRAINTS (si aplica)

```sql
ALTER TABLE nombre_tabla ADD CONSTRAINT chk_nombre_validacion CHECK (condicion);
```

### 8. EXCLUDE CONSTRAINTS (si aplica, para no-solapamiento)

```sql
ALTER TABLE nombre_tabla ADD CONSTRAINT ex_nombre_no_overlap
EXCLUDE USING gist (
    columna_id WITH =,
    daterange(columna_from, columna_to, '[]') WITH &&
)
WHERE (columna_deleted = 0);
```

### 9. UNIQUE INDEXES (parciales, solo registros activos)

```sql
CREATE UNIQUE INDEX UX_nombre_tabla_columnas ON nombre_tabla(columna1, columna2) WHERE (columna_deleted = 0);
```

### 10. INDEXES (para FK y búsquedas frecuentes)

```sql
CREATE INDEX IDX_nombre_tabla_columna ON nombre_tabla(columna_fk_id);
```

---

## Formato INSERTs Tablas Técnicas (-datos-tablas-tecnicas.sql)

```sql
DO $$
BEGIN
    IF EXISTS (
        SELECT 1 FROM information_schema.tables
        WHERE table_schema = 'public' AND table_name = 'nombre_tabla'
    ) THEN
        EXECUTE 'TRUNCATE TABLE public.nombre_tabla RESTART IDENTITY CASCADE';

        INSERT INTO public.nombre_tabla
            (columna_code, columna_name, columna_description, columna_visible, columna_visible_order, columna_deleted, columna_created_dt, columna_created_user_id, columna_updated_dt, columna_updated_user_id, columna_deleted_dt, columna_deleted_user_id)
        VALUES
            ('code_snake_case_en', 'Nombre en Español', NULL, 1, 1, 0, NOW(), (SELECT udf_super_admin_user_id()), NULL, NULL, NULL, NULL),
            ('otro_code', 'Otro Nombre', NULL, 1, 2, 0, NOW(), (SELECT udf_super_admin_user_id()), NULL, NULL, NULL, NULL);

    END IF;
END
$$;
```

---

## Convenciones de Nomenclatura

| Elemento | Convención | Ejemplo |
|----------|-----------|---------|
| Nombre de tabla (negocio) | `dms_<dominio>_<entidad>` | `dms_workshop_appointments` |
| Nombre de tabla (técnica) | `acm_awr_<entidad>` | `acm_awr_workshop_appointments_statuses` |
| Nombre de tabla (relación) | `rel_<entidad1>_<entidad2>` | `rel_appointment_contact_methods` |
| Columnas | `<prefijo_entidad>_<atributo>` | `workshop_appointment_vehicle_id` |
| PK | `<entidad>_id` | `workshop_appointment_id` |
| FK constraint | `fk_<tabla_ref>_TO_<tabla_actual>_<sufijo>` | `fk_users_TO_dms_wa_created_user` |
| CHECK constraint | `chk_<tabla>_<validacion>` | `chk_workshop_schedule_morning_valid` |
| EXCLUDE constraint | `ex_<tabla>_<descripcion>` | `ex_adwa_dates_no_overlap` |
| UNIQUE INDEX | `UX_<tabla>_<columnas>` | `UX_acm_awr_holiday_settings_branch_date` |
| INDEX | `IDX_<tabla>_<columna>` | `IDX_dms_workshop_appointments_branch_id` |
| Códigos técnicos | snake_case en inglés | `email`, `whatsapp`, `pending_approval` |
| Nombres visibles | en español | `Correo`, `WhatsApp`, `Por Aprobar` |
| Flags | NUMERIC(1) con DEFAULT | `DEFAULT 0` o `DEFAULT 1` |

---

## Base de datos objetivo

PostgreSQL
