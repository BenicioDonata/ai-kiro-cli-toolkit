# Code Review con `dms-reviewer` - Guia de arranque

> Como iniciar una sesion de CODE REVIEW separada del flujo constructivo (dms-dev).
> El agente `dms-reviewer` es EVALUATIVO (revisa PRs), no genera TC ni tablas.

## Requisitos (una sola vez)
- El agente activo vive en `~/.kiro/agents/dms-reviewer.json` (global, fuera del repo, con tokens).
  - **YA esta creado y verificado** (reutiliza los tokens Atlassian de `dms-dev`). Si en otra maquina no existe,
    copiar `.kiro/agents/dms-reviewer.json.example` a `~/.kiro/agents/dms-reviewer.json` y reemplazar
    `TU_EMAIL_ATLASSIAN` / `TU_TOKEN_JIRA` / `TU_TOKEN_BITBUCKET` (mismos tokens que dms-dev).
  - **Guardar el .json como UTF-8 SIN BOM.** Si tiene BOM (lo agrega `Out-File -Encoding UTF8` de PowerShell 5),
    Kiro falla con `agent "dms-reviewer" not found, using "kiro_default"; invalid agent config`. El JSON es
    valido pero el BOM rompe el parseo. En PowerShell: `[System.IO.File]::WriteAllText($path, $json, (New-Object System.Text.UTF8Encoding($false)))`;
    en VS Code guardar como "UTF-8" (no "UTF-8 with BOM").
- MCP: usa Jira + Bitbucket (workspace `fordar`), igual que dms-dev.

## Arrancar la sesion
```
kiro-cli chat --agent dms-reviewer
```
Verificar con `/mcp` que `jira` y `bitbucket` esten Initialized.
(Shortcut para cambiar de agente dentro de una sesion: ctrl+shift+r.)

## Como invocar el review
- **Desde el ticket (via canonica):** `review-pr DEV-XXXX`
  - Solo tickets de DESARROLLO `DEV-XXXX` (tipo Tarea, Subtask o Bug/Error). Tienen rama/PR linkeados.
  - Los `DMSDELIVER-XXXX` (US funcionales) NO aplican: no tienen ramas/PRs (solo se vinculan por `implements`).
- **Desde el PR directo:** `review-pr <repo> <id>` (ej. `review-pr baas-offset-accounts 7`) o `review-pr <url-del-PR>`.

## Que hace (resumen del flujo)
1. Resuelve el/los PR: si es ticket -> `jira_get` (id numerico) -> dev-status API -> ramas/PRs. Revisa TODOS los PR OPEN.
   - `develop -> stage` = pase STAGE (DDP_STAGE). `stage -> master` = pase PROD (DDP_PROD/DDP_MASTER). MERGED/DECLINED = informativos.
2. Trae `diffstat` primero (para diffs grandes/scaffolding: excluye composer.lock/vendor/node_modules/assets).
3. Clasifica (BAAS/MFE/batch/SQL/mixto) y aplica el checklist (`.kiro/steering/checklist-code-review.md`).
4. Valida DDP si hay `.sql` a ejecutar (todo .sql adjunto debe estar en el DDP, en orden, idempotente).
5. Review funcional si hay US/TC (contra criterios de aceptacion).
6. Emite informe: BLOQUEANTE / SUGERENCIA / NIT + veredicto (APROBAR / APROBAR CON SUGERENCIAS / CAMBIOS REQUERIDOS).

## GATE HUMANO (clave)
- Por defecto **NO escribe en Bitbucket**. Entrega el informe y espera tu OK explicito para publicar comentarios,
  aprobar o pedir cambios. Igual criterio que "los 3 primeros pasos del flujo constructivo no tocan Jira".

## Reglas de calibracion ya aplicadas (verificadas con DEV-4216)
- **Preexistente != introducido por el PR:** un problema que ya estaba en el codigo (no lo toca el PR) NO bloquea
  un bugfix acotado; se marca como deuda/observacion. Solo bloquea lo que el PR agrega/rompe.
- **No asumir patron de una capa en otra:** el error-handling de un MFE puede diferir del BAAS; verificar el patron
  del propio repo (Actions vecinos) antes de bloquear por una regla de otra capa.

## Integraciones opcionales (Fase 2, hoy NO configuradas - graceful degradation)
- **SonarQube:** si se suma el MCP, new code en ERROR = BLOQUEANTE. Hoy: documentar "no verificado".
- **CloudBeaver MCP:** para verificar si un `.sql` del DDP ya corrio en STAGE (evita re-ejecutar / detecta drift).
  Solo CloudBeaver Enterprise/AWS/GCP. Hoy: documentar "ejecucion en STAGE no verificada".

## Archivos de la extension de review
| Archivo | Rol |
|---------|-----|
| `~/.kiro/agents/dms-reviewer.json` | Agente activo (global, con tokens) |
| `.kiro/agents/dms-reviewer.json.example` | Plantilla del agente (sin secretos) |
| `.kiro/skills/review-pr/SKILL.md` | El skill (proceso completo) |
| `.kiro/steering/checklist-code-review.md` | Reglas evaluativas + DDP + formato de informe (bajo demanda) |
| steering NUCLEO (proyecto-dms, config-TC, mapa-servicios) | Base de las reglas (auto-cargado) |
