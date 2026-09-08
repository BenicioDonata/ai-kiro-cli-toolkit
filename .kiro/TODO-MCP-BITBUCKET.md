# TODO - Sumar MCP de Bitbucket (org fordar)

> Estado: PLANIFICADO (no iniciado). Retomar en una sesion dedicada.
> Objetivo: que Kiro consulte los repos de Bitbucket on-demand en vez de clonarlos localmente.

## Motivacion

Hoy, para que Kiro mapee un servicio hay que clonarlo en `repos/`. Todos los repos
(BAAS/MFE + `erd-documents`) viven en `bitbucket.org/fordar/`. Un MCP de Bitbucket con acceso
a la org `fordar` permitiria:
- Dejar de clonar manualmente -> `repos/` deja de crecer (se puede vaciar).
- Sacar `erd-documents/` del working dir local (es `bitbucket.org/fordar/erd-documents`, se consulta por MCP).
- Habilitar a futuro `make-code-review` (traer diffs/PRs de fordar).

Verificado (03/09): `erd-documents` remote = https://manuel.contrera@bitbucket.org/fordar/erd-documents.git

## Bloqueante / realidad

- NO existe un MCP de Bitbucket OFICIAL de Kiro (la doc solo documenta git/github/slack/figma/atlassian).
- Opciones:
  1. Server MCP de Bitbucket de la COMUNIDAD (stdio) agregado en `.kiro/agents/dms-dev.json` (mcpServers) con app password por env var. Requiere elegir uno confiable/mantenido.
  2. Atlassian MCP remoto (oficial, OAuth) - verificar si cubre Bitbucket Cloud con lectura de archivos de repos (esta mas orientado a Jira/Confluence).

## Requisitos antes de montar (lado usuario)

1. Verificar modo REGISTRY: correr `/mcp list` en el TUI.
   - Si permite agregar servers custom -> podemos usar un server de comunidad.
   - Si muestra lista fija del admin -> solo se puede usar lo que habilito la org (pedir al admin).
2. Generar App Password de Bitbucket (Bitbucket -> Personal settings -> App passwords) con permiso de LECTURA de repos. NO pegarlo en chat; se referencia por variable de entorno (ej. $BITBUCKET_TOKEN).

## Pasos de implementacion (cuando se retome)

1. Elegir el server MCP (comunidad vs Atlassian) segun resultado de `/mcp list`.
2. Agregar el server a `.kiro/agents/dms-dev.json` en `mcpServers` (stdio o remoto), credencial por env var.
3. Probar: pedir a Kiro que liste y lea un archivo de un repo de fordar por MCP (ej. un Model de baas-partners).
4. Validar que funciona ANTES de borrar nada local.
5. Una vez validado:
   - Vaciar / dejar de usar `repos/` (backup previo por las dudas).
   - Sacar `erd-documents/` del working dir local (queda accesible por MCP).
6. Actualizar el steering (`proyecto-dms.md`) y el skill `make-tkt`: el mapeo de repos pasa a ser
   "consultar por MCP de Bitbucket" en vez de "clonar en repos/".

## Impacto en la estructura de carpetas (pendiente relacionado)

- Si el MCP funciona, `repos/` y `erd-documents/` salen del working dir -> simplifica la reestructuracion
  de carpetas que quedo pendiente. Por eso conviene resolver el MCP ANTES de decidir el renombrado grande.

## Relacion con otros pendientes

- Reestructuracion de carpetas: EN PAUSA (se hizo solo Fase 0 = limpieza de temporales + .gitignore).
- make-code-review: sin definir aun; depende de este MCP para traer diffs/PRs.
