---
inclusion: manual
---
# Relaciones service-to-service - DMS Delivery (REFERENCIA / bajo demanda)

> **Detalle** de qué servicio consume a cuál y para qué. Este archivo es REFERENCIA: se consulta
> puntualmente cuando se necesita el detalle de integracion de un servicio, NO en cada analisis.
> El indice compacto de servicios/tablas vive en `mapa-servicios.md` (auto-cargado).
> Cada epica nueva agrega aca sus relaciones service-to-service (si aplica).

## Relaciones entre servicios (service-to-service)

| Servicio que consume | Servicio consumido | Para qué |
|---------------------|-------------------|----------|
| `baas-supplier-invoices` | `baas-closed-periods` | Validar que la fecha contable no pertenezca a periodo cerrado |
| `baas-supplier-invoices` | `baas-lookup-voucher-types` | Obtener tipo de saldo (deudor/acreedor) del comprobante |
| `baas-supplier-invoices` | `baas-supplier-accounts` | Obtener moneda de la cuenta corriente |
| `baas-supplier-invoices` | `baas-lookup-branches` | Obtener sectores filtrados por sucursal |
| `baas-spare-part-invoices` | `baas-commercial-catalog` | Actualizar ficha de repuesto (costos, última compra, CPP) |
| `baas-spare-part-invoices` | `baas-kardex` | Actualizar kardex (factura, costo unitario ingreso, monto total) |
| `baas-spare-part-invoices` | `baas-albaranes` | Lectura de datos del remito (número, producto, lote, cantidad) |
| `baas-spare-part-invoices` | `baas-lookup-voucher-types` | Obtener comprobante código FC y sus formularios |
| `baas-balance-transfers` | `baas-lookup-voucher-types` | Validar existencia de comprobantes DB/CR (C10 US 1768) |
| `baas-balance-transfers` | `baas-supplier-accounts` | Obtener moneda de la cuenta corriente origen/destino |
| `baas-balance-transfers` | `baas-lookup-sale-points` | Obtener punto de venta para generación de comprobantes DB/CR |
| `baas-balance-transfers` | `baas-supplier-invoices` | Generar comprobantes DB/CR al confirmar transferencia |
| `baas-supplier-account-reports` | `baas-supplier-invoices` | Consultas de comprobantes con filtros para informes |
| `baas-supplier-account-reports` | `baas-supplier-accounts` | Cuentas corrientes del proveedor |
| `baas-accounting-periods` | `baas-bank-account-postings` | Al copiar ejercicio, genera imputaciones bancarias (CopyService, 1 por cuenta activa x tipo operacion, concepto NULL) |
| `baas-bank-account-postings` | `baas-accounting-periods` | Validar que el Ejercicio Contable este Activo antes de editar |
| `baas-bank-account-postings` | `baas-accounting-concepts` | Conceptos Contables filtrados por Ejercicio (US-1560 C3) |
| `baas-bank-account-postings` | `baas-lookup-bank-accounts` | Cuenta Bancaria de la imputacion |
| `baas-bank-account-postings` | `baas-lookup-bank-operation-types` | Tipo de Operacion de la imputacion |
| `baas-lookup-bank-accounts` | `baas-lookup-financial-institutions` | Institucion Financiera de la cuenta (solo Activas) |
| `baas-lookup-bank-accounts` | `baas-lookup-bank-account-types` | Tipo de Cuenta (selector) |
| `baas-lookup-bank-accounts` | `baas-lookup-currencies` | Moneda de la cuenta (selector) |
| `baas-work-orders` | `baas-workshop-receptions` | Recepcion origen de la OR (kms, cono, fechas) |
| `baas-work-orders` | `baas-workshop-appointments` | Turno asociado y comentarios del cliente |
| `baas-work-orders` | `baas-workshop-vehicles` | Datos del vehiculo y cliente (chasis, patente, marca/modelo) |
| `baas-work-orders` | `baas-lookup-work-order-charges` | Cargos I/C/G (consumo a futuro al conectar el Pedido de Taller) |
| `baas-accounting-periods` | `baas-bank-card-postings` | Al copiar ejercicio, copia las imputaciones de tarjetas reasignando ejercicio y conceptos (patron Caja, US-1568) |
| `baas-bank-card-postings` | `baas-accounting-periods` | Validar que el Ejercicio Contable este Activo antes de crear/editar |
| `baas-bank-card-postings` | `baas-accounting-concepts` | Conceptos Contables filtrados por Ejercicio (US-1565 C4) |
| `baas-bank-card-postings` | `baas-lookup-bank-cards` | Tarjeta de la imputacion + flag Propia derivado (JOIN) |
| `baas-lookup-bank-cards` | `baas-lookup-financial-institutions` | Institucion Financiera de la tarjeta (solo Activas, US-1564 C3) |
| `baas-accounting-periods` | `baas-miscellaneous-postings` | Al copiar ejercicio, copia las imputaciones varias reasignando ejercicio y conceptos (US-1588) |
| `baas-miscellaneous-postings` | `baas-accounting-periods` | Validar que el Ejercicio Contable no este cerrado antes de crear/editar (US-1585 C5) |
| `baas-miscellaneous-postings` | `baas-accounting-concepts` | Conceptos Contables filtrados por Ejercicio (US-1585 C3) |
| `baas-miscellaneous-postings` | `baas-lookup-operation-types` | Tipo de Operacion (Compra/Venta) |
| `baas-miscellaneous-postings` | `baas-lookup-user-sectors` | Sector (solo si Operacion=Venta) |
| `baas-miscellaneous-postings` | `baas-lookup-so-payment-conditions` | Condicion (Contado/Cuenta Corriente) |
| `baas-miscellaneous-postings` | `baas-lookup-miscellaneous-posting-types` | Tipo de Imputacion (Adelanto en cuenta / Toma de Usados) |
| `baas-accounting-periods` | `baas-bank-product-postings` | Al copiar ejercicio, copia las imputaciones de productos bancarios reasignando ejercicio y conceptos (US-1599) |
| `baas-bank-product-postings` | `baas-accounting-periods` | Validar que el Ejercicio Contable no este cerrado antes de crear/editar (US-1596 C6) |
| `baas-bank-product-postings` | `baas-accounting-concepts` | Conceptos Contables filtrados por Ejercicio (US-1596 C4) |
| `baas-bank-product-postings` | `baas-lookup-bank-product-types` | Tipo de Producto Bancario (Cuenta/Tarjeta) |
| `baas-bank-product-postings` | `baas-lookup-bank-product-events` | Descripcion/evento condicionada por el tipo |
| `baas-lookup-bank-product-events` | `baas-lookup-bank-product-types` | Tipo del evento (FK; el front filtra eventos por type_id) |
| `baas-accounting-periods` | `baas-exchange-difference-postings` | Al copiar ejercicio, copia las imputaciones de diferencias de cambio reasignando ejercicio y conceptos (US-1604) |
| `baas-exchange-difference-postings` | `baas-accounting-periods` | Validar que el Ejercicio Contable no este cerrado antes de crear/editar (US-1601 C5) |
| `baas-exchange-difference-postings` | `baas-accounting-concepts` | Conceptos Contables filtrados por Ejercicio (US-1601 C3) |
| `baas-exchange-difference-postings` | `baas-lookup-currencies` | Moneda de la imputacion (UQ Moneda+Ejercicio) |
| `baas-accounting-periods` | `baas-model-journal-entries` | Al copiar ejercicio, copia los asientos modelos reasignando ejercicio y cuentas (US-1609) |
| `baas-model-journal-entries` | `baas-accounting-periods` | Validar que el Ejercicio Contable este activo antes de crear/editar (US-1606 C6 / US-1608 C1) |
| `baas-model-journal-entries` | `baas-chart-of-accounts` | Cuenta Contable de cada linea (filtrada por Ejercicio del asiento, US-1606 C5) |
| `baas-model-journal-entries` | `baas-cost-centers` | Centro de Costo de cada linea (filtrado por Ejercicio del asiento, US-1606 C5) |
| `baas-iibb-padron` | `baas-import-requests` | Crea el import log y encola el evento en SQS al recibir el POST import/requests |
| `baas-iibb-padron` | `baas-user-notifications` | Notificacion de finalizacion de la importacion al usuario (via el batch) |
| `batch-iibb-padron-import` | `baas-import-requests` | GET import/{id} (readyToProcess), PUT start/end del proceso de importacion |
| `batch-iibb-padron-import` | `baas-user-notifications` | Notifica al usuario el resultado (ok/error) de la importacion |
| `lambda-entities-import-file` | `iaas-ansible-middleware` | Consume el evento SQS y dispara el playbook (POST /execute-playbook, event por env) que corre el batch |
| `baas-accounting-periods` | `baas-custom-accounting-reports` | Al copiar ejercicio, copia los informes personalizados reasignando ejercicio y cuentas (US-1648) |
| `baas-custom-accounting-reports` | `baas-accounting-periods` | Ejercicio Contable del informe (valida activo para crear/editar) |
| `baas-custom-accounting-reports` | `baas-chart-of-accounts` | Cuentas Contables del informe (mismo Ejercicio, nivel hoja) |
| `baas-journal-entries` | `baas-lookup-journal-entry-types` | Tipo de Asiento (opening/operative/closing) |
| `baas-journal-entries` | `baas-accounting-periods` | Ejercicio Contable: rango de fechas (C9), validar activo antes de crear/editar y antes de renumerar (C2 US-1579) |
| `baas-journal-entries` | `baas-chart-of-accounts` | Cuentas Contables de las lineas del asiento (mismo Ejercicio C11) |
| `baas-journal-entries` | `baas-cost-centers` | Centros de Costo de las lineas del asiento (mismo Ejercicio C12) |
| `baas-journal-entries` | `baas-model-journal-entries` | Asiento Modelo opcional del mismo Ejercicio; precarga de cuentas si se elige modelo (C3/C5/C6) |
| `baas-accounting-periods` | `dms_accounting_period_months` | Al crear/copiar un Ejercicio genera los Periodos mensuales; al cerrar el Ejercicio cierra en cascada los Periodos abiertos (US-1642/1645). Modificacion interna del BAAS (no service-to-service externo) |

