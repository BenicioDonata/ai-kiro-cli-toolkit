# ANALISIS - DMSDELIVER-1815 - Repuestos: Emision de Facturas

> Estado: EN PROGRESO (analisis por bloques). Generado por analize-us.
> Fuentes: US de Jira (16 hijas) + MEET de refinamiento (transcripciones-meets/MEET-DMSDELIVER-1815.docx, 04/09) + mapa de servicios + repos por MCP.

## TIPO DE EPICA: **mixto**
- Tablas nuevas (CREATE TABLE): tabla tecnica de condiciones de cobro + su tabla de tipos de vencimiento; listados 1:N de percepciones (cliente y empresa); tabla de comprobantes/factura (cabecera-detalle).
- ALTER sobre tablas existentes: dms_partners (cliente, datos fiscales), empresa (companies), sucursales (branches), remito de egreso (albaran/egreso).
- Logica de calculo compleja (percepciones IVA/IIBB, punto de venta, integracion padron IIBB) -> logica interna del/los BAAS.
- Es la PRIMERA funcionalidad de facturacion; la funcional (MEET) avisa que gran parte se REUTILIZARA en facturacion de unidades y servicios.

## ALCANCE (confirmado por MEET 04/09)
- Refinado HOY: ampliaciones/config (5 US) + nucleo de factura + emision en CUENTA CORRIENTE + calculos (percepciones, punto de venta).
- **NO refinado del todo** (estado To Be Approved): 1873 (Factura Contado) y 1817 (Factura desde Orden de Venta). La MEET dice que factura contado "cambian dos datos de la cabecera" y desde orden de venta es "otra forma de generar el mismo dato" -> se veran el martes siguiente. => Posible consulta/nota de alcance: confirmar si 1817/1873 entran en esta TC o se difieren.
- Notas de credito/debito: FUERA de esta epica (otra epica/semana, ya aprobada aparte segun MEET).

## Las 16 US
| US | Titulo | Estado | Bloque |
|----|--------|--------|--------|
| 1833 | Condiciones de Cobro en Cuenta Corriente | Ready To Develop | 1 (config) |
| 1840 | Ampliar datos Partner Cliente | Ready To Develop | 1 (ampliacion) |
| 1851 | Ampliacion del Formulario Empresa | Ready To Develop | 1 (ampliacion) |
| 1852 | Ampliacion del Formulario Sucursales | Ready To Develop | 1 (ampliacion) |
| 1861 | Ampliacion del Formulario Remito de Egreso | Ready To Develop | 1 (ampliacion) |
| 1816 | Acceso al modulo | Ready To Develop | 1/2 |
| 1841 | Factura - Cabecera | Ready To Develop | 2 (nucleo) |
| 1842 | Factura - Detalle de Factura | Ready To Develop | 2 (nucleo) |
| 1843 | Factura - Totales | Ready To Develop | 2 (nucleo) |
| 1845 | Calculo de Percepciones de IVA | Ready To Develop | 2 (calculo) |
| 1846 | Calculo de Percepciones de IIBB | Ready To Develop | 2 (calculo) |
| 1848 | Calculo de Punto de Venta | Ready To Develop | 2 (calculo) |
| 1818 | Emision Facturas en Cuenta Corriente | Ready To Develop | 3 (emision) |
| 1873 | Emision Facturas en Contado | To Be Approved | 3 (emision) |
| 1817 | Emision Facturas desde Orden de Venta | To Be Approved | 3 (emision) |
| 1853 | Generar Remito de Egreso desde Factura | Ready To Develop | 3 (emision) |

---

## BLOQUE 1 - Fundacional (config + ampliaciones)

### US-1833 - Condiciones de Cobro en Cuenta Corriente  [tabla tecnica nueva]
- Tabla nueva `acm_awr_collection_conditions` (admin). Menu Admin > Comprobantes (agrupador YA existe, epica 1055) -> nuevo subitem.
- Selector "Tipo de Vencimiento" (Fecha Factura / Quincena) -> **tabla tecnica** `acm_awr_collection_condition_due_types` con precarga (DECISION TL: tabla tecnica, no flag).
- Campos: code VARCHAR(50) UQ (C5, no editable en update C8), description, installments_flag NUMERIC(1); si cuotas=true: advance_percentage NUMERIC(18,2) + installments_qty INTEGER + due_every INTEGER (dias); si cuotas=false: due_type_id (FK due_types) + days_qty INTEGER; active_flag NUMERIC(1) def 1. Auditoria acm_awr_.
- Validaciones: campos condicionales por installments_flag (C6); numericos no negativos (C7).
- Servicios: `baas-lookup-collection-conditions` + `mfe-admin-lookup-collection-conditions`. + BAAS lectura para el tipo de vencimiento (`baas-lookup-collection-condition-due-types`).
- CRUD: create/read/find/update. Borrado logico (active_flag).

### US-1840 - Ampliar Partner Cliente  [ALTER dms_partners + tabla detalle 1:N]
- ALTER `dms_partners`: `partner_iva_perception_flag` NUMERIC(1) def 0 (Percepcion de IVA, exclusivo cliente).
- Tabla nueva 1:N `dms_partner_iibb_perceptions` (Listado Percepciones de IIBB del cliente):
  - FK dms_partners; FK impuesto IIBB (tabla Impuestos filtrada por Tipo=IIBB, fuente externa); exento_flag NUMERIC(1) def 0; convenio_multilateral_flag NUMERIC(1) def 0.
  - Permite agregar/eliminar filas (C4). Editable en edicion del cliente (C5).
- Modifica: `baas-partners` + `mfe-partners`. Impuestos via `baas-lookup-tax-codes`/`baas-lookup-tax-types`.
- Nota: los datos fiscales son EXCLUSIVOS de cliente (aunque partner sirve cliente/proveedor) -> el front los muestra solo para cliente.

