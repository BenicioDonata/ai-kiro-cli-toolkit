# Setup de credenciales MCP (Jira + Bitbucket) — Kiro CLI

Guia paso a paso para que cada dev configure los servidores MCP de **Jira** y **Bitbucket**
en Kiro CLI, SIN versionar secretos.

> **Metodo real (Plan C, verificado 03/09):** cuando se arranca Kiro con `--agent dms-dev`,
> la CLI **NO** interpola `${VAR}` ni levanta el `mcp.json` global. La unica forma que
> funciona es tener el agente **activo** en tu carpeta GLOBAL de Kiro
> (`~/.kiro/agents/dms-dev.json`), fuera del repo, con el bloque `mcpServers` y los
> **tokens reales hardcodeados**. El repo solo trae la plantilla
> `.kiro/agents/dms-dev.json.example` (con placeholders, sin secretos), que cada dev
> copia y completa con sus propios tokens.
>
> Los intentos previos con `${VAR}` + `mcp.json` global + "Mcp Approved Env Vars"
> **NO funcionaron** con `--agent` y quedan descartados.

---

## 0. Requisitos

- **Node.js / npx** instalado (los servers MCP se bajan con `npx -y`).
  Verificar: `node -v` y `npx -v`.
- Cuenta de Atlassian con acceso al site **devactiva** (`https://devactiva.atlassian.net`)
  y al workspace de Bitbucket **fordar**.

---

## 1. Generar los tokens de Atlassian

Atlassian **no permite** un solo token con scopes de Jira **y** Bitbucket a la vez,
asi que se generan **dos tokens** (uno para cada producto).

Ir a: https://id.atlassian.com/manage-profile/security/api-tokens
-> boton **"Create API token with scopes"** (la variante CON scopes, no el simple).

### Token 1 — Jira

- Nombre sugerido: `kiro-mcp-jira`
- Producto: **Jira**
- Scopes:
  - `read:jira-work`
  - `write:jira-work`
  - `read:jira-user`
- Copiar el token (`ATATT...`). **Se ve una sola vez.**

### Token 2 — Bitbucket

- Nombre sugerido: `kiro-mcp-bitbucket`
- Producto: **Bitbucket**
- Scopes:
  - `read:repository:bitbucket`
  - `read:workspace:bitbucket`
  - `read:pullrequest:bitbucket`
  - `write:pullrequest:bitbucket`  (necesario para comentar/aprobar PRs)
- Copiar el token (`ATATT...`).

> Si mas adelante se quiere que el agente **pushee codigo** (no solo revisar PRs),
> agregar `write:repository:bitbucket` al token de Bitbucket. Por defecto NO se incluye
> (menor riesgo: el agente puede revisar y comentar, pero no modificar codigo).

---

## 2. Crear tu agente global con los tokens

El agente ACTIVO debe vivir **fuera del repo**, en tu carpeta global de Kiro.

1. Copiar la plantilla del repo a tu carpeta global:
   - **Origen (en el repo):** `.kiro/agents/dms-dev.json.example`
   - **Destino (tu maquina):** `C:\Users\<TU_USUARIO>\.kiro\agents\dms-dev.json`

   > Si la carpeta `~/.kiro/agents/` no existe todavia, crearla primero. En PowerShell:
   > ```powershell
   > New-Item -ItemType Directory -Force -Path "$HOME\.kiro\agents"
   > Copy-Item ".kiro\agents\dms-dev.json.example" "$HOME\.kiro\agents\dms-dev.json"
   > ```

2. Abrir el destino (`~/.kiro/agents/dms-dev.json`) y reemplazar los placeholders del
   bloque `mcpServers` por tus valores reales:

   | Placeholder | Reemplazar por |
   |-------------|----------------|
   | `TU_EMAIL_ATLASSIAN` (en ambos servers) | tu email de Atlassian |
   | `TU_TOKEN_JIRA` (server `jira`) | el token del **Paso 1 - Token 1 (Jira)** |
   | `TU_TOKEN_BITBUCKET` (server `bitbucket`) | el token del **Paso 1 - Token 2 (Bitbucket)** |

   El resto del archivo (prompt, resources, tools, shortcut) se deja tal cual.

> **Nota tecnica:** el server de Bitbucket internamente lee la variable
> `ATLASSIAN_API_TOKEN`. En el bloque `bitbucket` esa key debe llevar el token de
> **Bitbucket** (no el de Jira). Cada server corre en su propio proceso, sin conflicto.

> **Precedencia de agentes:** si existe un `dms-dev.json` DENTRO del repo
> (`.kiro/agents/`), gana sobre el global y como no trae `mcpServers` te deja con 0 MCP.
> Por eso en el repo solo debe existir el `.example`, nunca el `dms-dev.json` real.

---

## 3. Arrancar Kiro con el agente

Desde la raiz del toolkit:

```
cd C:\ruta\donde\clonaste\kiro-cli-toolkit
kiro-cli chat --agent dms-dev
```

O dentro de una sesion: `/agent dms-dev` (o el atajo `Ctrl+Shift+D`).

> El primer arranque baja los servers con `npx -y` (tarda unos segundos la primera vez).