---

## Relaciones por epica (informes y facturacion)

> Detalle service-to-service de las epicas de reportes (1671, 1679, 1683, 1687) y de facturacion
> (1807, 1815), movido aca desde el indice (`mapa-servicios.md`) para no inflar el auto-cargado.

**1671 (Mayor):**
- `baas-general-ledger` lee `dms_journal_entries`/`dms_journal_entry_lines` (Asientos, DEV-4493), `dms_chart_of_accounts` (inflation_adjustment_flag, 1123/DEV-4481), `dms_coefficient_acc_periods`, `dms_cost_centers`, `dms_accounting_periods`.
- `baas-general-ledger` -> `baas-document-templates` (plantilla del reporte por entity_code) + `baas-templates-merge` (POST /merge -> PDF).
- `mfe-general-ledger` consume `baas-general-ledger`, `baas-accounting-periods`, `baas-cost-centers`, `baas-chart-of-accounts`.

**1679 (Balance de Sumas y Saldos):** `baas-trial-balance` lee `dms_journal_entries`/`dms_journal_entry_lines` (DEV-4493), `dms_chart_of_accounts` (is_leaf + inflation_adjustment_flag), `dms_coefficient_acc_periods`, `dms_accounting_periods`; -> `baas-document-templates` + `baas-templates-merge` (PDF). `mfe-trial-balance` consume `baas-trial-balance`, `baas-accounting-periods`, `baas-chart-of-accounts`.