### US-1851 - Ampliacion Empresa  [ALTER acm_awr_company + 2 listados 1:N nuevos]
- Tabla empresa = **`acm_awr_company`** (BAAS `baas-lookup-companies`, MFE `mfe-admin-lookup-companies`) [DEFINIDO TL].
- ALTER `acm_awr_company`: `company_iibb` VARCHAR (alfanumerico), `company_activity_start_date` DATE, `company_iva_perception_agent_flag` NUMERIC(1) def 0, `company_iibb_perception_agent_flag` NUMERIC(1) def 0.
- Listado Percepcion IVA (1:N, visible/oblig si iva_perception_agent_flag=true, C4): tabla nueva **`acm_awr_company_iva_perceptions`** (config de instancia -> acm_awr_ [DEFINIDO TL]) -> FK acm_awr_company + FK impuesto IVA (Impuestos Tipo=IVA) + minimum_amount NUMERIC(18,2) + perception_percentage NUMERIC(5,2).
- Listado Jurisdicciones IIBB (1:N, visible/oblig si iibb_perception_agent_flag=true, C5): tabla nueva **`acm_awr_company_iibb_jurisdictions`** (acm_awr_ [DEFINIDO TL]) -> FK acm_awr_company + FK impuesto IIBB + minimum_amount NUMERIC(18,2) + alicuota_type_id (FK tabla tecnica "Fija"/"Padron") + default_alicuota NUMERIC(5,2) (solo si tipo=Padron).
- Selector "Tipo de Alicuota" (Fija/Padron) -> **tabla tecnica** `acm_awr_iibb_alicuota_types` (mismo criterio TL). Precarga Fija/Padron.
- Nota (panel US): la alicuota fija se define en Maestro de Instancias > Impuestos.
- Modifica: `baas-lookup-companies` + `mfe-admin-lookup-companies` [DEFINIDO TL].

### Puntos tecnicos del Bloque 1 (a definir con TL)
- (RESUELTO) Selectores de 2 valores nombrados (Fecha Factura/Quincena; Fija/Padron) -> tabla tecnica, no flag.
- (RESUELTO) Tabla de empresa = acm_awr_company; baas-lookup-companies; mfe-admin-lookup-companies.
- (RESUELTO) Listados 1:N de empresa -> prefijo acm_awr_ (son tablas de configuracion de instancia).

### US-1852 - Ampliacion Sucursales  [ALTER acm_awr_branches]
- ALTER `acm_awr_branches` (ya en mapa, baas-lookup-branches): `branch_locality` VARCHAR, `branch_province_id` FK a provincias (acm_awr_provincia, baas-lookup-provinces - fuente externa), `branch_postal_code` VARCHAR (numerico pero admite iniciar en 0 -> VARCHAR para preservar ceros), `branch_email` VARCHAR (validar formato email: un arroba + min un punto).
- Editable en creacion y edicion (C2); obligatorios con mensaje claro (C3).
- Modifica: baas-lookup-branches + mfe (verificar mfe de sucursales por MCP).
- **NOTA coordinacion (MEET):** existe otra HU (DMSDELIVER-1715) que tambien amplia el formulario de sucursales, en curso. Posible solapamiento -> avisar para trabajar en paralelo/coordinar. NO es bloqueante.

### US-1861 - Ampliacion Remito de Egreso  [ALTER remito egreso: cabecera + lineas + listado 1:N]
- Tabla remito de egreso = verificar nombre real por MCP (mapa: dms_albaran / dms_albaran_lines para remitos; confirmar que el "remito de egreso" sea esta o una especifica de egreso).
- ALTER cabecera: `billing_status` -> **selector 3 valores** (No facturado/Facturado parcialmente/Facturado) -> **tabla tecnica** `acm_awr_billing_statuses` (mismo criterio). Carga automatica (C2). `proforma_id` FK a Proformas de Repuestos (DMSDELIVER-1875, tabla dms_ aun no creada -> DEPENDENCIA EXTERNA), carga automatica, nullable.
- ALTER linea de producto: `invoiced_qty` NUMERIC carga automatica, no visible/no editable (C3, control anti-sobrefacturacion).
- Listado de Facturas (1:N): tabla nueva que vincula remito -> facturas emitidas (FK a tabla de Comprobantes que se crea en esta epica; carga automatica, no visible C4).
- Impresion (C5-C7, C3): boton Imprimir solo en remitos EMITIDOS; validar comprobante codigo interno RM en Administracion de Comprobantes (si no, bloquea); obtener Punto de Venta Aplicable (US-1848); numero de comprobante segun Tipo de Emision (Electronica=ARCA / No Imprime / Con Encabezado / Preimpreso -> tabla de reglas en la US); descarga PDF via `baas-document-templates` + `baas-templates-merge` (ya en mapa). Panel: se espera que siempre sea sobre Puntos de Venta preimpresos.
- Modifica el BAAS/MFE del remito de egreso (mapear por MCP).

### Puntos tecnicos del Bloque 1 (consolidado)
- (RESUELTO) selectores nombrados -> tabla tecnica; empresa=acm_awr_company; listados empresa=acm_awr_.
- (RESUELTO) Remito de Egreso = **albaran** (`dms_albaran` cabecera / `dms_albaran_lines` lineas, BAAS `baas-albaranes`, ya en mapa). El ALTER va sobre estas tablas.
- (RESUELTO) "Listado de Facturas" del remito = tabla **`rel_`** N:M remito<->comprobante (`rel_albaran_vouchers` o similar). Referencia `dms_albaran` + la tabla de Comprobantes (NUEVA, se crea en esta epica - US-1816/1841). Carga automatica.
- (RESUELTO) `albaran_billing_status_id` = **tabla tecnica** `acm_awr_billing_statuses` con precarga de 3 valores (No facturado / Facturado parcialmente / Facturado). **Es el estado de facturacion del REMITO (albaran)**, no de la factura: indica cuanto del remito ya se facturo.
- (RESUELTO) `albaran_proforma_id` = columna **nullable, SIN FK activa** (la tabla Proformas de Repuestos DMSDELIVER-1875 se vera mas adelante). Se deja preparada.

