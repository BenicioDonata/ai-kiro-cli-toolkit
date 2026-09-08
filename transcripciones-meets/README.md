# Transcripciones de Meets (refinamiento)

Directorio para dejar las transcripciones de las reuniones de refinamiento de cada epica.

## Convencion de nombre

```
MEET-DMSDELIVER-XXXX.doc
MEET-DMSDELIVER-XXXX.docx
```

Donde `XXXX` es el numero de la epica funcional (DMSDELIVER-XXXX).

## Como lo usa el flujo

- El skill `analize-us` (paso 1 del flujo) mira ESTE directorio al analizar una epica:
  - Si encuentra `MEET-DMSDELIVER-XXXX.doc` o `.docx` -> lo lee y lo suma como **contexto de refinamiento**
    (el porque, alcance, casos borde, aclaraciones de como se cargan los campos). Triangula: US (fuente de
    verdad del modelo) + MEET (porque/alcance) + DER existentes + repos/MAPA_SERVICIOS.
  - Si NO lo encuentra -> continua el analisis SIN meet (no frena), avisando que no habia transcripcion.
- En un **re-analisis** de una epica ya analizada: `analize-us` vuelve a leer las US de Jira (por si cambiaron)
  y vuelve a mirar este directorio (por si se dejo la meet que antes no estaba).

## Notas

- Es un `.doc`/`.docx` (HTML exportado o Word). Se extrae con el mismo mecanismo que las US.
- Si la meet CONTRADICE una US o el estandar de dominio de datos, se marca la discrepancia (no se aplica a ciegas).
- Este directorio es local (transcripciones de trabajo). No versionar transcripciones sensibles si no corresponde.
