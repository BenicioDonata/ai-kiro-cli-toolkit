---
name: make-tc
description: Orquestador del flujo completo de Tarea Constructiva. Encadena los 4 pasos (analyze-us -> design-db -> generate-sql -> create-task) respetando los 2 puntos de control humanos (validacion del analisis y export manual del .png del DER). Usar cuando el usuario diga "make-tc XXXX" (XXXX = numero de epica DMSDELIVER) y quiera correr todo el flujo de punta a punta con paradas. Dominio DMS Delivery.
---

# Skill: make-tc (orquestador del flujo de Tarea Constructiva)

Invocacion: "make-tc XXXX" (XXXX = numero de epica -> DMSDELIVER-XXXX).

Este skill NO reimplementa nada: CONDUCE la cadena de los 4 skills individuales en orden,
deteniendose en los 2 puntos de control humanos. Cada paso sigue TAL CUAL su propio SKILL.md
(analyze-us, design-db, generate-sql, create-task). El orquestador solo decide cuando avanzar,
cuando parar y que verificar entre paso y paso.

## Filosofia
- Un solo comando de entrada, pero con 2 GATES humanos obligatorios (no es fire-and-forget).
- El .png del DER lo exporta el usuario a mano desde ERD Editor (no se automatiza). El orquestador
  para y lo pide; create-task lo verifica.
- Los 3 primeros pasos NO tocan Jira. Solo create-task escribe. Si algo falla antes, se corrige sin
  ensuciar Jira.
- Reutiliza el TIPO DE EPICA que define analyze-us para saltear pasos que no corresponden
  (ej. reporte-funcion no lleva DER ni .png).

## Precondicion global
- Verificar que el repo `erd-documents` este disponible en el workspace (carpeta `erd-documents/`).
  Si no, avisar y frenar (ahi se escribe el OUTPUT de los pasos 1-3).
- Verificar que la epica `DMSDELIVER-XXXX` existe en Jira (jira_get). Si no, frenar.
- Recordatorio: el repo erd-documents usa la rama `develop` (no master/main) para leer DERs existentes.

## Flujo por tramos

### Tramo 1 - Analisis  [GATE 1: humano]
1. Ejecutar el proceso completo del skill **analyze-us XXXX**. **El analisis NO se corta a mitad**: se analiza TODO (todos los bloques/US en alcance) aunque surjan consultas bloqueantes o puntos tecnicos; se registran y se sigue. Recien al final se presenta.
2. **PARAR** (recien con el analisis COMPLETO). Presentar el resumen (TIPO DE EPICA + alcance) y, AL FINAL, el listado de CONSULTAS FUNCIONALES ordenado por prioridad (BLOQUEANTES primero, luego NO BLOQUEANTES) + los PUNTOS TECNICOS a definir con el TL.
   - Consultas **BLOQUEANTES abiertas** -> NO avanzar al Tramo 2. El usuario las lleva al funcional; con las respuestas se hace **RE-ANALISIS** (relee US+meet+incorpora respuestas) para ver si cierra todo.
   - Consultas **NO BLOQUEANTES** -> se puede avanzar con el supuesto adoptado (dejarlo escrito).
   - **PUNTOS TECNICOS**: se consultan con el TL (no se deciden solos), pero no frenan el barrido; se resuelven en este cierre.
3. Avanzar al Tramo 2 SOLO tras el OK del usuario, sin consultas BLOQUEANTES abiertas y con el re-analisis confirmando que cierra.

### Tramo 2 - DER + SQL  (tras el OK del Tramo 1)
Leer el TIPO DE EPICA del ANALISIS y actuar segun corresponda:
3. Si el tipo requiere DER (`tablas-nuevas` / `mixto` / `alter con FK externa`):
   - Ejecutar el proceso del skill **design-db XXXX** (genera `*.erd.json`).
   Si el tipo es `reporte-funcion` (o `alter` sin FK externa): SALTEAR design-db (no hay DER) y avisarlo.