### Consultas funcionales del Bloque 1
- (RESUELTO alcance) US 1817 (desde Orden de Venta) y 1873 (Contado) estan **To Be Approved** -> **FUERA de esta TC** por regla: no se analizan US que no esten en Ready To Develop. Se retoman cuando pasen a Ready To Develop.
- Sin consultas funcionales bloqueantes en el Bloque 1.

### Bloque 1 - servicios impactados (resumen)
- NUEVOS: baas-lookup-collection-conditions + mfe-admin-lookup-collection-conditions; baas-lookup-collection-condition-due-types; baas-lookup-billing-statuses; baas-lookup-iibb-alicuota-types (tablas tecnicas de apoyo).
- MODIFICADOS: baas-partners/mfe-partners (1840); baas-lookup-companies/mfe-admin-lookup-companies (1851); baas-lookup-branches + mfe sucursales (1852); baas/mfe remito de egreso (1861).
- REUTILIZADOS (lectura): baas-lookup-tax-codes/tax-types (impuestos IVA/IIBB), baas-lookup-provinces (provincias), baas-document-templates + baas-templates-merge (impresion PDF), baas-lookup-sale-points/voucher-types/voucher-booklets (punto de venta - Bloque 2).


---

## BLOQUE 2 - Nucleo de la factura (comprobante cabecera-detalle + calculos)

### Definicion base: TABLA DE COMPROBANTES = tabla dms_ NUEVA [DEFINIDO TL]
- La factura/comprobante emitido se guarda en una tabla NUEVA `dms_` (cabecera) + detalle `dms_..._lines` (patron cabecera-detalle en un solo BAAS, molde units-proforma). Nombre a definir.
- Segun MEET: en esta MISMA tabla caeran a futuro TODOS los comprobantes emitidos (Factura/NC/ND, cualquier condicion) + los generados por Transferencias de Saldos de cliente. En esta epica SOLO Factura (NC/ND = otra epica).
- **CRITERIO TECNICO CORRIGE LA US**: la US-1816 marca "Es fuente externa? = No" para Comprobante y Condicion de Pago, pero SI son FK:
  - Sucursal -> FK acm_awr_branches (baas-lookup-branches).
  - Sector -> FK sectores (acm_awr_user_sectors); en acceso por Inventarios y Suministros se fuerza a "Repuestos" (automatico, no editable).
  - Comprobante (Factura/NC/ND) -> FK acm_awr_voucher_types (Administracion de Comprobantes DMSDELIVER-1716). C3 valida codigo interno FC/NC/ND; si no existe, bloquea.
  - Condicion de Pago (Contado/Cuenta Corriente) -> tabla tecnica acm_awr_payment_conditions [criterio TL: es fuente externa aunque la US diga No].

### US-1816 - Acceso al modulo  [modulo DMS nuevo: Comprobantes]
- Modulo DMS "Comprobantes" bajo categoria Inventarios y Suministros (object_title). De ALTA (sin listado): al entrar pide Sucursal + Sector + Comprobante + Condicion de Pago.
- Sucursal: combo de sucursales habilitadas del usuario (default vacio). Sector: automatico = Repuestos (no editable).
- C3: validar codigo interno en acm_awr_voucher_types (FC/NC/ND); si falta, bloquea. C4: CC+Factura -> US-1818. C5: Contado+Factura -> US-1873 (FUERA de alcance).
- Prototipo adjunto: image-20260825-143040.png -> descargar y adjuntar a subtarea MFE (L4).
- Servicio: modulo DMS del comprobante (mfe + baas de la tabla nueva).

### Puntos tecnicos del Bloque 2 (a definir con TL)
- (A DEFINIR) Nombre de la tabla de comprobantes nueva + detalle + BAAS/MFE.
- (A CONFIRMAR) Condicion de Pago -> tabla tecnica acm_awr_payment_conditions (recomendado) vs flag.


### US-1841 - Factura Cabecera  [campos de la cabecera del comprobante]
Campos de la cabecera (sobre la tabla de comprobantes - nombre pendiente Consulta 1):
- voucher_date (Fecha): TIMESTAMP/DATE, carga automatica = fecha actual, no editable.
- partner_id (Cliente): FK dms_partners (buscador ID / Nombre / Razon Social). Obligatorio.
- **IVA / Domicilio / Localidad: NO SE PERSISTEN** -> carga automatica DERIVADA del cliente (situacion impositiva IVA; 1ra linea del domicilio: calle+numero y ciudad). Se obtienen por JOIN en runtime (regla: carga automatica derivada de otro campo no se guarda).
- voucher_type_form_id (Formulario): FK acm_awr_voucher_types / voucher_type_forms -> valores del campo "Tipo" (A/B/C) del Listado "Formulario a Emitir" del comprobante codigo interno FC (Administracion de Comprobantes 1716). Obligatorio.
- sale_order_id (Orden de Venta): FK dms_sale_orders, nullable, carga automatica solo cuando la factura se genera desde OV (camino 1817, fuera de alcance -> la columna queda preparada).
- price_list_id (Lista): FK Lista de Precios (Admin > Producto > Lista de Precios). Obligatorio, buscar por nombre.
- collection_condition_id (Condicion): FK acm_awr_collection_conditions (US-1833). Obligatorio (en camino Cuenta Corriente).
- responsible_user_id (Responsable): FK users, carga automatica = usuario actual.
- discount_percentage (Descuento): NUMERIC(5,2), 0.00-100.00, carga manual.
- iva_tax_id (Alicuota IVA): FK Impuestos Tipo=IVA. Obligatorio, carga manual.
- Validacion C2 (linea de credito del cliente): sin linea activa -> bloquea ("no cuenta con linea de credito activa"); con linea pero supera limite -> advertencia NO bloqueante ("SUPERA EL LIMITE PERMITIDO", confirma igual); dentro del limite -> avanza. Linea de credito = dms_partner_customer_credit_lines (baas-partner-customer-credit-lines, ya en mapa).
- Prototipo adjunto: image-20260825-143204.png -> subtarea MFE (L4).
- Nota: los campos "Es fuente externa? = (vacio/No)" de la US para IVA/Domicilio/Localidad confirman que NO son columnas propias (derivan del cliente).