**1683 (Cuadro de Balance / Balance General):** `baas-balance-sheet` lee `dms_journal_entries`/`dms_journal_entry_lines` (DEV-4493), `dms_chart_of_accounts` (parent_id jerarquia + is_leaf + level + code), `dms_accounting_periods`; -> `baas-document-templates` + `baas-templates-merge` (PDF). `mfe-balance-sheet` consume `baas-balance-sheet`, `baas-accounting-periods`, `baas-chart-of-accounts`.

**1687 (Balances Personalizados):** `baas-custom-report-balance` lee `dms_custom_accounting_reports`/`dms_custom_accounting_report_accounts` (definicion informe, 1615/DEV-4486), `dms_journal_entries`/`dms_journal_entry_lines` (DEV-4493, desde su propio dominio), `dms_chart_of_accounts`, `dms_accounting_periods`; -> `baas-document-templates` + `baas-templates-merge` (PDF). `mfe-custom-report-balance` consume `baas-custom-report-balance`, `baas-custom-accounting-reports` (selector de informes), `baas-accounting-periods`.

**1807 (Aplicar Saldos):**
- `baas-supplier-balance-applications` lee/actualiza `dms_supplier_invoices` + `dms_supplier_invoice_installments` (comprobantes deudor/acreedor + cuotas: paid_flag + applied_amt).
- `baas-supplier-balance-applications` -> `baas-supplier-accounts` (Sub Cuenta / Cuenta Corriente), `baas-partners` (Proveedor).
- El signo Deudor/Acreedor sale de la config de comprobantes (`voucher_type_account_nature_id`, US-1716/1790). Considera comprobantes de cuenta corriente y los generados por Transferencias (1768).

