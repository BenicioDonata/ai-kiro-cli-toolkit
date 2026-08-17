# DER Generator - Jira to Kiro CLI (n8n Workflow)

## Descripción

Workflow de n8n que orquesta la generación automática de DERs (Diagramas Entidad Relación) a partir de épicas de Jira, usando Kiro CLI como motor de generación y Teams como canal de notificación/aprobación.

## Flujo

```
📋 FORM (Epic Key)
    ↓
🔄 Git Pull (erd-documents)
    ↓
🎫 Jira - Get Epic
    ↓
📝 Jira - Get Stories (todas las US hijas)
    ↓
⚙️ Prepare Data (contexto + prompt para Kiro)
    ↓
📁 Create Output Folder
    ↓
🤖 Kiro CLI - Generate DER
    ↓
  ┌─ OK ──→ 💬 Teams: Card con [✅ Aprobar] [❌ Rechazar]
  │                          ↓
  │          ┌─ Aprobar ──→ Git Commit & Push → 💬 Teams: "Pusheado ✓"
  │          └─ Rechazar ─→ 💬 Teams: "Rechazado"
  │
  └─ ERROR → 💬 Teams: "Error - intervención manual"
```

## Artefactos generados

Por cada épica se generan 3 archivos en `C:\Users\Usuario\Documents\devactiva\KIRO-MANU-TEAM\DERs\<NOMBRE-EPICA>\`:

| Archivo | Contenido |
|---------|-----------|
| `<nombre>.erd.json` | JSON para ERD Editor (visual) |
| `<nombre>.sql` | DDL completo PostgreSQL (CREATE TABLE, FK, INDEX, UQ) |
| `<nombre>-datos-tablas-tecnicas.sql` | INSERTs de tablas técnicas (formato DO $$ BEGIN...END $$) |

## Requisitos previos

- n8n instalado y corriendo en la misma máquina que Kiro CLI
- Kiro CLI instalado y accesible desde terminal (`kiro-cli`)
- Repo `erd-documents` clonado en `C:\Users\Usuario\Documents\devactiva\KIRO-MANU-TEAM\erd-documents`
- Acceso a Jira Cloud (API token)
- Webhook de Microsoft Teams configurado

## Configuración

### 1. Variables de entorno en n8n

| Variable | Descripción | Ejemplo |
|----------|-------------|---------|
| `TEAMS_WEBHOOK_URL` | Webhook del canal de Teams para notificaciones | `https://outlook.office.com/webhook/...` |
| `N8N_BASE_URL` | URL base de tu instancia n8n | `http://localhost:5678` |

### 2. Credenciales en n8n

| Credencial | Tipo | Uso |
|------------|------|-----|
| `Jira Cloud` | Jira Software Cloud API | Leer épicas y US |

### 3. Importar workflow

1. Abrir n8n → Settings → Import Workflow
2. Seleccionar `der-generator-jira-kiro.json`
3. Configurar credenciales y variables de entorno
4. Activar el workflow

## Uso

1. Acceder al formulario web que genera n8n al activar el workflow
2. Ingresar la Epic Key (ej: `DMSDELIVER-1703`)
3. El workflow ejecuta automáticamente
4. Revisar los archivos generados en la carpeta de output
5. Aprobar o rechazar desde Teams

## Pendientes / TODO

- [ ] Configurar credencial de Jira Cloud en n8n (API token)
- [ ] Crear webhook en Microsoft Teams (canal destino)
- [ ] Setear variables de entorno `TEAMS_WEBHOOK_URL` y `N8N_BASE_URL`
- [ ] Verificar que `kiro-cli` está en el PATH del sistema
- [ ] Verificar que el repo `erd-documents` tiene remote configurado para `git pull`
- [ ] Inicializar repo git en la carpeta `DERs/` (o incluirla en un repo existente)
- [ ] Testear flujo completo con una épica de prueba
- [ ] Ajustar timeout del nodo Kiro CLI si es necesario (actual: 10 min)
- [ ] Evaluar si agregar campo de feedback en el rechazo para regenerar con ajustes

## Paths importantes

| Path | Descripción |
|------|-------------|
| `C:\Users\Usuario\Documents\devactiva\KIRO-MANU-TEAM\erd-documents` | Repo con DERs existentes (contexto para Kiro) |
| `C:\Users\Usuario\Documents\devactiva\KIRO-MANU-TEAM\DERs` | Output de DERs generados |
| `C:\Users\Usuario\Documents\devactiva\KIRO-MANU-TEAM\DERs\README.md` | Convenciones de nomenclatura |
| `C:\Users\Usuario\Documents\devactiva\KIRO-MANU-TEAM\n8n-workflows` | Workflows de n8n |

## Convenciones (resumen)

- Tablas: snake_case, prefijos `dms_` (negocio), `acm_awr_` (técnicas), `rel_` (relaciones)
- Columnas: snake_case con prefijo de entidad
- Códigos técnicos: snake_case en inglés
- Nombres visibles: en español
- Flags: NUMERIC(1) con DEFAULT
- INSERTs técnicos: usan `udf_super_admin_user_id()`
- Target DB: PostgreSQL