### US-1842 - Factura Detalle  [lineas del comprobante: dms_..._lines]
Forma de Ingreso (selector Repuestos / Descriptiva) -> por criterio, tabla tecnica o flag (2 valores nombrados -> tabla tecnica `acm_awr_invoice_entry_types`, mismo criterio; CONFIRMAR con TL).
**Forma "Repuestos":**
- product_id (Repuesto): FK Maestro Repuestos (DMSDELIVER-433 / dms_products_catalog). Buscar por codigo/nombre comercial. Auto si viene de OV con presupuesto.
- lot_id (Lote): FK lote (misma logica de listado de lotes del Remito de Egreso, DMSDELIVER-1116). Obligatorio.
- accounting_concept_id (Concepto Contable): FK dms_accounting_concepts (1304). **Carga automatica** por las Imputaciones de Venta configuradas (ver US-1842 logica + Bloque 2); el usuario puede cambiarlo (buscar por codigo/nombre); listado filtrado por Ejercicio Contable = fecha del comprobante.
- grava_flag (Grava): **NO SE PERSISTE** -> deriva del Concepto Contable (campo Grava). JOIN runtime.
- alicuota / iva_tax_id: carga automatica del repuesto (campo Impuesto de la ficha). Evaluar si se persiste o deriva del repuesto.
- quantity (Cantidad): NUMERIC, carga manual. Validacion: no superar saldo del lote (misma del remito, bloqueante).
- unit_cost (Costo Unitario): carga automatica del Kardex (C.U. Ingreso del lote). -> baas-kardex.
- price (Precio): carga automatica de la ficha del repuesto (Precio s/impuestos). -> baas-commercial-catalog.
- discount_percentage (Descuento): NUMERIC(5,2) 0-100, carga manual.
- subtotal_without_tax / subtotal_with_tax: NUMERIC(18,3) calculados, no editables (formulas en US-1842/1843).
**Forma "Descriptiva":**
- description: VARCHAR carga manual (alfanumerico).
- accounting_concept_id: FK dms_accounting_concepts, carga MANUAL (no aplica imputaciones de venta), mismo ejercicio de la fecha.
- grava_flag: deriva del concepto (NO persiste). alicuota: replica la alicuota de la cabecera.
- cost: NUMERIC carga manual. subtotales calculados.
**Nota:** ambas formas conviven en una misma factura (100% repuestos, 100% descriptiva o mixto). Es una linea a linea -> misma tabla de lineas con entry_type + columnas nullable segun forma.
- Servicios (lectura): baas-commercial-catalog (repuesto/precio), baas-kardex (costo), baas-accounting-concepts (concepto), baas-albaranes (logica de lotes), imputaciones de venta (concepto automatico).
- Prototipos: la US tiene referencias (flor los generaba); revisar adjuntos al descargar.


### US-1848 - Calculo de Punto de Venta  [LOGICA reutilizable, sin tabla nueva]
Logica interna del BAAS (reutilizable siempre que se emite un comprobante). Recibe 4 datos y devuelve Punto de Venta + Tipo de Emision (+ numero, CAI, etc segun caso).
- **Entrada (C1):** Sucursal, Sector, Codigo del comprobante (FC/NC/CR...), Tipo (A/B/C; puede venir vacio en internos).
- **Busqueda (C2):** en Configuracion de Puntos de Venta (DMSDELIVER-1806, `acm_awr_sale_points` + `rel_sale_point_vouchers`) buscar definicion donde: Sucursal=, Sector=, Habilitado=true, y en el Listado de Comprobantes del PV: Codigo interno= y Tipo=.
- **C3 (no encontrado):** mensaje "No se cuenta con Punto de Venta habilitado para el comprobante con Codigo=X y Tipo=Y" -> **BLOQUEANTE** para generar cualquier comprobante.
- **C4 (unico PV encontrado):** evaluar Tipo (Fiscal/No Fiscal) y Forma de Emision del PV:
  - Fiscal + Electronico -> devolver Punto de Venta + Tipo de Emision=Electronica. El Numero de Comprobante se obtiene por integracion con ARCA (no del talonario).
  - Fiscal + Manual, o No Fiscal -> buscar el Talonario del Listado de Comprobantes (DMSDELIVER-1791, `acm_awr_voucher_booklets`): guardar Numero Actual, CAI, Fecha Vencimiento CAI (CAI y fecha pueden ser null). Luego segun Forma de Emision del comprobante:
    - "No Imprime" -> devolver PV + Numero Actual + Tipo de Emision=No Imprime.
    - "Imprime con Encabezado" -> PV + Numero Actual + Tipo=Imprime con Encabezado + CAI + Fecha Venc CAI (si hubo).
    - "Formulario pre Impreso" -> PV + Numero Actual + Tipo=Preimpreso + CAI + Fecha Venc CAI (si hubo).