**1815 (Facturacion venta repuestos):** `baas-spare-part-sale-invoices` consume: baas-partners (cliente, IVA, domicilio, linea credito, percepciones), baas-lookup-companies (agente percepcion, listados IVA/IIBB), baas-commercial-catalog (repuesto/precio/impuesto), baas-kardex (costo), baas-accounting-concepts (concepto/grava/ejercicio + imputaciones de venta), baas-albaranes (lotes + genera remito), baas-lookup-voucher-types (FC/formularios), baas-lookup-sale-points + baas-lookup-voucher-booklets (punto de venta/talonario), baas-iibb-padron (padron IIBB epica 1589), baas-lookup-so-payment-conditions (condicion de pago), baas-document-templates + baas-templates-merge (PDF). Integracion ARCA (numero electronico) pendiente.


**1755 (Pedidos del Taller):** `baas-workshop-orders` consume/se relaciona con:
- `baas-work-orders` (dms_work_orders): Orden de Reparacion origen (1:1); el flujo de creacion de la OR dispara la creacion automatica del pedido (US-1859).
- `acm_awr_work_order_charges` (baas-lookup-work-order-charges): Cargo I/C/G del detalle (CIERRA el consumo inconcluso de 1760).
- `rel_spare_parts_workshop_repairs` (dominio turnos): trazabilidad del repuesto/trabajo origen de la OR.
- `baas-commercial-catalog` (dms_products_catalog): maestro de repuestos (repuesto codificado).
- `baas-sale-orders`: reutiliza los SP de reserva/liberacion/rechazo (sp_sale_order_item_reserve_products / release_products / items_reject).
- `baas-purchase-orders` (dms_purchase_order_items): pedir al proveedor (reutiliza flujo OC de OV, DMSDELIVER-1253); ALTER + FK purchase_order_item_workshop_order_id para ligar la linea de OC al pedido (US-1871).
- `baas-document-templates` + `baas-templates-merge`: impresion PDF del pedido (US-1869).