4. Ejecutar el proceso del skill **generate-sql XXXX** (genera `*.sql` DDL o funcion `fn_*`,
   `*-datos-tablas-tecnicas.sql` si hay precargas, y `analisis-comandos.txt`).
5. Verificar coherencia: el SQL debe reflejar el DER (cuando hay DER). Si hay incoherencias, corregir
   antes de seguir.
5b. **Validar el SQL contra Postgres** (delegado a Docker): `python scripts/validate_sql.py <ruta.sql>`
   (idem precargas y funcion fn_*). Si reporta error, corregir el .sql (y el DER si aplica) y re-validar.
   No avanzar con SQL que no valida. Si no hay Docker, avisar y continuar (red de seguridad, no bloqueo duro).

### Tramo 3 - Export del PNG  [GATE 2: humano, solo si hay DER]
6. Si se genero DER en el Tramo 2:
   - **PARAR**. Pedir al usuario: "Exporta el .png del DER desde ERD Editor a
     `erd-documents/DMSDELIVER-XXXX/` (mismo nombre que el .erd.json) y avisame cuando este listo."
   - ESPERAR confirmacion. No avanzar sin el .png (create-task lo exige).
   Si NO hay DER (reporte-funcion / alter sin FK externa): saltear este gate (no hay .png que exportar).

### Tramo 4 - Creacion en Jira  (tras confirmar el .png, si aplicaba)
7. Ejecutar el proceso completo del skill **create-task XXXX**:
   - Verifica precondiciones (analisis + DER/SQL + .png segun tipo) y FRENA si falta algo.
   - Crea DevOps (repos/scripts segun corresponda), TC + subtareas (L1-L5, sin L6), links
     (implements->US, is blocked by<-DevOps), adjuntos (por script: .png/.sql/DDP/prototipos).
8. Entregar al usuario los links de todo lo creado (TC, subtareas, DevOps) y el resumen de verificacion.

## Resumen de gates
| Gate | Cuando | Que se espera del usuario |
|------|--------|---------------------------|
| GATE 1 | Tras analyze-us | Confirmar que el alcance cierra. Si hay CONSULTAS FUNCIONALES bloqueantes: pasarlas al funcional, traer las respuestas -> se re-analiza. No se avanza con bloqueantes abiertas |
| GATE 2 | Tras design-db+generate-sql, solo si hay DER | Exportar el .png del DER a la carpeta y avisar |

## Reglas
- Entre paso y paso, verificar que el output del paso previo exista antes de invocar el siguiente
  (mismas precondiciones que cada SKILL.md). Si falta, avisar que paso rehacer y frenar.
- No saltear GATE 1 nunca. Ademas, no avanzar al Tramo 2 si hay CONSULTAS FUNCIONALES bloqueantes sin responder. GATE 2 solo se saltea si el TIPO DE EPICA no genera DER.
- **PUNTO TECNICO A DEFINIR (transversal)**: si en CUALQUIER tramo (analisis, DER o SQL) surge una decision de implementacion no resuelta por US/MEET/estandares, CONSULTARLA con el TL antes de definirla. NO decidir unilateralmente ni bajar a TC con la decision tomada. Presentar punto + opciones + recomendacion tecnica.
- No tocar Jira hasta el Tramo 4. Si el usuario aborta antes, no queda nada creado en Jira.
- Si un paso falla 2 veces por la misma causa, diagnosticar la causa raiz y explicarla en vez de reintentar igual.
- Mantener el detalle de cada paso en su propio skill: este orquestador NO duplica reglas de negocio,
  solo secuencia y verifica.

## Alternativa
Si el usuario prefiere control fino, puede correr los 4 comandos por separado
(analyze-us -> design-db -> generate-sql -> create-task). make-tc es el atajo que los encadena
con los gates. El monolito `make-tkt` queda como referencia historica.