- **C5 (multiples PV):** presentar la lista al usuario, elige uno, y sobre ese se aplica C4.
- Servicios (lectura): baas-lookup-sale-points (Config PV), baas-lookup-voucher-types (Listado de Comprobantes), baas-lookup-voucher-booklets (Talonarios). Integracion ARCA: pendiente (la MEET dice que se ve en semanas; para Electronica el numero viene de ARCA).
- NO crea tablas. Es logica del BAAS del comprobante; alimenta el numero de comprobante (ver US-1861 tabla Tipo de Emision -> numero).


### US-1843 - Factura Totales  [campos calculados de la cabecera, LOGICA]
Todos carga automatica, no editables (salvo Descuento %). Se guardan en la cabecera del comprobante (son totales de la factura):
- Neto Gravado (C2) = suma de "Subtotal sin impuesto" de las lineas donde Grava=true.
- Neto No Gravado (C3) = suma de "Subtotal sin impuesto" de las lineas donde Grava=false.
- Monto IVA 21% (C4) = sumatoria de [ (Precio o Costo) * (100 - Alicuota) * Cantidad ] de las lineas con Alicuota=21%. (OJO: la formula literal de la US usa (100 - Alicuota); VERIFICAR con funcional -contable- si no deberia ser Precio * Alicuota/100 * Cantidad. DISCREPANCIA POSIBLE, ver nota.)
- Monto IVA 10.5% (C5) = idem para lineas con Alicuota=10.5%.
- Subtotal sin Descuento (C6) = Neto Gravado + Neto No Gravado + Monto IVA 21% + Monto IVA 10.5%.
- Descuento % : carga manual NUMERIC(2 decimales) (viene de cabecera).
- Subtotal con Descuento (C7) = Subtotal sin Descuento * (100 - Descuento%). (OJO misma duda de formula: deberia ser * (1 - Descuento/100). DISCREPANCIA POSIBLE.)
- Percepcion IVA (C8) = 0 si Empresa.agente_percepcion_iva=false; si true -> Calculo Percepcion IVA (US-1845).
- Percepcion IIBB (C9) = 0 si Empresa.agente_percepcion_iibb=false; si true -> Calculo Percepcion IIBB (US-1846).
- Total (C10) = Subtotal con Descuento + Monto IVA 21% + Monto IVA 10.5% + Percepcion IVA + Percepcion IIBB.
- Prototipo adjunto: image-20260825-143635.png.
- **DISCREPANCIA CONTABLE POSIBLE (marcar, no frenar):** las formulas C4/C5/C7 usan "(100 - X)" en vez de "X/100" o "(1 - X/100)". Contablemente el Monto IVA = base * alicuota/100 y Subtotal con descuento = subtotal * (1 - desc/100). Se implementa segun criterio contable y se marca la discrepancia para validacion del funcional. Dejar en PENDIENTE-VALIDACION.

### US-1845 - Calculo Percepcion IVA  [LOGICA interna BAAS]
- C1/C2: del Cliente (cabecera) se lee "Percepcion de IVA" (flag, US-1840). Si false -> Percepcion IVA total = 0.
- C3: si true -> agrupar lineas del detalle por Alicuota (21% y 10.5%), sumar "Subtotal sin impuesto" de cada grupo.
- C4 (21%): buscar en Empresa (listado Percepcion IVA, US-1851) la linea con Alicuota IVA=21%. Si no hay -> 0. Si hay: comparar Monto Minimo (de esa linea) vs la suma del grupo 21%. Si MinMonto > suma -> 0. Si MinMonto <= suma -> Percepcion IVA 21% = suma * Porcentaje de Percepcion (de esa linea) /100 (interpretacion contable).
- C5 (10.5%): idem con la linea Alicuota IVA=10.5%.
- C6: Percepcion IVA total = Percepcion IVA 21% + Percepcion IVA 10.5% -> va al Total (US-1843). NO se diferencian en la presentacion, solo se suman.
- Fuentes: cliente (dms_partners flag), empresa (acm_awr_company_iva_perceptions), detalle de la factura.

### US-1846 - Calculo Percepcion IIBB  [LOGICA interna BAAS, la mas compleja - con Padron]
- C1: del Cliente (cabecera) se lee el listado "Percepcion de IIBB" (US-1840).
- C2: si el listado esta vacio o TODAS las lineas tienen exento=true -> Percepcion IIBB total = 0.
- C3: por cada linea del cliente con exento=false, matchear su jurisdiccion (Percepcion de IIBB = impuesto IIBB) contra el Listado de Jurisdicciones IIBB de la Empresa (US-1851):
  - Si NO matchea (la jurisdiccion del cliente no esta en las de la empresa) -> esa jurisdiccion aporta 0.
  - Si matchea -> comparar Subtotal sin Descuento (Total factura) vs Monto Minimo (de la jurisdiccion en empresa):
    - Subtotal < MinMonto -> 0.
    - Subtotal >= MinMonto -> evaluar Tipo de Alicuota (de la jurisdiccion en empresa):
      - **Fija:** buscar PCT en Impuestos (Admin > Maestro > Impuestos) del impuesto de esa jurisdiccion. Percepcion IIBB = Subtotal sin Descuento * PCT / 100.
      - **Padron:** evaluar si la jurisdiccion (Percepcion de IIBB del cliente) = Buenos Aires. Si NO -> 0 (hoy solo se soporta padron de Bs As). Si SI -> aplicar C4.