---

## 4. Verificar que funciona

1. En Kiro: comando `/mcp` -> `jira` y `bitbucket` deben aparecer **Initialized**.
2. Prueba de lectura Jira: pedirle al agente que lea un ticket
   (ej. `DMSDELIVER-1807`) — deberia devolver summary/status.
3. Prueba de lectura Bitbucket: pedirle que lea un repo del workspace `fordar`
   (ej. `baas-partners`) — deberia devolver datos del repo.
4. (Opcional) Prueba de escritura Jira: comentar en un ticket de prueba y borrar el comentario.

Si algo falla, ver Troubleshooting.

---

## Troubleshooting

| Sintoma | Causa probable | Solucion |
|---------|----------------|----------|
| `/mcp` muestra 0 servers | Hay un `dms-dev.json` dentro del repo que gana sobre el global | Borrar/renombrar el del repo; dejar solo el `.example`. El activo va en `~/.kiro/agents/` |
| `/mcp` no muestra jira/bitbucket | El agente global no tiene bloque `mcpServers` | Verificar que copiaste el `.example` completo (incluye `mcpServers`) |
| Token aparece como `TU_TOKEN_*` y falla auth | No reemplazaste los placeholders | Editar `~/.kiro/agents/dms-dev.json` con los tokens reales |
| Bitbucket: `API Token provided has no Bitbucket scopes` (401) | El token de Bitbucket no tiene scopes de Bitbucket | Regenerar Token 2 con los scopes `*:bitbucket` |
| Jira 401/403 | Token de Jira vencido o sin scopes | Regenerar Token 1 |
| `npx` no encontrado | Node no instalado o no en PATH | Instalar Node.js |

---

## Seguridad — reglas del equipo

- El agente **activo con tokens** vive SOLO en `~/.kiro/agents/dms-dev.json` (fuera del repo).
- En el repo **nunca** hay tokens: solo `dms-dev.json.example` con placeholders.
- El `.gitignore` ignora `credenciales-jira.json` y temporales. El `.example` SI se versiona.
- Si un token se expuso alguna vez (commit, archivo compartido, chat),
  **revocarlo y regenerarlo** en https://id.atlassian.com/manage-profile/security/api-tokens
- Cada dev usa su propia cuenta/tokens (trazabilidad de quien hace que en Jira/Bitbucket).

---

## Nota: scripts PowerShell y `credenciales-jira.json`

Los MCP cubren lectura/escritura de datos en Jira y Bitbucket. Pero los **binarios**
(adjuntar `.png`/`.sql`/`.docx`, descargar prototipos, generar el DDP) siguen por script
PowerShell, que usa el archivo `credenciales-jira.json` de la raiz del toolkit:

```json
{
  "jira_email": "tu-email@devactiva.net",
  "jira_api_token": "ATATT...token-de-jira",
  "jira_base_url": "https://devactiva.atlassian.net"
}
```

- Este archivo esta **ignorado por git** (no se versiona).
- Puede reutilizar el mismo token de Jira del Paso 1.
- `scripts/jira-utils.ps1` lo resuelve de forma portable (relativo a su ubicacion),
  asi que funciona sin importar donde clonaste el repo.

---

## Segundo agente: `dms-reviewer` (code review)

Ademas del agente constructor `dms-dev`, la suite tiene un agente REVISOR de PRs, `dms-reviewer`
(evaluativo, no genera TC). Se configura igual que `dms-dev` (Plan C):
- Copiar `.kiro/agents/dms-reviewer.json.example` -> `~/.kiro/agents/dms-reviewer.json` (global) y
  reemplazar los placeholders con los **mismos tokens Atlassian** que `dms-dev` (misma cuenta).
- Arrancar en su propia sesion: `kiro-cli chat --agent dms-reviewer`.
- Guia de uso completa: **`.kiro/CODE-REVIEW-ARRANQUE.md`**.

> **IMPORTANTE - encoding del .json (aplica a dms-dev y dms-reviewer):** guardar el archivo como
> **UTF-8 SIN BOM**. Si se genera con PowerShell 5 (`Out-File -Encoding UTF8` agrega BOM) o un editor
> que mete BOM, Kiro rechaza el config con `invalid agent config: <archivo>.json / agent not found,
> using kiro_default` (el JSON es valido, pero el BOM inicial rompe el parseo). Para PowerShell usar
> `[System.IO.File]::WriteAllText($path, $json, (New-Object System.Text.UTF8Encoding($false)))`, o en
> VS Code elegir "UTF-8" (no "UTF-8 with BOM") al guardar.

Se recomienda usarlo en una **sesion separada** del flujo constructivo, para no mezclar contextos
(construir TC vs revisar PRs).

---

## Resumen de archivos

| Archivo | Ubicacion | Versionado? | Contiene secretos? |
|---------|-----------|-------------|--------------------|
| `dms-dev.json` (activo) | `~/.kiro/agents/` (global, por dev) | No | Si (tokens reales) |
| `dms-dev.json.example` | `.kiro/agents/` (repo) | Si | No (placeholders) |
| `credenciales-jira.json` | raiz del toolkit (por dev) | No | Si (token de Jira) |
