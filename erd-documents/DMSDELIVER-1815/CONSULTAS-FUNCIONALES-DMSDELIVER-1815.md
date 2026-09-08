# CONSULTAS FUNCIONALES - DMSDELIVER-1815 - Repuestos: Emision de Facturas

> Dudas para el funcional detectadas durante el analisis. Numeradas y clasificadas BLOQUEANTE / NO BLOQUEANTE.
> Con las respuestas cargadas (campo "Respuesta del funcional") se RE-ANALIZA lo que cambie.

## Consulta 1 - Tabla de comprobantes: unificacion repuestos / cliente / proveedor  [BLOQUEANTE]
- **US/origen:** DMSDELIVER-1816 (Acceso al modulo) + 1841/1842/1843 (Factura cabecera/detalle/totales). Panel US-1816: "todos los comprobantes... se almacenan en la misma tabla... tambien los generados por Transferencias de Saldos".
- **Duda:** Cuando se penso la tabla de "comprobantes de repuestos" (mapeada en la epica DEV-1055 como `dms_spare_part_invoices` / `baas-spare-part-invoices`, aun sin implementar), se penso UNIFICARLA con los comprobantes EMITIDOS a CLIENTE (toda la facturacion de venta: repuestos + unidades + servicios)? O son tablas distintas?
  - Es decir: la factura de venta de repuestos de esta epica, ¿va en `dms_spare_part_invoices` (nombre reservado, especifico repuestos) o en una tabla generica de comprobantes emitidos a cliente (ej. de venta, que a futuro reciba unidades y servicios)?
- **Contexto de tablas conocidas:**
  - PROVEEDORES (compras) = `dms_supplier_invoices` (+ details/perceptions/installments), BAAS `baas-supplier-invoices` (epica 1055). Ahi caen tambien los comprobantes DB/CR de Transferencias de Saldos de proveedor.
  - REPUESTOS (reservado, sin implementar) = `dms_spare_part_invoices` (+ items), BAAS `baas-spare-part-invoices`.
  - CLIENTE/VENTA = la que define esta epica 1815 (aun sin nombre confirmado).
- **Por que importa (BLOQUEANTE):** define la tabla nucleo de todo el Bloque 2 (cabecera + detalle + percepciones + cuotas). Si es unificada para toda la venta, el nombre/estructura debe ser generico (no "spare_part"); si es especifica de repuestos, se usa el nombre reservado. Tambien define como se relaciona con la tabla de Transferencias de Saldos de cliente (que hoy no existe - ver mapa 1807, US-1809 bloqueada).
- **Opciones / recomendacion tecnica:**
  - (A) Reutilizar `dms_spare_part_invoices` (alineado al nombre reservado en 1055, especifico repuestos).
  - (B) Tabla generica de comprobantes emitidos a cliente (ej. comprobantes de venta), pensando en unidades/servicios futuros (alineado a la vision de la MEET de "una misma tabla").
  - Recomendacion tecnica: definir con el funcional la INTENCION de unificacion antes de nombrar/modelar. Si la vision es una sola tabla para toda la facturacion de venta, conviene (B) con nombre generico; el "comprobante de repuestos" seria un caso de uso, no una tabla propia.
- **Respuesta del funcional (RESUELTA 07/09):** Clara lo penso como **DOS TABLAS DISTINTAS**. La factura de venta de REPUESTOS de esta epica va en su propia tabla (opcion A): se implementa `dms_spare_part_invoices` (+ detalle/percepciones/cuotas), nombre reservado en 1055. NO se unifica con una tabla generica de cliente; los comprobantes de unidades/servicios iran en sus propias tablas a futuro. CONCLUSION: tabla nucleo = `dms_spare_part_invoices` (cabecera) + `dms_spare_part_invoice_items` (detalle) + subtablas de percepciones y cuotas. Desbloquea el Bloque 2. RESUELTA.

---