- C4 (Padron Buenos Aires): del Cliente obtener CUIT/CUIL. Buscar en el ULTIMO Padron de IIBB cargado (DMSDELIVER-1590, epica 1589, `dms_iibb_padron` / baas-iibb-padron) el registro donde: CUIT (9no dato del padron) = CUIT del cliente, la fecha de la factura este dentro de [Fecha Vigencia Desde, Fecha Vigencia Hasta], y Regimen = P (Percepcion). Si no hay registro que cumpla -> aplicar alicuota default (C6). Si hay -> recuperar Alicuota del padron (puede ser 0).
- C5: Percepcion IIBB = Subtotal sin Descuento * Alicuota (del C4) / 100 -> va al Total (US-1843).
- C6 (alicuota default): del Empresa (linea Jurisdicciones IIBB de Buenos Aires) leer "Alicuota default"; Percepcion IIBB = Subtotal sin Descuento * Alicuota default / 100.
- Fuentes: cliente (dms_partner_iibb_perceptions), empresa (acm_awr_company_iibb_jurisdictions + acm_awr_iibb_alicuota_types), Impuestos (PCT), Padron IIBB (dms_iibb_padron, baas-iibb-padron, epica 1589), detalle/totales de la factura.
- **Nota:** la suma de percepciones IIBB de todas las jurisdicciones que aplican se presenta como un unico "Percepcion IIBB" en el total.

### Punto tecnico Bloque 2 (a definir con TL)
- (A DEFINIR por TL) Forma de Ingreso (Repuestos/Descriptiva): la US-1842 NO dice "Selector" (dice "valores posibles" + fuente externa=No). Son 2 valores binarios internos del detalle. TL define: flag `entry_type_flag` (recomendado por ser binario interno, la US no lo declara selector) vs tabla tecnica. PENDIENTE definicion TL.
- (A CONFIRMAR) Condicion de Pago (Contado/Cuenta Corriente): idem, tabla tecnica acm_awr_payment_conditions (recomendado) vs flag.


### Bloque 2 - definiciones (TL) y pendientes
- (RESUELTO) Forma de Ingreso = flag `voucher_detail_entry_type_flag` NUMERIC(1) (0=Repuestos / 1=Descriptiva). EXPLICITO: flag porque son 2 valores que (a confirmar Consulta 3) no se extienden. Si el funcional dice que se extiende -> migrar a tabla tecnica.
- (RESUELTO) Condicion de Pago = reutilizar tabla existente **`acm_awr_so_payment_conditions`** (baas-lookup-so-payment-conditions). NO se crea tabla nueva. FK desde la cabecera del comprobante (payment_condition_id).
- (CONSULTA 2 - NO BLOQUEANTE) formulas de Totales C4/C5/C7: se aplica criterio contable correcto (base*alicuota/100; subtotal*(1-desc/100)) y se valida con funcional. No cambia el modelo de datos.
- (CONSULTA 3 - NO BLOQUEANTE) Forma de Ingreso: confirmar con funcional si los 2 valores quedan fijos (flag) o se extienden (tabla tecnica).
- (CONSULTA 1 - BLOQUEANTE, pendiente) nombre/estructura de la tabla de comprobantes (unificacion repuestos/cliente/venta). El modelo definitivo de cabecera+detalle+percepciones+cuotas espera esta respuesta.

### Bloque 2 - servicios impactados (resumen)
- NUEVO: BAAS + MFE del comprobante (nombre pendiente Consulta 1) - modulo DMS Comprobantes bajo Inventarios y Suministros. Cabecera + detalle (lineas) en un solo BAAS (patron units-proforma). Percepciones y cuotas: subtablas (segun 1818 - Bloque 3).
- REUTILIZADOS (lectura): baas-partners (cliente, IVA, domicilio, linea de credito, percepcion IVA/IIBB), baas-lookup-companies (agente percepcion, listados IVA/IIBB), baas-commercial-catalog (repuesto, precio, impuesto), baas-kardex (costo unitario), baas-accounting-concepts (concepto, grava, ejercicio), baas-albaranes (logica de lotes), baas-lookup-voucher-types (Administracion de Comprobantes, codigos FC/NC/ND, formularios), baas-lookup-sale-points + baas-lookup-voucher-booklets (punto de venta/talonario), baas-iibb-padron (padron IIBB, epica 1589), baas-lookup-so-payment-conditions (condicion de pago), imputaciones de venta (concepto automatico), baas-document-templates + baas-templates-merge (impresion PDF).


---

## BLOQUE 3 - Emision (integra todo lo anterior)

### US-1818 - Emision Factura en Cuenta Corriente  [orquestacion de la emision]
- C1: presenta el comprobante = Cabecera (1841) + Detalle (1842) + Totales (1843).
- C2: al finalizar, obtiene Punto de Venta Aplicable (US-1848) -> Tipo de Emision -> asigna Numero de Comprobante:
  - Electronica -> PV del calculo, Numero de ARCA (integracion pendiente), no editable, no actualiza talonario.
  - No Imprime / Imprime con Encabezado / Preimpreso -> PV del calculo, Numero = Numero Actual del talonario + 1, editable por usuario, actualiza talonario (con el numero sugerido o editado).
- C3: descarga PDF (solo si Tipo != No Imprime): 3 plantillas (Preimpreso / Electronica / Con Encabezado) via `baas-document-templates` + `baas-templates-merge`. Las plantillas usan datos de Sucursal (1852) y Empresa (1851). Codigo de plantilla bloqueado (no eliminar/modificar).
- C4: si la cabecera NO tiene Remito de Egreso -> generar (US-1853). Si lo tiene -> no genera.
- C5: la factura CC impacta la Linea de Credito del cliente (dms_partner_customer_credit_lines).
- **Referenciacion (nota clave):** la factura se referencia/busca por combinacion Codigo(FC) + Tipo + Punto de Venta + Numero de Comprobante -> estos 4 datos van en la cabecera del comprobante.
- **CUOTAS (installments):** la US-1818 no detalla la estructura de cuotas en sus C, pero la Condicion de Cobro (1833) las define (anticipo, cantidad, vencimiento cada / tipo vencimiento + dias). Al confirmar la factura CC, se generan las cuotas segun la condicion -> **logica automatica al confirmar**. Requiere subtabla de cuotas del comprobante (patron dms_supplier_invoice_installments). CONFIRMAR estructura con Consulta 1 (unificacion de tabla).
- Servicios (lectura/escritura): el BAAS del comprobante orquesta; consume punto de venta, talonarios, document-templates, credit-lines; escribe cabecera+detalle+cuotas y dispara generacion de remito (1853).