**1794 (Adecuaciones Unidades Usadas / Toma BU / Mandato / Movimientos Comerciales):**
> **DECISION FINAL 18/09 (Clara/TL):** los Movimientos Comerciales NO son tabla/BAAS nuevo: son DOS ALTER sobre tablas existentes.
> - **Movimiento VENTAS (1814)** -> ALTER sobre `dms_spare_part_sale_invoices` (facturacion ventas, 1815).
> - **Movimiento COMPRAS (1921)** -> ALTER sobre `dms_supplier_invoices` (comprobantes de proveedores, DEV-1055/1711).
> Simetria: el comprobante de venta ES el movimiento de ventas; el comprobante de proveedor ES el de compras. Se DESCARTARON las tablas propias del 17/09.
- `baas-used-vehicle-vouchers` escribe DOS movimientos al confirmar Toma BU/FCBU: en `dms_spare_part_sale_invoices` (VENTAS, FK `used_vehicle_voucher_sale_movement_id`, solo si "Credito en Ventas") y en `dms_supplier_invoices` (COMPRAS, FK `used_vehicle_voucher_purchase_movement_id`, SIEMPRE - US-1921/1637 C19). NCBU genera contrasiento (fila NC, importes negativos, FK autorref origin_movement_id) en AMBAS (US-1712). Debito en Proveedores no genera el de ventas.
- `baas-used-vehicle-vouchers` -> `baas-stock-units`: genera la unidad usada (condicion Usado, tipo toma Propio, estado Por Venir); la anulacion (1751) recalcula composicion y decide baja/permanencia de la unidad.
- `baas-used-vehicle-vouchers` -> `baas-partners` (cliente historico + proveedor emisor), `baas-accounting-periods` (valida periodo/ejercicio abierto para la FCBU), `baas-lookup-branches`/`baas-lookup-user-sectors` (sucursal/sector), `baas-lookup-currencies` (moneda), `baas-document-templates`+`baas-templates-merge` (impresion/descarga).
- `baas-mandate-vouchers` -> `baas-stock-units`: genera unidad tipo toma Consignacion, estado Por Venir; anular (1752) valida unidad en Por Venir y la quita del stock. -> `baas-partners` (cliente propietario). Numeracion via acm_awr_document_sequences (MA-). NO genera movimiento comercial.
- **ALTER movimiento VENTAS sobre `dms_spare_part_sale_invoices`** (US-1814, alineado a col I del Excel de Clara): agrega origin_module (VARCHAR50 codigo por modulo, sin tabla tecnica), origin_operation_id, origin_movement_id (FK autorref contrasiento), sector (FK acm_awr_user_sectors), voucher_booklet (talonario), vencimiento, saldo pendiente, datos historicos cliente (CUIT/provincia/cond IVA), tasas, alicuota/importe IVA, alic percepciones IVA/IIBB, imp internos, movement_state (Estado), libro_iva_flag, moneda, cotizacion, vendedor (users), journal_entry_id (hook contable Clara DMSDISCOV-165/175), anulacion. Todos NULL.
- **ALTER movimiento COMPRAS sobre `dms_supplier_invoices`** (US-1921): agrega origin_module, origin_operation_id (comprobante proveedor 1711), origin_movement_id (FK autorref contrasiento), vat_type_id (TipoIva -> FK acm_awr_vat_types existente), period (AAAAMM), iva_alicuota, iva_computable_amt, movement_balance_amt (Saldo), apply_tax_flag, movement_state. Todos NULL. Foco IVA Compras. Campos ya existentes (proveedor=partner_id, CAI, importes, retention_flag, etc.) NO se agregan.
- **Regla nullabilidad (TL 18/09):** respetar NOT NULL existentes de ambas tablas; campos nuevos por ALTER = NULL. **DevOps:** ninguno para los movimientos (ALTER sobre tablas existentes).
- `baas-units-proforma` (boleto) -> dispara Toma BU / carga de Factura BU de `baas-used-vehicle-vouchers` cuando el usado es medio de pago; canal autocargado = Tradicional (desde boleto) vs Usados (independiente).
- **Discrepancia de nombre documentada:** `dms_spare_part_sale_invoices` (nombre de 1815, "spare_part") y `dms_supplier_invoices` se usan como repositorio de movimientos ventas/compras respectivamente. El rename a nombres genericos se descarto por costo/riesgo.