## Consulta 2 - Formulas de Totales (US-1843, C4/C5/C7)  [NO BLOQUEANTE]
- **US/origen:** DMSDELIVER-1843 (Factura - Totales), criterios C4, C5, C7.
- **Duda:** las formulas de la US no cierran contablemente:
  - C4 Monto IVA 21% = Sum[ (Precio o Costo) * (100 - Alicuota) * Cantidad ] de lineas con Alicuota=21%.
  - C5 Monto IVA 10.5% = idem para 10.5%.
  - C7 Subtotal con Descuento = Subtotal sin Descuento * (100 - Descuento%).
  - Contablemente el IVA deberia ser base * Alicuota/100 (21% -> *0.21, no *79) y el descuento Subtotal * (1 - Descuento/100) (10% -> *0.90, no *90).
- **Por que importa:** afecta el calculo de montos de la factura (no el modelo de datos). Si se aplica la formula literal, los montos quedan absurdos.
- **Pregunta:** Se confirma que es un error de redaccion y se aplica el calculo contable estandar (base * Alicuota/100 para IVA; Subtotal * (1 - Descuento/100) para descuento), o hay una interpretacion/convencion distinta?
- **Recomendacion tecnica:** aplicar el criterio contable correcto y validar. Es un ajuste de formula aislado, NO cambia el modelo de datos -> NO BLOQUEANTE para el DER/SQL.
- **Respuesta del funcional (RESUELTA 07/09):** Clara corrigio la US-1843 y adjunto `Ejemplo totales Factura emitida.xlsx` (copiado en la carpeta de la epica). Formulas CONFIRMADAS por el Excel (fuente de verdad):
  - **Monto IVA (por linea) = Base × Alícuota / 100** (ej. 200 × 21/100 = 42). [OJO: el texto de C4 en la US quedo como "(100 / Alicuota)" que NO es correcto; el Excel manda -> implementar `Base * Alicuota/100`. Avisar a Clara para corregir el texto de C4/C5.]
  - Neto Gravado = suma de Bases (Subtotal sin impuesto) de lineas con IVA > 0 (Grava=true).
  - Neto No Gravado = suma de Bases de lineas con IVA = 0 (Grava=false).
  - Monto IVA 21% = suma de Montos IVA de lineas con Alicuota 21%. Monto IVA 10,5% = idem 10,5%.
  - **Subtotal sin Descuento = Neto Gravado + Neto No Gravado + Monto IVA 21% + Monto IVA 10,5%.**
  - **Subtotal con Descuento = Subtotal sin Descuento × (100 − Descuento%) / 100** (= × (1 − desc/100); con 40% -> × 0,60). [Clara agrego el /100 que faltaba.]
  - **Total = Subtotal con Descuento + Percepción IVA + Percepción IIBB** (Clara SACO los montos de IVA de la formula del Total, porque ya estan incluidos en el Subtotal sin Descuento -> evita duplicar el IVA). VERIFICAR la formula final del Total en la US actualizada (se trunco al leer).
  - CONCLUSION: se implementa segun el Excel. RESUELTA.

---

## Consulta 3 - Forma de Ingreso: flag vs extensible (US-1842)  [NO BLOQUEANTE]
- **US/origen:** DMSDELIVER-1842 (Detalle de Factura), campo "Forma de Ingreso" (valores Repuestos / Descriptiva).
- **Duda:** se modela como flag binario `voucher_detail_entry_type_flag` (0=Repuestos / 1=Descriptiva). ¿Estos dos valores quedan FIJOS o podrian extenderse a futuro (una 3ra forma de ingreso)?
- **Por que importa:** si quedan fijos -> flag NUMERIC(1) es correcto. Si pueden extenderse -> conviene tabla tecnica `acm_awr_...entry_types` (selector = FK). Cambia el modelo del detalle.
- **Recomendacion tecnica:** por ahora flag (la US no lo declara "selector" y son 2 valores). Si el funcional confirma que puede extenderse, migrar a tabla tecnica antes de bajar a TC.
- **Respuesta del funcional (RESUELTA 07/09):** el funcional confirma que **puede sumar mas valores a futuro** -> NO es flag, es **tabla tecnica** `acm_awr_spare_part_invoice_entry_types` (o el nombre que se defina) con precarga de los 2 valores actuales (Repuestos / Descriptiva) + su BAAS de lectura. El detalle del comprobante lleva FK a esta tabla. RESUELTA.

---