### US-1853 - Generar Remito de Egreso desde Factura  [LOGICA automatica al confirmar, sin tabla nueva]
- Escribe en `dms_albaran` / `dms_albaran_lines` (baas-albaranes). Es logica interna del BAAS del comprobante que se dispara al emitir (si corresponde).
- C1: si la cabecera NO tiene remito -> evaluar Forma de Ingreso de TODO el detalle: todas Descriptiva -> NO genera; al menos una Repuestos -> genera.
- C2: mapea Factura -> Remito (Datos Generales): Sucursal (acceso), Cliente/Fecha/Vendedor(Responsable) (cabecera), Sitio de origen (logica actual por sucursal), Orden de Venta vacio, Factura = identificador del comprobante (rel remito<->factura, US-1861). Listado de Repuestos: solo lineas con Forma de Ingreso=Repuestos -> Codigo/Nombre/Codigo a enviar/U.M. (ficha repuesto), Pendiente=Cantidad, Reservado=0, Almacen + Ubicacion Origen (C3, de la info de lotes de la ficha del repuesto).
- C4: el remito se genera con Estado de Facturacion = **Facturado** (acm_awr_billing_statuses).
- Servicios (lectura): baas-commercial-catalog (ficha repuesto: UM, almacen, ubicacion, lotes). Escritura: baas-albaranes.

---

## CIERRE DEL ANALISIS

### Estructura de subtareas propuesta (preliminar - depende de Consulta 1)
- **L1** BAAS + tabla comprobante (cabecera + detalle + percepciones + cuotas) - el nucleo. Logica automatica al confirmar: calculo percepciones (1845/1846), punto de venta (1848), generacion remito (1853), generacion cuotas por condicion de cobro, actualizacion linea de credito, impacto kardex/stock.
- **L1 (tablas tecnicas)** BAAS lectura: acm_awr_collection_conditions (+ due_types), acm_awr_billing_statuses. Con precarga.
- **L1 (ALTER)** dms_partners (+ dms_partner_iibb_perceptions), acm_awr_company (+ iva_perceptions + iibb_jurisdictions + acm_awr_iibb_alicuota_types), acm_awr_branches, dms_albaran/lines (+ rel remito-factura).
- **L2** Modulo DMS "Comprobantes" (Inventarios y Suministros) + comandos. Menu Admin > Comprobantes: subitem Condiciones de Cobro.
- **L4** MFE del comprobante (emision factura CC) + MFEs de las ampliaciones (partners, companies, branches, albaran) + mfe-admin-lookup de condiciones de cobro. Prototipos: 1816, 1841, 1843 (imagenes adjuntas).
- (sin L5 batch; sin L6 permisos)

### DevOps
- Repos NUEVOS: BAAS + MFE del comprobante; baas-lookup-collection-conditions + mfe-admin-lookup-collection-conditions; (tablas tecnicas de apoyo). -> DevOps de repos SI.
- Scripts: CREATE TABLE nuevas (comprobante + detalle + percepciones + cuotas + condiciones de cobro + tablas tecnicas + rel) -> DevOps de scripts SI. Los ALTER (partners/company/branches/albaran) van con el dev (no DevOps).

### CONSULTAS FUNCIONALES (ver CONSULTAS-FUNCIONALES-DMSDELIVER-1815.md)
- **Consulta 1 (BLOQUEANTE):** tabla de comprobantes - unificacion repuestos/cliente/venta. Define el nucleo del modelo. NO se cierra el DER/SQL hasta resolverla.
- Consulta 2 (NO BLOQUEANTE): formulas de Totales C4/C5/C7 (error contable aparente).
- Consulta 3 (NO BLOQUEANTE): Forma de Ingreso flag vs extensible.

### FUERA DE ALCANCE
- US 1817 (desde Orden de Venta) y 1873 (Contado): estado To Be Approved -> no se analizan (regla RTD). Se retoman cuando pasen a Ready To Develop.
- Notas de Credito/Debito: otra epica.
- Integracion ARCA (numero electronico): pendiente (la MEET dice que se ve en semanas).
- Proformas de Repuestos (DMSDELIVER-1875): tabla aun no creada -> columna proforma_id nullable sin FK.

### ESTADO: analisis de las 14 US en alcance COMPLETO. Bloqueado para DER/SQL por Consulta 1 (tabla de comprobantes). Con la respuesta del funcional se re-analiza y se cierra el modelo.


---

## RE-ANALISIS (07/09) - Consultas resueltas por el funcional -> el modelo CIERRA

Se releyeron US + meet + Excel de Clara. Las 3 consultas quedaron resueltas:

### Consulta 1 (BLOQUEANTE) - RESUELTA: DOS TABLAS DISTINTAS
- La factura de venta de REPUESTOS va en su PROPIA tabla (no unificada con cliente generico). Se implementa el nombre reservado de 1055:
  - `dms_spare_part_invoices` (cabecera del comprobante)
  - `dms_spare_part_invoice_items` (detalle / lineas)
  - `dms_spare_part_invoice_perceptions` (percepciones IVA/IIBB calculadas - subtabla; alinear al patron dms_supplier_invoice_perceptions)
  - `dms_spare_part_invoice_installments` (cuotas, cuando condicion de cobro=cuotas - subtabla; patron dms_supplier_invoice_installments)
