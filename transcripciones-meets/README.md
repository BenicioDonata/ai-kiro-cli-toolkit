# Transcripciones de Meets (refinamiento)

Directorio para dejar las transcripciones de las reuniones de refinamiento de cada epica.

## Convencion de nombre

```
MEET-DMSDELIVER-XXXX.doc(x)            <- epica con UNA sola meet (caso simple)
MEET-DMSDELIVER-XXXX-<sufijo>.doc(x)   <- epica con VARIAS meets (refinamiento en tandas)
```

Donde `XXXX` es el numero de la epica funcional (DMSDELIVER-XXXX).

### Regla de nombrado (multi-tanda) - IMPORTANTE

Cuando una epica se refina en **varias reuniones** (algo comun: el refinamiento suele venir de a tandas),
se deja **una transcripcion por reunion**, con un **sufijo libre** para no pisar la anterior:

- Si es la **unica** meet de la epica -> **sin sufijo**: `MEET-DMSDELIVER-1815.docx`.
- Si hay **varias** -> agregar sufijo descriptivo: `-A`, `-B`, `-C` (orden cronologico) o mejor la fecha
  (`-2026-09-08`) o las US cubiertas (`-US1817-1873`). Ej: `MEET-DMSDELIVER-1815-A.docx`, `MEET-DMSDELIVER-1815-B.docx`.
- **NUNCA borrar una meet vieja.** Cada tanda es contexto historico (el porque de como se modelo esa parte).

**El sufijo es SOLO una etiqueta** para agrupar/ordenar y no pisar archivos. **No carga logica oculta:**
el flujo NO deduce alcance ni "cuantas tandas deberian existir" a partir de la letra. Podes usar `-A/-B/-C`
por comodidad, pero el flujo no depende de que la secuencia sea perfecta ni de que no falte una letra.

## Como lo usa el flujo

- **`analyze-us`** (primer analisis) y **`review-us`** (re-revision/ampliacion) miran ESTE directorio y leen
  **TODAS** las transcripciones que matcheen el patron `MEET-DMSDELIVER-XXXX*.doc(x)` (con y sin sufijo).
  Las triangulan todas como contexto de refinamiento (US = fuente de verdad del modelo; MEET = el porque/alcance).
- **Que US se refinaron NO se deduce de la meet, se deduce de Jira** (estado de las US: `Ready To Develop`).
  La meet aporta el porque/casos borde de esas US, no la lista.
- El analisis registra explicitamente **que meets leyo** (lista de archivos), para que quede trazado en texto.
- Si NO hay ninguna meet -> el analisis continua SIN meet (no frena), avisando.

### Cuando usar review-us

Si la epica YA fue analizada y bajada a una Tarea Constructiva, y llega una **meet nueva** (otra tanda) o
**US que recien pasaron a Ready To Develop**, usar **`review-us XXXX`** (no `analyze-us`): detecta el delta
(comparando Jira contra el analisis previo) y lo baja AMPLIANDO la TC existente, sin rehacer lo ya hecho.

## Notas

- Es un `.doc`/`.docx` (HTML exportado o Word). Se extrae con el mismo mecanismo que las US.
- Si la meet CONTRADICE una US o el estandar de dominio de datos, se marca la discrepancia (no se aplica a ciegas).
- Este directorio es local (transcripciones de trabajo). No versionar transcripciones sensibles si no corresponde.