- BAAS: `baas-spare-part-invoices` (ya reservado en 1055, se implementa ahora). MFE: `mfe-spare-part-invoices` (modulo DMS Comprobantes, Inventarios y Suministros).
- Cabecera + detalle + percepciones + cuotas en UN SOLO BAAS (patron cabecera-detalle units-proforma / supplier-invoices).
- Unidades y servicios iran a sus propias tablas a futuro (no en esta).

### Consulta 2 (NO BLOQUEANTE) - RESUELTA: formulas segun Excel de Clara
- Monto IVA (linea) = Base × Alicuota/100. Subtotal sin Descuento = Neto Gravado + Neto No Gravado + Monto IVA 21% + Monto IVA 10,5%. Subtotal con Descuento = Subtotal sin Descuento × (100 − Desc%)/100. Total = Subtotal con Descuento + Percepcion IVA + Percepcion IIBB. (Ver Ejemplo-totales-Factura-emitida.xlsx en la carpeta.)
- Pendiente menor: avisar a Clara que el TEXTO de C4/C5 (US-1843) quedo con "(100 / Alicuota)" que no coincide con su Excel; implementar segun Excel.

### Consulta 3 (NO BLOQUEANTE) - RESUELTA: tabla tecnica (se extiende)
- Forma de Ingreso NO es flag -> **tabla tecnica** `acm_awr_spare_part_invoice_entry_types` con precarga (Repuestos / Descriptiva) + BAAS de lectura. El detalle (`dms_spare_part_invoice_items`) lleva FK `entry_type_id` a esta tabla. Reemplaza la definicion previa de flag.

### Modelo NUCLEO cerrado (Bloque 2)
- `dms_spare_part_invoices` (cabecera): FK sucursal (acm_awr_branches), FK sector, FK voucher_type_form (acm_awr_voucher_types), FK payment_condition (acm_awr_so_payment_conditions), FK partner (cliente), FK sale_order (nullable), FK price_list, FK collection_condition (acm_awr_collection_conditions), FK responsible_user (users), FK iva_tax (impuestos), voucher_date, discount_percentage, + campos de punto de venta/numeracion (voucher_point_of_sale, voucher_number, emission_type, cai, cai_due_date), + totales (neto_gravado, neto_no_gravado, iva_21_amt, iva_105_amt, subtotal_sin_descuento, subtotal_con_descuento, iva_perception_amt, iibb_perception_amt, total_amt), + billing/estado + auditoria dms_. (IVA/domicilio/localidad NO se persisten -> derivan del cliente.)
- `dms_spare_part_invoice_items` (detalle): FK a cabecera, FK entry_type (acm_awr_spare_part_invoice_entry_types), FK product (nullable si descriptiva), FK lot (nullable), FK accounting_concept, FK iva_tax, description (nullable), quantity, unit_cost, price, discount_percentage, subtotal_without_tax, subtotal_with_tax, grava_flag (o derivado), + auditoria.
- `dms_spare_part_invoice_perceptions` (percepciones): FK a cabecera, tipo (IVA/IIBB), FK impuesto/jurisdiccion, base, alicuota, monto. + auditoria.
- `dms_spare_part_invoice_installments` (cuotas): FK a cabecera, numero de cuota, fecha vencimiento, monto, es_anticipo_flag. + auditoria.

### ESTADO POST RE-ANALISIS: **CIERRA**. Sin consultas bloqueantes abiertas. TIPO DE EPICA confirmado (mixto: tablas nuevas + ALTER + logica). Listo para pasar a **design-db 1815**.
- Pendientes menores (no bloquean): aviso a Clara del texto C4/C5; integracion ARCA (numero electronico, futuro); Proforma DMSDELIVER-1875 (columna nullable sin FK); nombre exacto de tabla de sector.


---

## CORRECCION (design-db 07/09) - nombre de la tabla nucleo

**HALLAZGO:** `dms_spare_part_invoices` YA EXISTE (epica DMSDELIVER-1770, COMPRAS / "Ingreso de Comprobante de Repuestos"). Es de COMPRA/INGRESO de proveedor (partner=proveedor, items por albaran_line_id, costos, sin cliente/IVA/percepciones/cuotas/totales). DER en erd-documents/COMPRAS/COMPROBANTE-REPUESTOS/.

**DEFINICION TL:** la tabla de EMISION/VENTA de repuestos de esta epica (1815) es OTRA tabla, nombre **`dms_spare_part_sale_invoices`**. Son dos tablas diferentes (compra vs venta). Reemplaza el nombre asumido en el re-analisis.

### Nombres definitivos del nucleo (Bloque 2):
- `dms_spare_part_sale_invoices` (cabecera - venta) [baas-spare-part-sale-invoices? confirmar nombre repo; la epica 1055 reservo baas-spare-part-invoices para la de COMPRA -> el de VENTA es un repo NUEVO distinto]
- `dms_spare_part_sale_invoice_items` (detalle/lineas)
- `dms_spare_part_sale_invoice_perceptions` (percepciones IVA/IIBB)
- `dms_spare_part_sale_invoice_installments` (cuotas)
- `acm_awr_spare_part_sale_invoice_entry_types` (tabla tecnica forma de ingreso: Repuestos/Descriptiva; precarga)
- `rel_albaran_spare_part_sale_invoices` (N:M remito<->factura de venta, US-1861/1853)

**Molde estructural (referencia):** dms_supplier_invoices (1055, cabecera-detalle-percepciones-cuotas de proveedor). La de compra dms_spare_part_invoices es la contracara (ingreso) y NO se toca.
