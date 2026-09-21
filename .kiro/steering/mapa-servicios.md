# Mapa de Servicios - DMS Delivery

> **Documento VIVO / acumulativo.** Cada vez que se mapea un repo/servicio nuevo o se crea/analiza un DER
> (en `analyze-us` o al crear una TC en `create-task`), se AGREGA/ACTUALIZA su entrada aca para que los
> futuros analisis lo tengan disponible sin re-mapear. Es el INDICE VIVO de servicios/tablas: entradas
> compactas (una fila por servicio: BAAS/MFE, tabla principal, funcion; + relacion service-to-service si aplica).
> El detalle profundo (paths de Model/Action, campos exactos) vive en el ANALISIS de cada epica
> (`erd-documents/DMSDELIVER-XXXX/`), NO aca, para que el mapa escale sin inflar el contexto.

## BAAS Existentes

| BAAS | Tablas principales | Función |
|------|-------------------|---------|
| `baas-commercial-catalog` | `dms_products_catalog` | Ficha de repuesto (costos, última compra, CPP, unidades de medida, factor conversión) |
| `baas-kardex` | `dms_inventory_kardex`, `dms_inventory_kardex_vw` | Kardex de inventario (movimientos de stock, costos de ingreso/egreso) |
| `baas-albaranes` | `dms_albaran`, `dms_albaran_lines` | Remitos de ingreso/egreso (recepción de mercadería) |
| `baas-supplier-accounts` | `dms_supplier_accounts`, `acm_awr_supplier_account_statuses` | Cuentas corrientes de proveedores |
| `baas-lookup-branches` | `acm_awr_branches`, `rel_branch_sectors` | Sucursales + sectores por sucursal |
| `baas-branches-types` | `acm_awr_branches_type` | Tipos de sucursal (CRUD) |
| `baas-lookup-user-sectors` | `acm_awr_user_sectors` | Sectores de usuario |
| `baas-lookup-account-natures` | `acm_awr_account_natures` | Naturaleza de cuenta (Deudora/Acreedora) |
| `baas-lookup-voucher-types` | `acm_awr_voucher_types`, `acm_awr_voucher_type_forms` | Tipos de comprobante + formularios (emit/receive) |
| `baas-lookup-balance-transfer-parties` | `acm_awr_balance_transfer_parties` | Tipos de parte en transferencia (supplier/customer/none) |
| `baas-lookup-print-forms` | `acm_awr_print_forms` | Formas de impresión (no_print/preprinted/with_header) |

---

## BAAS Nuevos (Épica DEV-1055 - Compras en Cuenta Corriente)

| BAAS | Tablas principales | Función |
|------|-------------------|---------|
| `baas-supplier-invoices` | `dms_supplier_invoices`, `dms_supplier_invoice_details`, `dms_supplier_invoice_perceptions`, `dms_supplier_invoice_installments` | CRUD comprobantes de proveedores en cuenta corriente (cabecera + detalle + percepciones + cuotas) + endpoints void y adjust-period |
| `baas-closed-periods` | `dms_closed_periods` | CRUD periodos cerrados (mes/año) |
| `baas-supplier-account-reports` | Views/functions sobre `dms_supplier_invoices` y relacionadas | Informes de cuenta corriente: Resumen de Cuenta, Saldos, Saldos Contables, Movimientos Pendientes |
| `baas-spare-part-invoices` | `dms_spare_part_invoices`, `dms_spare_part_invoice_items` | CRUD comprobantes de repuestos + lógica automática de actualización de ficha (via baas-commercial-catalog) y kardex (via baas-kardex) |
| `baas-balance-transfers` | `dms_balance_transfers` | CRUD transferencias de saldos + lógica automática de generación de comprobantes DB/CR en dms_supplier_invoices |
| `baas-lookup-voucher-booklets` | `acm_awr_voucher_booklets` | ABM Talonarios |
| `baas-lookup-sale-points` | `acm_awr_sale_points`, `rel_sale_point_vouchers` | ABM Puntos de Venta + sub-listado de comprobantes por PV |

## BAAS Nuevos (Épica DEV-1584 - Imputaciones Automaticas Caja)

| BAAS | Tablas principales | Función |
|------|-------------------|---------|
| `baas-cash-accounting-postings` | `dms_cash_accounting_postings` | CRUD imputaciones automaticas de caja + copy-between-periods |
| `baas-lookup-cash-posting-forms` | `acm_awr_cash_posting_forms` | Solo lectura - Formas de cobro/pago (Cheque Tercero, Deposito, Efectivo, etc) |

## BAAS Nuevos (Épica DMSDELIVER-1555 - Imputaciones Automaticas Cuentas Bancarias - TC DEV-4396)

> **Nota:** Repos aún NO creados (solicitados en DevOps DEV-4395). Mapeados por anticipado.

| BAAS | Tablas principales | Función |
|------|-------------------|---------|
| `baas-lookup-financial-institutions` | `acm_awr_financial_institutions` | ABM Instituciones Financieras (Banco/Billetera). Codigo unico, active_flag |
| `baas-lookup-bank-accounts` | `acm_awr_bank_accounts` | ABM Cuentas Bancarias (FK institucion activa + tipo + moneda). Numero unico |
| `baas-lookup-bank-account-types` | `acm_awr_bank_account_types` | Solo lectura - Tipos de Cuenta (Cuenta Corriente / Caja de Ahorro) |
| `baas-lookup-bank-operation-types` | `acm_awr_bank_operation_types` | Solo lectura - Tipos de Operacion (Valores a Depositar/Acreditar, General, Valores Rechazados) |
| `baas-bank-account-postings` | `dms_bank_account_postings` | Imputaciones Automaticas de Cuentas Bancarias (find/read/update). Generacion automatica al copiar ejercicio (via baas-accounting-periods CopyService). Sin create manual, sin delete (inactiva por active_flag) |

## BAAS Nuevos (Épica DMSDELIVER-1563 - Imputaciones Automaticas Tarjetas - TC DEV-4432)

> **Nota:** Repos solicitados en DevOps DEV-4434. Epica bajo DEV-1584. Patron espejo de Caja (create manual + copy).

| BAAS | Tablas principales | Función |
|------|-------------------|---------|
| `baas-lookup-bank-cards` | `acm_awr_bank_cards` | ABM Tarjetas Bancarias (admin). FK a institucion financiera (solo activas). Codigo unico. Flags own_flag (Propia Si/No) y active_flag (Estado) |
| `baas-bank-card-postings` | `dms_bank_card_postings` | Imputaciones de Tarjetas (find/read/create/update/copy). Create manual + copy al copiar ejercicio (patron Caja). UQ Tarjeta+Ejercicio. "Propia" derivada por JOIN de la tarjeta (no se persiste). Sin delete (inactiva por active_flag) |

---

## MFE Existentes (referencia)

| MFE | Categoría menú | Función |
|-----|---------------|---------|
| MFE de Sucursales (Admin) | Admin > Maestro de Instancias | ABM de sucursales (ampliado con sección sectores) |

---

## MFE Nuevos (Épica DEV-1055)

| MFE | Categoría menú | Función |
|-----|---------------|---------|
| `mfe-supplier-invoices` | Proveedores | Listado, Alta y Consulta de Comprobantes de Proveedores |
| `mfe-closed-periods` | Proveedores | Listado y ABM de Periodos Cerrados |
| `mfe-admin-lookup-voucher-types` | Admin > Comprobantes | ABM de Códigos y Tipos de Comprobante |
| `mfe-supplier-invoice-void` | Proveedores | Anulación de Comprobantes |
| `mfe-supplier-invoice-period-adjustment` | Contabilidad | Ajuste de Periodo de Comprobantes |
| `mfe-supplier-account-reports` | Proveedores | Informes de Cuenta Corriente (4 vistas: Resumen, Saldos, Saldos Contables, Movimientos Pendientes) |
| `mfe-spare-part-invoices` | Inventarios y Suministros | Ingreso de Comprobantes de Repuestos |
| `mfe-balance-transfers` | Proveedores + Marketing | Transferencias de Saldos (2 módulos DMS, mismo MFE) |
| `mfe-admin-lookup-voucher-booklets` | Admin > Comprobantes | ABM Talonarios |
| `mfe-admin-lookup-sale-points` | Admin > Comprobantes | ABM Puntos de Venta |

## MFE Nuevos (Épica DEV-1584 - Imputaciones Automaticas Caja)

| MFE | Categoría menú | Función |
|-----|---------------|---------|
| `mfe-cash-accounting-postings` | Contabilidad (desde mfe-accounting-postings) | ABM Imputaciones Automaticas de Caja (CRUD + copy-between-periods) |

## MFE Nuevos (Épica DMSDELIVER-1555 - Imputaciones Automaticas Cuentas Bancarias - TC DEV-4396)

> **Nota:** Repos aún NO creados (solicitados en DevOps DEV-4395). Mapeados por anticipado.

| MFE | Categoría menú | Función |
|-----|---------------|---------|
| `mfe-admin-lookup-financial-institutions` | Admin > Maestro de Instancias | ABM Instituciones Financieras |
| `mfe-admin-lookup-bank-accounts` | Admin > Maestro de Instancias | ABM Cuentas Bancarias |
| `mfe-bank-account-postings` | Contabilidad (desde mfe-accounting-postings, modulo `bank_items`) | Busqueda y Edicion/Inactivacion de Imputaciones de Cuentas Bancarias (sin alta manual, sin delete). Acceso via landing (cambiar url de `#` a `/mfe/bank-account-postings/`) |

## MFE Nuevos (Épica DMSDELIVER-1563 - Imputaciones Automaticas Tarjetas - TC DEV-4432)

> **Nota:** Repos solicitados en DevOps DEV-4434. Epica bajo DEV-1584.

| MFE | Categoría menú | Función |
|-----|---------------|---------|
| `mfe-admin-lookup-bank-cards` | Admin > Maestro de Instancias | ABM Tarjetas Bancarias |
| `mfe-bank-card-postings` | Contabilidad (desde mfe-accounting-postings) | ABM Imputaciones de Tarjetas (find/read/create/update/copy). "Propia" derivada de la tarjeta. Acceso via landing (url a `/mfe/bank-card-postings/`) |

## BAAS y MFE Nuevos (Épica DMSDELIVER-1584 - Imputaciones Automaticas Varias - TC DEV-4446)

> **Nota:** Repos solicitados en DevOps DEV-4445. Epica bajo DEV-1584. Patron espejo de Caja/Tarjetas + Contrapartidas (baas-offset-accounts).

| BAAS | Tablas principales | Función |
|------|-------------------|---------|
| `baas-lookup-miscellaneous-posting-types` | `acm_awr_miscellaneous_posting_types` | Solo lectura - Tipo de Imputacion (Adelanto en cuenta / Toma de Usados). Precarga |
| `baas-miscellaneous-postings` | `dms_miscellaneous_postings` | Imputaciones Varias (find/read/create/update/copy). Create manual + copy al copiar ejercicio. UQ Operacion+Sector+Condicion por Ejercicio+Tipo. Sin delete (inactiva por active_flag, lleva deleted_flag por ser dms_) |

| MFE | Categoría menú | Función |
|-----|---------------|---------|
| `mfe-miscellaneous-postings` | Contabilidad > Imputaciones > Varias (desde mfe-accounting-postings) | ABM Imputaciones Varias con toggle Adelantos en Cuenta / Toma de Usados. Reutiliza acm_awr_operation_types (Compra/Venta), acm_awr_user_sectors (Sector, solo si Venta), acm_awr_so_payment_conditions (Condicion) |

## BAAS y MFE Nuevos (Épica DMSDELIVER-1595 - Imputaciones Automaticas Productos Bancarios - TC DEV-4453)

> **Nota:** Repos solicitados en DevOps DEV-4452. Epica bajo DEV-1584. Patron espejo de imputaciones + offset-accounts.

| BAAS | Tablas principales | Función |
|------|-------------------|---------|
| `baas-lookup-bank-product-types` | `acm_awr_bank_product_types` | Solo lectura - Tipo de Producto Bancario (Cuenta Bancaria / Tarjeta Bancaria). Precarga |
| `baas-lookup-bank-product-events` | `acm_awr_bank_product_events` | Solo lectura - Descripcion/evento del producto bancario (FK al tipo, condicionada). Precarga: 25 eventos Cuenta + 7 Tarjeta. El front filtra por type_id |
| `baas-bank-product-postings` | `dms_bank_product_postings` | Imputaciones de Productos Bancarios (find/read/create/update/delete/copy). Create manual + copy. SI admite delete logico real (deleted_flag, US-1599 C4). UQ Tipo+Descripcion(evento) por Ejercicio |

| MFE | Categoría menú | Función |
|-----|---------------|---------|
| `mfe-bank-product-postings` | Contabilidad > Imputaciones (desde mfe-accounting-postings) | ABM Imputaciones de Productos Bancarios. Descripcion condicionada por Tipo (combo dependiente). Tipo es filtro/logica pero NO columna del listado (US-1597 C2). Acceso via landing (url a `/mfe/bank-product-postings/`) |

## BAAS y MFE Nuevos (Épica DMSDELIVER-1600 - Imputaciones Automaticas Diferencias de Cambio - TC DEV-4461)

> **Nota:** Repos solicitados en DevOps DEV-4460. Epica bajo DEV-1584. La MAS SIMPLE de la familia: 1 sola tabla nueva, sin tablas tecnicas (Moneda reutiliza acm_awr_currencies).

| BAAS | Tablas principales | Función |
|------|-------------------|---------|
| `baas-exchange-difference-postings` | `dms_exchange_difference_postings` | Imputaciones de Diferencias de Cambio (find/read/create/update/copy). Create manual + copy al copiar ejercicio. UQ Moneda+Ejercicio. Sin delete funcional (inactiva por active_flag; lleva deleted_flag por ser dms_). FK a acm_awr_currencies (Moneda) |

| MFE | Categoría menú | Función |
|-----|---------------|---------|
| `mfe-exchange-difference-postings` | Contabilidad > Imputaciones > Diferencias de Cambio (desde mfe-accounting-postings) | ABM Imputaciones de Diferencias de Cambio. Selector de Moneda (baas-lookup-currencies). Acceso via landing (url a `/mfe/exchange-difference-postings/`) |

## BAAS y MFE Nuevos (Épica DMSDELIVER-1605 - Configuracion de Asientos Modelos - TC DEV-4467)

> **Nota:** Repos solicitados en DevOps DEV-4466. Epica bajo DEV-1584. NO es imputacion: es cabecera-detalle (1:N) y modulo DMS propio (object_title='Contabilidad'), NO va por landing.

| BAAS | Tablas principales | Función |
|------|-------------------|---------|
| `baas-model-journal-entries` | `dms_model_journal_entries` (cabecera), `dms_model_journal_entry_lines` (detalle) | Asientos Modelos (find/read/create/update/delete/copy). Un solo BAAS maneja cabecera + lineas (patron baas-units-proforma). Cada linea = Cuenta Contable (dms_chart_of_accounts) + Centro de Costo (dms_cost_centers), ambos del mismo Ejercicio (US-1606 C5). code VARCHAR(50) univoco por Ejercicio (numerico validado en servicio). Borrado LOGICO (deleted_flag) por regla dms_ aunque US-1608 pedia fisico. Create manual + copy |

| MFE | Categoría menú | Función |
|-----|---------------|---------|
| `mfe-model-journal-entries` | Contabilidad (modulo DMS propio, object_title='Contabilidad') | ABM Asientos Modelos con grilla de lineas (Cuenta Contable + Centro de Costo). Codigo/Descripcion de Cuenta se autocompletan. Eliminacion con modal de confirmacion (backend logico). NO va por landing mfe-accounting-postings |

## BAAS y MFE Nuevos (Épica DMSDELIVER-1589 - Import de Padron de IIBB - TC DEV-4475)

> **Nota:** Epica bajo DEV-1584. Repos solicitados en DevOps DEV-4472. Playbook en DevOps DEV-4473. Scripts en DevOps DEV-4474. Flujo de importacion ASINCRONO (S3 + import-requests + SQS + lambda + iaas-ansible-middleware + playbook + batch + user-notifications).

| BAAS | Tablas principales | Función |
|------|-------------------|---------|
| `baas-iibb-padron` | `dms_iibb_padron_imports` (cabecera/historial), `dms_iibb_padron` (detalle) | Import de Padron de IIBB (ARBA-Buenos Aires). Recibe POST import/requests desde el MFE y consume baas-import-requests (crea log + encola SQS). Expone find/read del historial de cargas (US-1591) y read del padron para otros modulos (% retencion/percepcion). Patron cabecera-detalle en un solo BAAS. Tabla staging stg_iibb_padron_import (la crea DevOps, no va al DER). Comandos: iibb_padron.find/read/import |

| BATCH | Consume | Función |
|-------|---------|---------|
| `batch-iibb-padron-import` | baas-import-requests, baas-user-notifications | Procesa el .txt del padron (endpoint /execute-import-iibb-padron). BCP a stg_iibb_padron_import (.fmt 10 campos delimitados por ';'), SP sp_validate_iibb_padron_import valida C4-C11 (incluye validacion del separador), vuelca filas OK a dms_iibb_padron creando la cabecera dms_iibb_padron_imports. Notifica al usuario |

| MFE | Categoría menú | Función |
|-----|---------------|---------|
| `mfe-iibb-padron` | Contabilidad (modulo DMS, object_title='Contabilidad') | Import de Padron de IIBB: listado del historial de cargas (US-1591), drag&drop del archivo, subida a S3, disparo de importacion, mensajes de error (C3-C11), advertencia C14 (duplicado mes/anio, no bloquea) |

## Modificacion tabla existente (Épica DMSDELIVER-1123 - Sumar campos a Cuentas Contables - TC DEV-4481)

> **Nota:** Epica bajo DEV-1584. NO hay repos ni tablas nuevas. ALTER TABLE sobre dms_chart_of_accounts (existente) + modificacion de baas-chart-of-accounts y mfe-chart-of-accounts. Sin DevOps (el dev lleva el ALTER a STAGE/PROD). Subtareas L1 (DEV-4482) y L4 (DEV-4483).

Campos agregados a `dms_chart_of_accounts`:
- `chart_of_account_include_snapon_flag` NUMERIC(1) DEFAULT 0 - Incluir en Reporte SnapOn (US-1653 C6)
- `chart_of_account_inflation_adjustment_flag` NUMERIC(1) DEFAULT 0 - Ajusta por Inflacion (US-1670 C1/C2)
- `chart_of_account_adjustment_account_id` INTEGER (FK autorreferencial, nullable) - Cuenta de Ajuste del mismo Ejercicio (US-1670 C3/C4). Obligatoria si Ajusta por Inflacion=1 (C5). NO confundir con parent_id (jerarquia) ni copy_id (copia de ejercicio).
- **Nota:** el Centro de Costo (US-1653 C1-C5: `chart_of_account_cost_center_id` + `chart_of_account_cost_center_rule_type_id`) YA estaba implementado. Import masivo de estos 3 campos NO esta en alcance (US no lo piden).

## BAAS y MFE Nuevos (Épica DMSDELIVER-1615 - Informes Personalizados Contables - TC DEV-4486)

> **Nota:** Epica bajo DEV-1584. Repos solicitados en DevOps DEV-4484. Scripts en DevOps DEV-4485. Patron cabecera-detalle en un solo BAAS (molde baas-model-journal-entries). NO va por landing.

| BAAS | Tablas principales | Función |
|------|-------------------|---------|
| `baas-custom-accounting-reports` | `dms_custom_accounting_reports` (cabecera), `dms_custom_accounting_report_accounts` (detalle) | Informes Personalizados Contables (find/read/create/update/delete/copy). Un solo BAAS maneja cabecera (Ejercicio + Codigo + Nombre) + detalle (Cuentas Contables + Signo). Signo = flag NUMERIC(1) 1=Suma/0=Resta (el front lo muestra como combo, el servicio traduce). code VARCHAR(50) UQ por Ejercicio (US-1647 C6, numerico validado en servicio). Cuentas del mismo Ejercicio (C4) a nivel hoja. Borrado LOGICO. Copy al copiar ejercicio (via baas-accounting-periods) |

| MFE | Categoría menú | Función |
|-----|---------------|---------|
| `mfe-custom-accounting-reports` | Contabilidad (modulo DMS, object_title='Contabilidad') | ABM + consulta de Informes Personalizados: listado (Ejercicio/Codigo/Nombre) con filtros (+Cuenta Contable), form cabecera-detalle con grilla de cuentas y combo Signo (Suma/Resta), consulta con detalle. Comandos: custom_accounting_reports.find/read/create/update/delete |

## BAAS y MFE Nuevos (Épica DMSDELIVER-1575 - Registro de Asientos Contables Manuales - TC DEV-4493)

> **Nota:** Epica bajo DEV-1584. Repos solicitados en DevOps DEV-4492. Scripts en DevOps DEV-4499. Patron cabecera-detalle en un solo BAAS (molde baas-model-journal-entries). Modulo DMS bajo categoria Contabilidad, acceso via landing mfe-accounting-postings. Renumeracion via SP (sin batch).

| BAAS | Tablas principales | Función |
|------|-------------------|---------|
| `baas-lookup-journal-entry-types` | `acm_awr_journal_entry_types` | Solo lectura - Tipo de Asiento (opening/operative/closing; codes en ingles, names en espanol). Precarga IDs 1/2/3 usados por UQ parcial y SP |
| `baas-journal-entries` | `dms_journal_entries` (cabecera), `dms_journal_entry_lines` (detalle) | Asientos Contables Manuales (find/read/create/update/delete/renumber). Un solo BAAS cabecera + lineas. PK IDENTITY journal_entry_id (ID Asiento, C7). Nro de Asiento editable UQ por Ejercicio (period+number, C8). UQ parcial Apertura/Cierre unicos por Ejercicio sobre type_id IN (1,3), Operatoria libre (C16/C17). Debe/Haber NUMERIC(18,3) CHECK XOR. FK opcional a dms_model_journal_entries (C3/C5). Borrado LOGICO. Comando renumber ejecuta sp_renumber_journal_entries(period_id, user_id): Apertura primero, Cierre ultimo, resto por Fecha (US-1579 C3/C4), enfoque offset 2 pasos. Valida Ejercicio activo antes del SP (C2 US-1579) |

| MFE | Categoría menú | Función |
|-----|---------------|---------|
| `mfe-journal-entries` | Contabilidad (modulo DMS, object_title='Contabilidad', via landing mfe-accounting-postings) | ABM Asientos Contables Manuales: listado filtrado por Ejercicio (default ultimo, orden desc por Nro), alta con grilla de cuentas (Cuenta autocompleta codigo<->nombre, Debe/Haber excluyentes, Total Debe=Total Haber), edicion (Nro/Ejercicio/Forma/Tipo no editables), eliminacion con modal, accion Renumerar. Precarga cuentas si viene de Modelo. Comandos: journal_entries.find/read/create/update/delete/renumber |

## Modificacion + MFE Nuevo (Épica DMSDELIVER-1641 - Cierre de Periodo o Ejercicio - TC DEV-4501)

> **Nota:** Epica bajo DEV-1584. Repos (solo MFE) en DevOps DEV-4500. Scripts en DevOps DEV-4505. NO hay BAAS nuevo: se modifica baas-accounting-periods. OJO NOMBRES: dms_accounting_periods (existente) = EJERCICIO Contable; la tabla nueva son los PERIODOS mensuales.

| BAAS/Tabla | Tablas principales | Función |
|------------|-------------------|---------|
| `baas-accounting-periods` (modificado) | `dms_accounting_period_months` (nueva) | Genera automaticamente 1 Periodo mensual por cada mes calendario abarcado al CREAR o COPIAR un Ejercicio (US-1642 C1/C3; mes inicio/fin parciales cuentan). Estado del Periodo = FLAG closed (1=Cerrado/0=Abierto), se crea Abierto. Cierre de Periodo (US-1644): comando close (closed_flag+dt+user). Cierre de Ejercicio (US-1645): al pasar el Ejercicio a 'closed', cierra en cascada todos los periodos abiertos. UQ (period_id, year, month). Coeficientes (C4): vinculo conceptual por MM/AAAA (sin FK). Borrado logico. Comandos: accounting_period_months.find/read/close |

| MFE | Categoría menú | Función |
|-----|---------------|---------|
| `mfe-accounting-period-months` | Contabilidad (modulo DMS, object_title='Contabilidad') | Listado de Periodos Contables (Ejercicio, Nombre MM/AAAA, Estado) con filtros (US-1642 C5/C6) + cierre de Periodo con confirmacion (US-1644). Sin alta/edicion/delete manual (los periodos se generan automaticamente). Comandos: accounting_period_months.find/read/close |

## BAAS y MFE Nuevos (Épica DMSDELIVER-1671 - Informes Mayores - TC DEV-4509)

> **Nota:** Epica bajo DEV-1584. Repos en DevOps DEV-4508. NO crea tablas (es un REPORTE). Objeto nuevo: funcion SQL fn_general_ledger (el dev la lleva a prod, sin DevOps de scripts). Depende de dms_journal_entries (Asientos, DEV-4493) -> la TC va blocked by DEV-4493. Landing 'Balances y Mayores' patron mfe-accounting-postings.

| BAAS | Objeto | Función |
|------|--------|---------|
| `baas-general-ledger` | `fn_general_ledger` (funcion SQL) | Informe Mayor (ejecucion + impresion). La funcion consolida en la BASE: filtra asientos por ejercicio/fecha/CC/cuentas, aplica ajuste por inflacion (coef indice inicio/cierre, cierre 0 -> 1) y calcula saldo acumulado (running sum window function). El BAAS valida filtros (US-1672 C3-C8) y orquesta impresion. Comandos: general_ledger.find/read/print. Detalle de Comprobantes (US-1677 C4) y Consultar Movimientos (US-1678 Blocked) FUERA DE ALCANCE |

| MFE | Categoría menú | Función |
|-----|---------------|---------|
| `mfe-ledger-balances` | Contabilidad (modulo DMS landing, object_title='Contabilidad') | Landing 'Balances y Mayores' (SIN BAAS). Agrupa cards de informes; en esta epica solo Mayor activo (resto url '#': Balance Suma y Saldos, Balances, Balances Personalizados, Diario, Archivo SnapOp, Impuestos, Archivos). Comandos: ledger_balances.find/read (visibilidad por perfil) |
| `mfe-general-ledger` | Contabilidad (via landing mfe-ledger-balances) | Informe Mayor: filtros (Ejercicio, Fecha Desde/Hasta, Ajusta Inflacion, Centro de Costo opcional, grilla Cuentas nivel 'Cuenta' con toggle Incluir) + resultado (Fecha/Asiento/Leyenda/Cuenta/CC/Descripcion/Debe/Haber) + impresion Detallado/Totalizado a Pantalla/PDF/CSV (US-1677). PDF via baas-document-templates + baas-templates-merge, CSV directo |

**Relaciones service-to-service (1671):** ver `mapa-servicios-relaciones.md`.

---

## BAAS y MFE Nuevos (Épica DMSDELIVER-1679 - Balance de Sumas y Saldos - TC DEV-4515)

> **Nota:** Epica bajo DEV-1584. Repos en DevOps DEV-4514. NO crea tablas (REPORTE). Objeto nuevo: funcion SQL fn_trial_balance (el dev la lleva a prod, sin DevOps de scripts). Segundo informe de la landing 'Balances y Mayores' (mfe-ledger-balances, DEV-4509): se agrega el acceso cambiando la card 'Balance de Suma y Saldos' de url '#' a /mfe/trial-balance/. Depende de dms_journal_entries (Asientos, DEV-4493) -> blocked by DEV-4493.

| BAAS | Objeto | Función |
|------|--------|---------|
| `baas-trial-balance` | `fn_trial_balance` (funcion SQL) | Balance de Sumas y Saldos (ejecucion + impresion). Por cada cuenta nivel 'Cuenta' (is_leaf=1) del ejercicio calcula Acumulado y Periodo de Debe/Haber/Saldo. Ajuste por inflacion POR ASIENTO (coef indice inicio/cierre, cierre 0 -> 1). Filtro Saldos en cero (Si incluye cuentas sin uso). Comandos: trial_balance.find/read/print. **Acumulado vs Periodo (CONFIRMADO Clara C7):** ambos filtran asientos con Fecha <= Fecha Hasta; Periodo = rango [Desde,Hasta], Acumulado = inicio del ejercicio hasta Fecha Hasta (no incluye posteriores) |

| MFE | Categoría menú | Función |
|-----|---------------|---------|
| `mfe-trial-balance` | Contabilidad (via landing mfe-ledger-balances) | Balance de Sumas y Saldos: filtros (Ejercicio, Fecha Desde/Hasta, Ajuste Inflacion, Saldos en cero, Destino) + pantalla (una fila por cuenta con Periodo y Acumulado Debe/Haber/Saldo) + impresion PDF (via document-templates+templates-merge) / CSV 8 columnas. Se accede desde la landing (card url '#' -> /mfe/trial-balance/) |

**Relaciones service-to-service (1679):** ver `mapa-servicios-relaciones.md`.

---

## BAAS y MFE Nuevos (Épica DMSDELIVER-1683 - Cuadros de Balance / Balance General - TC DEV-4520)

> **Nota:** Epica bajo DEV-1584. Repos en DevOps DEV-4519. NO crea tablas (REPORTE). Objeto nuevo: funcion SQL fn_balance_sheet con ROLLUP jerarquico (CTE recursivo sobre parent_id). Tercer informe de la landing 'Balances y Mayores' (mfe-ledger-balances, DEV-4509): card 'Balances' de url '#' -> /mfe/balance-sheet/. Depende de dms_journal_entries (DEV-4493) -> blocked by DEV-4493. SIN discrepancia funcional pendiente (acumulado hasta Fecha Hasta = US C5 = criterio contable).

| BAAS | Objeto | Función |
|------|--------|---------|
| `baas-balance-sheet` | `fn_balance_sheet` (funcion SQL) | Cuadro de Balance / Balance General (ejecucion + impresion). Saldo acumulado por cuenta hoja (is_leaf=1) hasta Fecha Hasta (C5) + ROLLUP jerarquico: Titulo/Subtitulo/Rubro/Subrubro totalizan sus hijos via CTE recursivo (parent_id). SIN ajuste por inflacion, SIN saldos en cero (siempre todas las cuentas). Comandos: balance_sheet.find/read/print |

| MFE | Categoría menú | Función |
|-----|---------------|---------|
| `mfe-balance-sheet` | Contabilidad (via landing mfe-ledger-balances) | Cuadro de Balance: filtros (Ejercicio, Fecha Hasta, Destino) + consulta jerarquica (plan de cuentas ordenado por nivel; agrupadores muestran Total, hojas muestran Saldo) + impresion PDF (via document-templates+templates-merge) / CSV 3 columnas (Nombre, Saldo, Total). Se accede desde la landing (card 'Balances' url '#' -> /mfe/balance-sheet/) |

**Relaciones service-to-service (1683):** ver `mapa-servicios-relaciones.md`.

---

## BAAS y MFE Nuevos (Épica DMSDELIVER-1687 - Balances Personalizados - TC DEV-4525)

> **Nota:** Epica bajo DEV-1584. Repos en DevOps DEV-4524. NO crea tablas (REPORTE). Objetos nuevos: fn_custom_report_balance + fn_custom_report_balance_entries (el dev las lleva a prod, sin DevOps de scripts). Cuarto informe de la landing 'Balances y Mayores' (mfe-ledger-balances, DEV-4509): card 'Balances Personalizados' de url '#' -> /mfe/custom-report-balance/. EJECUTA los Informes Personalizados definidos en la epica 1615 (DEV-4486). Depende de dms_journal_entries (DEV-4493) -> blocked by DEV-4493. **NO confundir baas-custom-report-balance (ejecucion) con baas-custom-accounting-reports (definicion/ABM, 1615).**

| BAAS | Objeto | Función |
|------|--------|---------|
| `baas-custom-report-balance` | `fn_custom_report_balance` + `fn_custom_report_balance_entries` (funciones SQL) | Ejecucion de Balances Personalizados. Por cada cuenta del Informe Personalizado (dms_custom_accounting_report_accounts) calcula saldo (Debe-Haber) en el rango + trae el Signo del informe (US-1688). Consulta de asientos que componen el saldo de una cuenta (US-1689). Lee dms_journal_entries/lines desde su propio dominio (no HTTP a baas-journal-entries). Totalizador Deudor/Acreedor (US-1690 C5). Comandos: custom_report_balance.find/read/print. FUERA DE ALCANCE: drill-down a Movimientos del asiento (US-1689 C4 / US-1691 Blocked) |

| MFE | Categoría menú | Función |
|-----|---------------|---------|
| `mfe-custom-report-balance` | Contabilidad (via landing mfe-ledger-balances) | Balance Personalizado: filtros (Ejercicio, Balance Personalizado, Fecha Desde/Hasta) + listado por cuenta (Cuenta/Descripcion/Saldo/Signo) + consulta de asientos (drill-down, vista dentro del MFE) + descarga Pantalla/PDF/CSV con totalizador Deudor/Acreedor. Se accede desde la landing (card url '#' -> /mfe/custom-report-balance/) |

**Relaciones service-to-service (1687):** ver `mapa-servicios-relaciones.md`.

---

## BAAS y MFE Nuevos (Épica DMSDELIVER-1696 - Informe Diario - TC DEV-4532)

> **Nota:** Epica bajo DEV-1584. Repos en DevOps DEV-4531. REPORTE (sin tablas): objeto nuevo funcion SQL fn_daily_report. Quinto informe de la landing 'Balances y Mayores' (mfe-ledger-balances). Blocked by DEV-4493 (Asientos).

| BAAS | Objeto | Función |
|------|--------|---------|
| `baas-daily-report` | `fn_daily_report` (funcion SQL) | Informe Diario (Libro Diario). Listado PLANO cronologico de las lineas de asiento del Ejercicio en el rango [Fecha Desde, Fecha Hasta] (JOIN cabecera-detalle, sin agregacion ni acumulado). Ajuste por inflacion POR ASIENTO (C8). Trae codigo de Centro de Costo por linea. tipoDiario (DEFINITIVO/PROVISORIO) lo resuelve el BAAS por estado del Ejercicio (FK accounting_period_status_id -> acm_awr_financial_statements). Comandos: daily_report.find/read/print |

| MFE | Categoría menú | Función |
|-----|---------------|---------|
| `mfe-daily-report` | Contabilidad (via landing mfe-ledger-balances) | Informe Diario: filtros (Ejercicio, Fecha Desde/Hasta, Ajuste Inflacion, Destino) + pantalla (asientos con sus cuentas) + PDF (document-templates+templates-merge) / CSV 9 columnas A-I. Card 'Diario' de la landing (# -> /mfe/daily-report/) |

## BAAS y MFE Nuevos (Épica DMSDELIVER-1523 - Imputaciones Transferencias de Repuestos - TC DEV-4541)

> **Nota:** Epica bajo DEV-1584. Repos en DevOps DEV-4539, scripts DEV-4540. ABM (patron espejo Imputaciones de Caja). Tabla nueva dms_stock_transfer_postings. Familia de imputaciones (landing mfe-accounting-postings).

| BAAS | Tablas principales | Función |
|------|-------------------|---------|
| `baas-stock-transfer-postings` | `dms_stock_transfer_postings` | Imputaciones de Transferencias de Stock de Repuestos entre sucursales (find/read/create/update/delete/print/copy). FK: Ejercicio, Sucursal Origen/Destino (acm_awr_branches), Marca (acm_awr_spare_part_brands), 2 Conceptos Contables nullable (Original/Terceros). CHECK origen!=destino (C3). UQ Origen+Destino+Marca por Ejercicio (C4). Borrado logico. Copy al copiar ejercicio |

| MFE | Categoría menú | Función |
|-----|---------------|---------|
| `mfe-stock-transfer-postings` | Contabilidad > Imputaciones (via landing mfe-accounting-postings) | ABM Imputaciones Transferencias de Repuestos + impresion PDF (columnas Origen/Destino/Marca/Original/Tercero). Selectores: baas-lookup-branches, baas-lookup-spare-part-brands, baas-accounting-concepts |

## Adecuaciones (Épica DMSDELIVER-1618 - Stock de Unidades - TC DEV-4547)

> **Nota:** Epica bajo DEV-49. ADECUACIONES sobre modulos EXISTENTES (baas-stock-units / mfe-stock-units). SIN repos ni tablas nuevas. Solo ALTER (stock_unit_pre_paid_flag, US-1765) + precarga estados (acm_awr_stock_unit_statuses: sold_invoiced, US-1878/1844). SIN DevOps. 8 subtareas (L1..L8). Status de API Orders = runtime (no persiste, decision Paula).

| Servicio EXISTENTE | Se toca | Función |
|--------------------|---------|---------|
| `baas-stock-units` | dms_stock_units + state machine (StockUnitState + StateTransitionResolver) | ALTER pre_paid_flag; nuevo estado sold_invoiced + transiciones DVtoVF/VFtoNV; transicion available->to_come (Devolver, 1870); eliminar Demo; derivar Disponibilidad del Estado (1844); autocompletar impuesto por categoria (1622) |
| `mfe-stock-units` | grilla (StockNewUnitTable/StockUsedUnitTable), ficha, acciones | Pestanas por canal (1620), columnas por pestana (1621), botones alta (1619), Estado+Disponibilidad separados (1844), acciones Recibir/Pre-pagar/Precio venta/Devolver, quitar switch Ovalo (1862, campo QUEDA en DB), bloquear info comercial usados (1774), Sitio->Deposito (1786) |

## Adecuaciones (Épica DMSDELIVER-1793 - Movimiento de Unidades - TC DEV-4556)

> **Nota:** Epica bajo DEV-49. ADECUACIONES sobre baas-unit-movements / mfe-unit-movements. SIN repos nuevos. ALTER dms_unit_movements + precarga tipos (acm_awr_unit_movement_types). SIN DevOps. 8 subtareas. Subtarea L1 (DEV-4557) blocked by DEV-4361 (Puntos de Venta). Pendiente: PV electronico para remito (en revision Paula).

| Servicio EXISTENTE | Se toca | Función |
|--------------------|---------|---------|
| `baas-unit-movements` | dms_unit_movements (ALTER) | Campos nuevos: deposito destino, cliente destino (dms_partners), punto de venta (acm_awr_sale_points), nro remito, parent_id autorref (Salida<->Entrada), referencia logistica. Logica traslado interno (1728)/externo (1729), entradas automaticas (1863/1877), recepcion que genera Entrada (1860). Recepcion se resuelve con el movimiento de Entrada (created_dt+responsible_id), sin columnas extra |
| `mfe-unit-movements` | grilla + pantallas | Grilla adecuada (1785, nomenclatura tipos), traslado interno/externo (se disparan desde mfe-stock-units), consulta de remito (1668, PDF), accion Recibir (1860, solo usuarios con acceso al deposito destino) |

---

## BAAS y MFE Nuevos (Épica DMSDELIVER-1807 - Aplicar Comprobantes / Aplicar Saldos - TC DEV-4579)

> **Nota:** Epica bajo DEV-4349 (COMPRAS). Repos en DevOps DEV-4577, scripts DEV-4578. Es la CONTRACARA de Transferencia de Saldos (1767): mientras la transferencia MUEVE saldos y genera comprobantes DB/CR, la aplicacion VINCULA/NETEA comprobantes con saldo deudor vs acreedor dentro de una Sub Cuenta (matcheo de partidas abiertas). Solo se construye PROVEEDORES (US-1808). US-1809 (Clientes) BLOQUEADA (ver nota al pie).

| BAAS | Tablas principales | Función |
|------|-------------------|---------|
| `baas-supplier-balance-applications` | `dms_supplier_balance_applications` (cabecera), `dms_supplier_balance_application_details` (detalle) | Aplicacion de Saldos de Proveedores (find/read/create). Cabecera+detalle en un solo BAAS (patron units-proforma). Cabecera = comprobante DEUDOR seleccionado (C6) + Saldo a Aplicar; detalle = 1 fila por comprobante ACREEDOR aplicado (C7/C8) + Monto a Saldar. Al confirmar (C11): marca paid_flag / guarda remanente. ALTER applied_amt sobre dms_supplier_invoices (sin cuotas) y dms_supplier_invoice_installments (con cuotas). Validacion C9 (Saldo a Aplicar == sumatoria Montos a Saldar). Aplicacion SIEMPRE en pesos (USD->ARS con TC del comprobante origen). Sin update/delete (no se edita/deshace una aplicacion confirmada) |

| MFE | Categoría menú | Función |
|-----|---------------|---------|
| `mfe-supplier-balance-applications` | Proveedores (modulo DMS, object_title='Proveedores') | Pantalla Aplicar Saldos: selector Proveedor (ID/Nombre) + Sub Cuenta (filtrada por CC del proveedor), Listado de Comprobantes con saldo DEUDOR (cada cuota impaga = una fila, C5) para elegir 1 + Saldo a Aplicar, Listado de Comprobantes a Aplicar con saldo ACREEDOR (C7) para elegir 1+ con Monto a Saldar, validacion de diferencia (C9) y cancelar (C10). Comandos: supplier_balance_applications.find/read/create |

**Remanente (CONFIRMADO Clara 03/09):** comprobante SIN cuotas -> remanente a nivel comprobante (supplier_invoice_applied_amt), se ve consolidado. Comprobante CON cuotas -> remanente a nivel cuota (supplier_invoice_installment_applied_amt), en el listado se ven las cuotas por separado. La FK a cuota (debit/credit_installment_id) va informada solo cuando la fila aplicada es una cuota.

**US-1809 (Aplicar Saldos de Clientes) - BLOQUEADA:** categoria Marketing, repos futuros `baas-customer-balance-applications` + `mfe-customer-balance-applications`. NO existe la tabla de comprobantes de cliente donde persistir los DB/CR de Transferencias (confirmado por Clara: se hara a futuro con la facturacion de ventas). Sin esa tabla, el nucleo (C5-C11) no tiene datos. Se retoma espejando la de proveedores. Detalle en OUTPUT/DMSDELIVER-1807/MAPEO-BLOQUEO-1809.md. **CONFIRMADO 14/09 (re-mapeo de desbloqueo):** verificado contra el DER de la epica 1767 (`erd-documents/COMPRAS/TRANSFERENCIA-SALDOS/transferencia-saldos.sql`, tickets 1768/1769/1788/1790/1791/1802/1803/1805/1806): la 1767 solo crea `dms_balance_transfers` + tablas tecnicas y agrega `voucher_type_customer_account_nature_id` a `acm_awr_voucher_types` (config, 1790); NO crea tabla de comprobante de cliente. `dms_supplier_invoices` es exclusiva de proveedor; `dms_spare_part_sale_invoices` (1815) no tiene saldo/naturaleza/pagado/aplicado ni credit_line. 1809 SIGUE BLOQUEADA. Detalle y alcance esbozado en erd-documents/DMSDELIVER-1807/MAPEO-1809-DESBLOQUEO.md.

**Relaciones service-to-service (1807):** ver `mapa-servicios-relaciones.md`.

---

## BAAS y MFE - Boleto/Proforma (mapeados desde repos)

### BAAS principal

| BAAS | Tabla principal | Función | Dominios internos |
|------|----------------|---------|-------------------|
| `baas-units-proforma` | `dms_unit_proformas` | CRUD boletos + change-unit, change-state, change-product + sub-entidades (items, discounts, accessories, expenses) | Proforma, ProformaItem, ProformaDiscount, ProformaAccessory, ProformaExpense, StockUnit, Payment, BusinessChannel, CustomerProforma, ProductCatalog, Company, BaasUser, UnitDiscount, AccessoryItem, Expense, ProformaState |

### BAAS lookup (solo lectura)

| BAAS | Tabla principal | Función |
|------|----------------|---------|
| `baas-lookup-unit-proforma-statuses` | `acm_awr_unit_proforma_statuses` | Estados del boleto (draft, pending_approval, approved, cancelled, closed) |
| `baas-lookup-proforma-payments-method-types` | `acm_awr_unit_proforma_payments_method_types` | Tipos de forma de pago (efectivo, tarjeta, financiacion, comision, etc) |
| `baas-lookup-proforma-payments` | (tabla de pagos) | Pagos registrados |
| `baas-lookup-proforma-discounts` | (tabla de descuentos) | Descuentos de proforma |
| `baas-lookup-units-proforma-customers` | (tabla de clientes proforma) | Clientes asociados a proforma |

### MFE

| MFE | Categoría menú | Función | BAAS consumidos |
|-----|---------------|---------|-----------------|
| `mfe-units-proforma` | Ventas (modulo DMS) | Listado, Alta, Edicion y Contexto de Boletos | baas-units-proforma, baas-partners, baas-stock-units, baas-units-factory-vehicles, baas-commercial-catalog, baas-customers-to-invoice, baas-lookup-units-proforma-customers, baas-users, baas-lookup-stock-unit-business-channels, baas-lookup-stock-unit-statuses, baas-lookup-unit-proforma-statuses, baas-lookup-proforma-payments, baas-lookup-proforma-payments-method-types, baas-lookup-proforma-discounts, baas-lookup-accessory-items, baas-lookup-expenses, baas-lookup-expenses-types, baas-commercial-product-types |
| `mfe-admin-lookup-proforma-discounts` | Admin > Proformas | ABM Descuentos de proforma | baas-lookup-proforma-discounts |

### Endpoints de baas-units-proforma

| Grupo | Método | Ruta | Action |
|-------|--------|------|--------|
| Proforma | GET | `/{dsn}/proformas` | FindAction |
| Proforma | POST | `/{dsn}/proformas` | CreateAction |
| Proforma | GET | `/{dsn}/proformas/{id}` | ReadAction |
| Proforma | PUT | `/{dsn}/proformas/{id}` | UpdateAction |
| Proforma | DELETE | `/{dsn}/proformas/{id}` | DeleteAction |
| Proforma | PUT | `/{dsn}/proformas/{id}/change-product` | ChangeProductAction |
| Proforma | PUT | `/{dsn}/proformas/{id}/change-unit` | ChangeUnitAction |
| Proforma | PUT | `/{dsn}/proformas/{id}/change-state` | ChangeStateAction |
| Items | GET/POST | `/{dsn}/proforma-items[/{id}]` | CRUD |
| Discounts | GET/POST | `/{dsn}/proforma-discounts[/{id}]` | CRUD |
| Accessories | GET/POST | `/{dsn}/proforma-accessories[/{id}]` | CRUD |
| Expenses | GET/POST | `/{dsn}/proforma-expenses[/{id}]` | CRUD |

### Comandos/Permisos existentes (CommandConstant del BAAS)

| Constante | Valor | Descripción |
|-----------|-------|-------------|
| READ_COMMAND | `units_proforma.read` | Leer boleto |
| FIND_COMMAND | `units_proforma.find` | Listar boletos |
| CREATE_COMMAND | `units_proforma.create` | Crear boleto |
| UPDATE_COMMAND | `units_proforma.update` | Editar boleto |
| DELETE_COMMAND | `units_proforma.delete` | Eliminar boleto |
| UPDATE_STATE_COMMAND | `units_proforma.change_state` | Cambiar estado |
| UPDATE_PRODUCT_COMMAND | `units_proforma.change_product` | Cambiar producto |
| UPDATE_UNIT_COMMAND | `units_proforma.change_stock_unit` | Asignar/desasignar unidad |

### Comandos/Permisos adicionales en el MFE (no en BAAS)

| Constante | Valor | Descripción |
|-----------|-------|-------------|
| APPROVE_CLOSE_COMMAND | `units_proforma.can_approve_or_close_proforma` | Aprobar o cerrar |
| ASSING_UNIT_COMMAND | `units_proforma.can_assign_unit` | Habilitar boton asignar |
| APPEAR_LIKE_SELLER_COMMAND | `units_proforma.can_appear_like_seller` | Aparecer como vendedor |

### Views referenciadas en el ProformaModel

| View | Usada para | Impacto si se modifica dms_unit_proformas |
|------|-----------|------------------------------------------|
| `dms_stock_units_vw` | FK join para datos de unidad (chasis, patente, motor, precios) | Ninguno (la view es de otra tabla) |
| `dms_users_vw` | FK join para nombres de usuario (vendedor, auditoria) | Ninguno |
| `vw_dms_partners` | Usada por baas-partners para listar partners | Ninguno (no se modifica dms_partners) |

---

## BAAS y MFE - Partners (mapeados desde repos)

### BAAS principal

| BAAS | Tabla/Vista | Función |
|------|-------------|---------|
| `baas-partners` | `vw_dms_partners` (vista sobre `dms_partners`) | CRUD partners (clientes y proveedores) con filtros dinámicos |

### Endpoints de baas-partners

| Método | Ruta | Action | Descripción |
|--------|------|--------|-------------|
| GET | `/{dsn}/partners/list` | ListAction | Búsqueda paginada con filtros |
| GET | `/{dsn}/partners/export` | ExportAction | Exportación |
| GET | `/{dsn}/partners/all` | AllAction | Todos sin filtro |
| POST | `/{dsn}/partners` | CreateAction | Crear |
| PUT | `/{dsn}/partners/{id}` | UpdateOrFailAction | Actualizar |
| DELETE | `/{dsn}/partners/{id}` | SoftDeleteAction | Borrado lógico |
| GET | `/{dsn}/partners/{id}` | ReadAction | Leer por ID |

Idem para `/{dsn}/customers/*` (filtra is_customer_flag=1) y `/{dsn}/suppliers/*` (filtra is_supplier_flag=1).

### Cómo buscar partner por nombre (patrón de consumo):

```
GET /{dsn}/partners/list?filter[0][column]=name&filter[0][operator]=ILIKE&filter[0][value]=%texto%
```

### BAAS auxiliares de partners

| BAAS | Tabla | Función |
|------|-------|---------|
| `baas-partner-addresses` | `dms_partner_addresses` | CRUD direcciones |
| `baas-partner-contacts` | `dms_partner_contacts` | CRUD contactos |
| `baas-partner-emails` | `dms_partner_emails` | CRUD emails |
| `baas-partner-customer-credit-lines` | `dms_partner_customer_credit_lines` | CRUD líneas de crédito |
| `baas-lookup-partner-identity-document-types` | `acm_awr_partner_identity_document_types` | Tipos de documento |
| `baas-lookup-partner-address-types` | `acm_awr_partner_address_types` | Tipos de dirección |
| `baas-lookup-partner-supplier-categories` | `acm_awr_partner_supplier_categories` | Categorías proveedor |
| `baas-lookup-partner-customer-categories` | `acm_awr_partner_customer_categories` | Categorías cliente |
| `baas-lookup-partner-person-types` | `acm_awr_partner_person_types` | Tipos de persona |
| `baas-lookup-partner-phone-countries-code` | `acm_awr_partner_phone_countries_code` | Códigos de país teléfono |

### MFE de partners

| MFE | Función |
|-----|---------|
| `mfe-partners` | ABM principal de partners (clientes/proveedores) |
| `mfe-partners-customer-credit-lines` | Líneas de crédito de clientes |
| `mfe-admin-lookup-partner-address-types` | Admin tipos de dirección |
| `mfe-admin-lookup-partner-phone-types` | Admin tipos de teléfono |
| `mfe-admin-lookup-partner-zones` | Admin zonas |
| `mfe-admin-lookup-partner-identity-document-types` | Admin tipos de documento |

---

## BAAS y MFE - Contabilidad (mapeados desde repos)

### Plan de Cuentas

| BAAS | Tabla | Función | Tipo |
|------|-------|---------|------|
| `baas-chart-of-accounts` | `dms_chart_of_accounts` | CRUD plan de cuentas + import/export/tree/deactivate/reactivate/bulk/copy. **Campos (DEV-4481):** cost_center_id + cost_center_rule_type_id (ya impl), include_snapon_flag, inflation_adjustment_flag, adjustment_account_id (FK autorreferencial Cuenta de Ajuste) | CRUD completo |
| `baas-accounting-periods` | `dms_accounting_periods` | CRUD períodos contables (create + activate/close) | CRUD parcial |
| `baas-accounting-concepts` | `dms_accounting_concepts` | CRUD conceptos contables + import/copy/bulk/change-status/next-code | CRUD completo |
| `baas-cost-centers` | `dms_cost_centers` | CRUD centros de costos + tree/copy/activate/deactivate/close | CRUD completo |
| `baas-tax-accounting-postings` | `dms_tax_accounting_postings` (view: `dms_tax_accounting_postings_vw`) | CRUD asientos impositivos + copy | CRUD completo |
| `baas-coefficient-acc-periods` | `dms_coefficient_acc_periods` | CRUD coeficientes por período + export/auto-create | CRUD completo |
| `baas-associations-concepts` | `dms_associations_concepts` | CRUD asociaciones de conceptos (identifica por code) | CRUD completo |
| `baas-associations-cost-centers-accounting-concepts` | `dms_associations_cost_centers_accounting_concepts` | CRUD asociaciones CC-Conceptos + copy | CRUD completo |
| `baas-plans-incentive-concepts` | `dms_plans_incentive_concepts` | Conceptos de incentivo por plan (FK a saving_plans + incentive_concepts + calculations) | CRUD |
| `batch-chart-of-accounts-import` | (consume baas-chart-of-accounts) | Batch importación masiva plan de cuentas desde Excel/CSV | Batch |
| `batch-accounting-concepts-import` | (consume baas-accounting-concepts) | Batch importación masiva conceptos contables desde Excel/CSV | Batch |

### MFE de Contabilidad

| MFE | module_code | Función | BAAS consumidos |
|-----|-------------|---------|-----------------|
| `mfe-chart-of-accounts` | `mfe_chart_of_accounts` | ABM Plan de Cuentas | baas-chart-of-accounts, baas-accounting-periods, baas-lookup-account-natures, baas-lookup-account-types, baas-companies, baas-lookup-cost-centers-rule-types, baas-lookup-currencies |
| `mfe-accounting-periods` | `accounting_period` | ABM Períodos Contables | baas-accounting-periods, baas-lookup-financial-statements |
| `mfe-accounting-concepts` | `mfe_accounting_concepts` | ABM Conceptos Contables | baas-accounting-concepts, baas-accounting-periods, baas-associations-concepts, baas-associations-cost-centers-accounting-concepts, baas-lookup-business-units, baas-chart-of-accounts, baas-cost-centers, baas-overrides-sectors |
| `mfe-cost-centers` | `cost_centers` | ABM Centros de Costos | baas-cost-centers, baas-accounting-periods, baas-business-entities-audit-log |
| `mfe-tax-accounting-postings` | `mfe_tax_accounting_postings` | ABM Asientos Impositivos | baas-tax-accounting-postings, baas-accounting-concepts, baas-accounting-periods, baas-business-entities-audit-log, baas-chart-of-accounts, baas-lookup-level-jurisdictions, baas-lookup-municipalities, baas-lookup-operation-types, baas-lookup-provinces, baas-lookup-tax-codes |
| `mfe-accounting-postings` | `mfe-accounting-postings` | Landing page de módulos de asientos (redirige a submódulos) | Ninguno |
| `mfe-coefficient-acc-periods` | `mfe_coefficient_acc_periods` | ABM Coeficientes por Período | baas-coefficient-acc-periods, baas-accounting-periods, baas-export-requests, baas-lookup-financial-statements |
| `mfe-plans-incentive-concepts` | `mfe_plans_incentive_concepts` | ABM Conceptos Incentivo por Plan | baas-plans-incentive-concepts |

---

## BAAS y MFE - Contrapartidas (mapeados desde repos)

| BAAS | Tabla | Función | Tipo |
|------|-------|---------|------|
| `baas-offset-accounts` | `dms_offset_accounts` (view: `vw_dms_offset_accounts`) | CRUD contrapartidas contables + copy | CRUD completo |

### Endpoints de baas-offset-accounts

| Método | Ruta | Action |
|--------|------|--------|
| GET | `/{dsn}/offset-account` | FindAction |
| POST | `/{dsn}/offset-account` | CreateAction |
| POST | `/{dsn}/offset-account/copy` | CopyAction |
| GET | `/{dsn}/offset-account/{code}` | ReadAction |
| PUT | `/{dsn}/offset-account/{code}` | UpdateAction |
| DELETE | `/{dsn}/offset-account/{code}` | DeleteAction |

### MFE de Contrapartidas

| MFE | Función | BAAS consumidos |
|-----|---------|-----------------|
| `mfe-offset-accounts` | ABM Contrapartidas + Import/Export | baas-offset-accounts, baas-accounting-concepts, baas-accounting-periods, baas-chart-of-accounts, baas-lookup-operation-types, baas-partners, baas-lookup-so-payment-conditions, baas-lookup-user-sectors, baas-user-sectors |

### Permisos de mfe-offset-accounts

| Permiso | Descripción |
|---------|-------------|
| `offset_accounts.create` | Crear contrapartida |
| `offset_accounts.update` | Editar contrapartida |
| `offset_accounts.delete` | Eliminar contrapartida |
| `offset_accounts.disable` | Deshabilitar contrapartida |
| `offset_accounts.export` | Exportar contrapartidas |
| `offset_accounts.import` | Importar contrapartidas |

---

## BAAS Auxiliares - Impuestos y Configuración (mapeados desde repos)

| BAAS | Tabla | Función | Tipo |
|------|-------|---------|------|
| `baas-lookup-tax-codes` | `acm_awr_product_tax_codes` | Códigos de impuesto | CRUD |
| `baas-lookup-tax-types` | `acm_awr_tax_types` | Tipos de impuesto | CRUD |
| `baas-lookup-account-natures` | `acm_awr_account_natures` | Naturaleza de cuenta (Deudora/Acreedora) | Solo lectura |
| `baas-lookup-account-types` | `acm_awr_account_types` | Tipos de cuenta contable | Solo lectura |
| `baas-lookup-commercial-product-types` | `acm_awr_commercial_product_types` | Tipos de producto comercial | CRUD |
| `baas-product-types` | `acm_awr_product_types` | Tipos de producto (MVC legacy) | CRUD |
| `baas-lookup-incentive-concepts` | `acm_awr_incentive_concepts` | Conceptos de incentivo | CRUD |
| `baas-lookup-cost-centers-rule-types` | `acm_awr_cost_center_rules_types` | Tipos de regla de centros de costo | Solo lectura |
| `baas-lookup-business-units` | `acm_awr_business_units` + `rel_partner_in_business_units` | Unidades de negocio + relación con partners | CRUD + relación |
| `baas-lookup-currencies` | `acm_awr_currencies` | Monedas (find/all/active) | CRUD |
| `baas-lookup-currencies-exchange` | `dms_currencies_exchanges` | Tipos de cambio entre monedas | Lectura + Create |
| `baas-lookup-financial-statements` | `acm_awr_financial_statements` | Estados contables/financieros | Solo lectura |
| `baas-lookup-level-jurisdictions` | `acm_awr_level_jurisdictions` | Niveles de jurisdicción | Solo lectura |
| `baas-lookup-municipalities` | `acm_awr_municipalities` | Municipios | CRUD |
| `baas-lookup-operation-types` | `acm_awr_operation_types` | Tipos de operación | Solo lectura |
| `baas-lookup-provinces` | `acm_awr_provincia` | Provincias | CRUD |
| `baas-lookup-so-payment-conditions` | `acm_awr_so_payment_conditions` | Condiciones de pago | CRUD |
| `baas-lookup-user-sectors` | `acm_awr_user_sectors` | Sectores de usuario | CRUD |
| `baas-overrides-sectors` | `dms_overrides_sectors` | Override de sectores por concepto contable + copy | CRUD + copy |
| `baas-lookup-hierarchical-separators-types` | `acm_awr_hierarchical_separators_types` | Tipos de separador jerárquico (para plan de cuentas/CC) | Solo lectura |
| `baas-lookup-rule-configs` | `acm_awr_rule_configs` | Configuración de reglas (longitud, niveles, separadores) FK a hierarchical_separators_types | CRUD |
| `baas-price-lists` | `dms_price_lists` | Lista de Precios (PK price_list_id; FK a acm_awr_currencies, acm_awr_commercial_product_types). CRUD + fn_clone_price_list_items. VERIFICADO 07/09 | CRUD |
| `baas-lookup-companies` | `acm_awr_company` | Empresa/Instancia (PK acm_awr_company_id, prefijo acm_awr_company_; audit_dt/audit_usr). VERIFICADO 07/09 | Lectura + CRUD parcial |

## BAAS Auxiliares - Plan de Ahorro (mapeados desde repos)

| BAAS | Tabla | Función | Tipo |
|------|-------|---------|------|
| `baas-lookup-saving-plan-current-account-movement-types` | `acm_awr_saving_plan_current_account_movement_types` | Tipos de movimiento de CC plan de ahorro | CRUD |
| `baas-lookup-sps-api-current-account-operations` | `stg_sps_api_current_account_operations` | Operaciones de CC (staging SPS API) | Solo lectura |
| `baas-lookup-sps-api-account-statuses` | `stg_sps_api_account_statuses` | Estados de cuenta (staging SPS API) | Solo lectura |

## BAAS y MFE - Taller / Agenda de Turnos (mapeados desde repos)

> **Nota:** Dominio Post-Venta / Taller. Repos clonados el 27-08. Algunos aun en scaffolding (ver "Repos sin codigo").

### BAAS principales (con codigo)

| BAAS | Rama | Tabla principal | Funcion |
|------|------|----------------|---------|
| `baas-workshop-appointments` | stage | `dms_workshop_appointments` (+ dms_appointment_contacts, dms_appointment_comments, rel_appointment_contact_methods, rel_appointments_comments_works, dms_workshop_work_splits, dms_workshop_work_overrides, rel_spare_parts_workshop_repairs) | CRUD Turnos de Taller (agenda). Nucleo del dominio |
| `baas-workshop-vehicles` | develop | `dms_workshop_vehicles` | Vehiculos de taller (find/read/create/update, sin delete) |
| `baas-lookup-workshop-works` | develop | `acm_awr_workshop_works` | Maestro Trabajos de Taller (base de vehicle_repair_works) |
| `baas-lookup-workshop-works-types` | stage | `acm_awr_workshop_works_types` | Solo lectura - Tipos de trabajo (tasks/services/pre_deliveries/campaigns) |
| `baas-lookup-workshop-schedules` | stage | `dms_workshop_schedules` | Horarios/agenda del taller (CRUD + upsert) |
| `baas-lookup-available-dates-workshop-appointments` | stage | (fechas disponibles) | Solo lectura - Fechas disponibles para turnos |
| `baas-lookup-workshop-appointments-statuses` | stage | `acm_awr_workshop_appointments_statuses` | Solo lectura - Estados de turno |
| `batch-restore-workshop-works` | develop | (consume baas-lookup-workshop-works) | Batch restore de tablas maestras de trabajos (TEMPLATE_DEFAULT -> instancias) |

### MFE (con codigo)

| MFE | Rama | Funcion |
|-----|------|---------|
| `mfe-admin-lookup-workshop-works` | develop | ABM Trabajos de Taller (Admin) |
| `mfe-workshop-vehicles` | develop | ABM Vehiculos de Taller |
| `mfe-admin-lookup-workshop-appointments-statuses` | stage | Admin estados de turno |
| `mfe-admin-lookup-available-dates-workshop-appointments` | stage | Admin fechas disponibles |
| `mfe-admin-lookup-workshop-schedules` | stage | Admin horarios del taller |

### Endpoints principales

| BAAS | Metodo | Ruta | Action |
|------|--------|------|--------|
| baas-workshop-appointments | GET/POST | `/{dsn}/workshop-appointments` | Find / Create |
| baas-workshop-appointments | GET/PUT/DELETE | `/{dsn}/workshop-appointments/{id}` | Read / Update / Delete |
| baas-workshop-vehicles | GET/POST | `/{dsn}/workshop-vehicles` | Find / Create |
| baas-workshop-vehicles | GET/PUT | `/{dsn}/workshop-vehicles/{id}` | Read / Update (sin delete) |
| baas-lookup-workshop-schedules | GET/POST | `/{dsn}/workshop-schedules` | Find / Create |
| baas-lookup-workshop-schedules | POST | `/{dsn}/workshop-schedules/upsert` | Upsert |
| baas-lookup-workshop-schedules | GET/PUT/DELETE | `/{dsn}/workshop-schedules/{id}` | Read / Update / Delete |

**Nota:** baas-workshop-appointments usa CommandConstant simple (read/find/create/update/delete, sin prefijo de entidad).

---

## BAAS y MFE - Taller / Ordenes de Reparacion (Epica DMSDELIVER-1760 - TC DEV-4425)

> **Nota:** Repos aun NO creados (solicitados en DevOps DEV-4424). Mapeados por anticipado. Dominio Post-Venta / Taller. El Modulo DMS "Taller" agrupa submodulos (Todas las Ordenes, Ordenes sin Cerrar, Reapertura OR) y su menu lo arma `mfe-work-orders-menu-component` (patron menu-component / DEV-3728).

| BAAS | Tablas principales | Funcion |
|------|-------------------|---------|
| `baas-work-orders` | `dms_work_orders`, `dms_work_order_stops` | Ordenes de Reparacion (find/read + accion Unidad Parada + print). Se crea automaticamente al confirmar la recepcion (US-1778). Comandos: work_orders.find/read/stop/print. Datos de vehiculo/cliente/cono por JOIN (o view dms_work_orders_vw), NO se persisten |
| `baas-lookup-work-order-charges` | `acm_awr_work_order_charges` | Solo lectura - Cargos I/C/G (Interno/Cliente/Garantia). Tabla huerfana con precarga; FK de consumo (trabajos/repuestos -> cargo) pendiente del Pedido de Taller (US-1744/1859) |

| MFE | Categoria menu | Funcion |
|-----|---------------|---------|
| `mfe-work-orders` | Taller (submodulo Todas las Ordenes) | Listado + Detalle read-only (US-1819) + Unidad Parada + Imprimir |
| `mfe-work-orders-menu-component` | Taller (menu izquierdo) | Menu del Modulo Taller (patron menu-component). Submodulos con permisos por perfil |

**Cadena de JOINs para columnas derivadas de la OR (NO se persisten en dms_work_orders):**
`dms_work_orders.work_order_reception_id` -> `dms_workshop_receptions` (kms, cono) -> `workshop_reception_appointment_id` -> `dms_workshop_appointments` -> `workshop_appointment_vehicle_id` -> `dms_workshop_vehicles` (vin/chasis, patente, motor, color, anio, unit_catalog_id -> marca/modelo; partner_id -> `dms_partners` cliente). Fecha estimada entrega = ultima de `dms_workshop_reception_delivery_history`. Fecha unidad parada = ultima de `dms_work_order_stops`.

**Pendientes/inconclusos de la epica:** FK consumo Cargos (US-1744/1859), sync API AgendaFord booking/v1/repair-order (US-1849/1778 C4-C5, API no operativa), APIs VOR Unidad Parada (US-1823, para 2027), creacion automatica Pedido de Taller (US-1859), OR Expandida (US-1839), comandos close/reopen de "Reapertura OR" (US aun no refinada).

**FK diferida activada:** al crear `dms_work_orders` se habilita `fk_work_orders_TO_dms_appointment_comments` sobre `dms_appointment_comments.appointment_comment_work_order_id` (columna ya existente nullable).

---

## BAAS y MFE Nuevos (Epica DMSDELIVER-1755 - Pedidos del Taller - TC DEV-4635)

> **Nota:** Epica bajo DEV-1055. Repos en DevOps DEV-4633, scripts DEV-4634. Dominio Post-Venta/Taller, Modulo Repuestos (rol Repuestero). El Pedido de Taller nace 1:1 con la Orden de Reparacion (1760) al recepcionar. Es donde se gestionan TODOS los repuestos de la OR. La OR (dms_work_orders) NO tiene detalle de repuestos: el detalle vive en el pedido. **CIERRA el consumo de acm_awr_work_order_charges que quedo inconcluso en 1760** (via charge_id en el detalle).

| BAAS | Tablas principales | Funcion |
|------|-------------------|---------|
| `baas-workshop-orders` | `dms_workshop_orders` (cabecera), `dms_workshop_order_items` (detalle repuestos), `dms_workshop_order_observations` (1:N append-only por servicio) | Pedido de Taller: find (listado OR abiertas)/read (consulta pedido) + ABM repuestos + reservar/liberar/rechazar/pedir-al-proveedor + observaciones + print. Cabecera+detalle+observaciones en un solo BAAS. Creacion automatica 1:1 al crear la OR (disparada por el flujo de recepcion 1760). Reserva/liberacion/rechazo reutilizan SP de Orden de Venta. Pedir al proveedor reutiliza flujo OC de OV (1253). Comandos: workshop_orders.find/read/reserve/release/reject/print/request_supplier + workshop_order_items.create/update/delete + workshop_order_observations.find/create |

| MFE | Categoria menu | Funcion |
|-----|---------------|---------|
| `mfe-workshop-orders` | Modulo DMS propio "Pedidos del Taller" (cuelga de la raiz; el Modulo Repuestos contenedor aun NO existe) | Listado de OR Abiertas (diferencia color si hay repuestos pendientes de despacho) + Consulta de Pedido (grilla pedido/entregado/rechazado/pendiente/reservado/pedido-proveedor/devuelto) + ABM repuestos + reservar/liberar/rechazar + pedir al proveedor (modal Nueva Compra/Ver OC) + observaciones + imprimir PDF. Acciones Despachar/Devoluciones/Vale/Garantia = acceso a sus propias epicas |

**ALTER (sin repos ni DevOps de scripts):** `dms_purchase_order_items` + FK `purchase_order_item_workshop_order_id` -> dms_workshop_orders (US-1871; el front reutiliza la columna origen "Orden de Venta" del detalle de OC para mostrar el Pedido de Taller). El dev lo lleva.

**Fuera de alcance:** Pedir Garantia (US-1885, DESESTIMADA por el funcional en la meet); Despachar (1743)/Devoluciones (1884)/Imprimir Vale (1880) tienen sus propias epicas (el listado solo agrega el acceso).

**Relaciones service-to-service (1755):** ver `mapa-servicios-relaciones.md`.

---

## MFE Nuevo (Epica DMSDELIVER-1879 - Novedades de los Pedidos de Taller - TC DEV-4640)

> **Nota:** Epica bajo DEV-1055. Repos (solo MFE) en DevOps DEV-4639. 1 sola US (1872). REPORTE/CONSULTA sin tablas ni BAAS propio: patron espejo de `mfe-spare-parts-news` (Novedades OV, HU-1259). Blocked by TC 1755 (DEV-4635, consume baas-workshop-orders). Modulo DMS propio (el Modulo Repuestos contenedor NO existe).

| MFE | Categoria menu | Funcion |
|-----|---------------|---------|
| `mfe-workshop-orders-news` | Modulo DMS propio "Novedades de Pedidos de Taller" (cuelga de la raiz) | Listado de repuestos pendientes de entrega de los pedidos de taller, 2 solapas Para despachar (stock>0) / Esperando stock (stock=0). Solo consulta + reservar/liberar. Se arma EN PHP combinando baas-workshop-orders (items pendientes + reservar/liberar, 1755) + baas-dms-inventory (stock por producto/sucursal). Sin funcion SQL, sin tablas, sin DER. Comandos: workshop_orders_news.find/book/cancel_reservation/view_details/view_workshop_order |

**Sin DevOps de scripts** (reporte sin tablas). Solo repo MFE nuevo (DEV-4639). Prototipos guia de DMSDELIVER-1259 (solo referencia).

**Relaciones service-to-service (1879):** `mfe-workshop-orders-news` consume `baas-workshop-orders` (1755) + `baas-dms-inventory` (stock). Espejo de `mfe-spare-parts-news` que consume `baas-sale-orders` + `baas-dms-inventory`.

---

## BAAS y MFE - Catalogo Comercial de Productos/Repuestos (mapeados desde repos)

> **Nota:** Dominio Abastecimiento/Inventario. Repos clonados el 28-08 (rama stage). Servicio grande y central para productos, repuestos y unidades.

### BAAS principal

| BAAS | Rama | Tabla principal | Funcion |
|------|------|----------------|---------|
| `baas-commercial-catalog` | stage | `dms_products_catalog` | Ficha comercial de productos/repuestos/unidades: costos, precios, kits, descuentos por volumen, compatibilidad con vehiculos, import/export, stock lookup, sync de precios |

### Dominios internos de baas-commercial-catalog

CommercialCatalog, CommercialCatalogKit, VolumeDiscount, ProductCompatiblVehicle, ProductCatalogVehicle, ProductCatalogSubcategory, PriceList, Parts, UnitCatalog, UnitFactoryVehicle, UnitOfMeasure, Tax, SparePartBrand, SparePartFactoryGroup, CommercialProductTypes, Currency, Maker, ImportRequest, ExportRequest, BusinessEntity, MiddlewareFordIntegration

### Endpoints principales de baas-commercial-catalog

| Grupo | Metodo | Ruta | Accion |
|-------|--------|------|--------|
| Catalogo | GET/POST | `/{dsn}/commercial-catalogs` | Find / Create |
| Catalogo | GET/PUT/DELETE | `/{dsn}/commercial-catalogs/{id}` | Read / Update / Delete |
| Catalogo | POST | `/{dsn}/commercial-catalogs/create-many` / `update-many` | Bulk create/update |
| Catalogo | POST | `/{dsn}/commercial-catalogs/export-request` / `import-request` | Export / Import |
| Catalogo | GET | `/{dsn}/commercial-catalogs/{id}/hasMovements` | Consulta movimientos |
| Catalogo | PUT | `/{dsn}/commercial-catalogs/{id}/{active|inactive}` | Cambiar estado |
| Kits | GET/POST/PUT/DELETE | `/{dsn}/commercial-catalogs-kits[/{id}]` | CRUD kits |
| Desc. Volumen | GET/POST/PUT/DELETE | `/{dsn}/commercial-catalogs-volume-discounts[/{id}]` | CRUD descuentos por volumen |
| Compatibilidad | GET/POST/DELETE | `/{dsn}/product-compatible-vehicle/...` | Producto <-> Vehiculo compatible |
| Catalogo Vehiculo | GET | `/{dsn}/product-catalog-vehicle[/{id}]` | Find / Read |
| Unidades | GET/POST | `/{dsn}/units-catalog/{id}/prices` / `sync-prices` | Precios de unidad |
| Repuestos | POST | `/{dsn}/parts/stock/lookup` | Lookup de stock de repuestos |

**Nota:** el CommandConstant esta en CommandConstant.php + CommercialProductsNewUnitsCommandConstant.php.

### MFE de Catalogo Comercial

| MFE | Rama | Funcion | BAAS consumidos |
|-----|------|---------|-----------------|
| `mfe-commercial-products` | stage | ABM Productos Comerciales / Repuestos / Unidades Nuevas. Incluye kits, descuentos por volumen, compatibilidad de vehiculos, import/export, thumbnails, ficha de repuesto, cadena de reemplazos, shopping cart | baas-commercial-catalog, middleware-ford-integration |

**Endpoints MFE (paginas):** `/` (listado), `/{id}` (contexto), `/new-units`, `/form[/{id}]`, `/form/duplicate/{id}`, `/detail/volume|dimensions|batch-prices`. API bajo `/api/*` (list, find, create, update, enable/disable, import/export, compatible-vehicles-product, shopping-cart, etc.).

---

## Repos sin código (scaffolding puro)

| Repo | Estado | Nota |
|------|--------|------|
| `baas-supplier-accounts` | Sin código en master/stage/develop | Repo recién creado, solo pipeline |
| `mfe-supplier-accounts` | Sin código en master/stage/develop | Repo recién creado, solo pipeline |
| `baas-lookup-supplier-account-statuses` | Sin código en master/stage/develop | Repo recién creado, solo pipeline |
| `baas-lookup-codes-gudb` | Sin código en master/stage/develop | Repo reservado para Códigos GUDB |
| `baas-lookup-categories-gudb` | Sin código en master/stage/develop | Repo reservado para Categorías GUDB |
| `baas-lookup-apartments-gudb` | Sin código en master/stage/develop | Repo reservado para Departamentos GUDB |
| `baas-lookup-apartments-codes` | Sin código en master/stage/develop | Repo reservado para Códigos por Departamento |
| `mfe-selector-branches-component` | Sin código en master/stage/develop | MFE componente selector de sucursales |
| `mfe-workshop-appointments` | Sin código (scaffolding) | MFE agenda de turnos (pendiente de codigo) |
| `baas-workshop-receptions` | Sin código (scaffolding) | BAAS recepciones de taller |
| `mfe-workshop-receptions` | Sin código (scaffolding) | MFE recepciones de taller |
| `baas-workshop-preorders` | Sin código (scaffolding) | BAAS preordenes de taller |
| `mfe-workshop-preorders` | Sin código (scaffolding) | MFE preordenes de taller |
| `baas-lookup-workshop-cones` | Sin código (scaffolding) | BAAS conos/estaciones de taller |
| `mfe-admin-lookup-workshop-cones` | Sin código (scaffolding) | MFE admin conos/estaciones de taller |

---

## BAAS y MFE - Rotacion de Repuestos (Epica DMSDELIVER-1112, mapeados desde repos)

> **Nota:** Dominio Abastecimiento/Inventario. Categorizacion de repuestos segun rotacion de ventas. Repos clonados 29-08. El proceso mensual de categorizacion es un STORED PROCEDURE (no un batch/repo PHP).

| BAAS | Rama | Tabla principal | Funcion |
|------|------|----------------|---------|
| `baas-lookup-rotation-categories-configs` | (verificar) | `acm_awr_rotation_categories_configs` | Configuracion de categorias de rotacion: por categoria guarda month_from, month_to, min_sales, grace_period_months. FK a acm_awr_rotation_categories. Endpoints find/read/update (config global, 4 categorias fijas) |
| `baas-lookup-rotation-categories` | (verificar) | `acm_awr_rotation_categories` | Categorias fijas de rotacion: active, slow, inactive, obsolete. Solo lectura |
| `baas-part-rotation-statuses` | (verificar) | `dms_part_rotation_statuses` | Estado de rotacion por repuesto/sucursal/periodo (find + reactivate de obsoletos - US-1107). Escrito por el SP mensual |

| MFE | Categoria menu | Funcion |
|-----|---------------|---------|
| `mfe-admin-lookup-rotation-categories-configs` | Admin > Stock de Repuestos (Conf. Cat. de Rotacion) | ABM de la config de categorias de rotacion. La validacion de negocio vive en el BACKEND; el MFE mapea codigos de error a textos (resources/admin-crud-translations.json) |

**Proceso mensual (STORED PROCEDURE, no repo):** `sp_batch_categorization_spare_parts_according_turnover(p_period_year, p_period_month, p_user_id)`.
- Escribe `dms_part_rotation_statuses` (una fila por repuesto/sucursal/periodo con la categoria calculada).
- Lee ventas de `dms_sale_order_items` + `dms_sale_orders` (a futuro: remitos de egreso/devoluciones/vales, US-1039 C5).
- **Refactor US-1569 (TC DEV-4442):** debe leer los rangos y min_sales POR CATEGORIA de `acm_awr_rotation_categories_configs` (hoy estaban hardcodeados), aplicar periodo de gracia y preservar OBSOLETOS.

**Validaciones de la config (baas-lookup-rotation-categories-configs / UpdateService.php):** tras US-1569 quedan solo: estructura de campos + no-superposicion de rangos de meses entre las 4 categorias. Se eliminaron: igualdad ACTIVO=LENTO / INACTIVO=OBSOLETO y no-superposicion de cantidad de ventas.

---

## Relaciones entre servicios (service-to-service)

> **Movido a REFERENCIA (carga bajo demanda):** el detalle completo de qué servicio consume a cuál
> y para qué vive en `mapa-servicios-relaciones.md`. Consultarlo SOLO cuando se necesite el detalle
> de integracion de un servicio; NO se necesita en cada analisis. Al crear/analizar una epica que
> agregue relaciones service-to-service, registrarlas en ESE archivo (no aca).

---

## BAAS - Impresion / Documentos y otros (mapeados desde repos, clonados 31-08)

> **Nota:** Servicios transversales de impresion/documentos. `baas-document-templates` + `baas-templates-merge` son los que se usan para generar PDF de reportes (ej. Mayores US-1677 C6). Los demas se mapean por anticipado.

| BAAS | Rutas / Comandos | Función |
|------|------------------|---------|
| `baas-document-templates` | CRUD `/{dsn}/document-templates` (Find/Read/Create/Update/SoftDelete) + `/entitie/{entityCode}[/{id}]` (plantillas por entidad) + cache delete. Comandos: document_template.read/find/create/update/delete | Gestiona plantillas de documentos por entidad (para impresion). Un reporte que necesita PDF obtiene su plantilla de aca (por entity_code) |
| `baas-templates-merge` | `POST /{dsn}/merge` (MergeTemplateAction). Params: entity_code, entity_id, user_id, profile_code + key/values | Fusiona (merge Twig) la plantilla con los datos de la entidad y devuelve el documento con los valores resueltos. Motor de render de la impresion (PDF) |
| `baas-lookup-document-sequences` | (lookup) | Secuencias de numeracion de documentos |
| `baas-lookup-inventory-documents` | (lookup) | Documentos de inventario (solo lectura) |
| `baas-webhook-queue` | (cola) | Cola de webhooks |

**Patron de impresion PDF (US-1677 C6):** el servicio del reporte arma los datos -> obtiene la plantilla via baas-document-templates (por entity_code) -> invoca baas-templates-merge (POST /merge) para fusionar plantilla + datos -> genera el PDF. El CSV se genera directo (sin templates-merge). NO se usa Superset para esto (definido en refinamiento; Superset es solo dashboards/analitica).

---

## Tablas de referencia frecuentes

| Tabla | PK | Descripción |
|-------|-----|-------------|
| `users` | `user_id` | Usuarios del sistema (FK de auditoría) |
| `dms_partners` | `partner_id` | Proveedores/Clientes |
| `acm_awr_branches` | `acm_awr_branches_id` | Sucursales |
| `acm_awr_user_sectors` | `user_sector_id` | Sectores |
| `acm_awr_currencies` | `acm_awr_currency_id` | Monedas |
| `acm_awr_product_tax_codes` | `product_tax_code_id` | Códigos de impuesto |
| `acm_awr_account_natures` | `account_nature_id` | Naturaleza de cuenta (debit/credit) |
| `acm_awr_so_payment_conditions` | `payment_condition_id` | Condiciones de pago |
| `acm_awr_voucher_types` | `voucher_type_id` | Tipos de comprobante |
| `acm_awr_voucher_type_forms` | `voucher_type_form_id` | Formularios de comprobante (emit/receive) |
| `acm_awr_company` | `acm_awr_company_id` | Empresa/Instancia (PK con prefijo acm_awr_company_; baas-lookup-companies). VERIFICADO 07/09 |
| `dms_price_lists` | `price_list_id` | Lista de precios (baas-price-lists). VERIFICADO 07/09 |
| `dms_supplier_accounts` | `supplier_account_id` | Cuentas corrientes de proveedores |
| `dms_albaran` | `albaran_id` | Remitos (cabecera) |
| `dms_albaran_lines` | `albaran_line_id` | Líneas de remito |
| `dms_products_catalog` | `product_catalog_id` | Catálogo de productos/repuestos (ficha) |
| `dms_inventory_kardex` | `inventory_kardex_id` | Kardex de inventario |
| `dms_accounting_concepts` | `accounting_concept_id` | Conceptos contables |
| `dms_cost_centers` | `cost_center_id` | Centros de costos |
| `dms_partner_customer_credit_lines` | `partner_customer_credit_line_id` | Líneas de crédito de clientes |
| `acm_awr_balance_transfer_parties` | `balance_transfer_party_id` | Tipos de parte en transferencia (supplier/customer/none) |
| `acm_awr_print_forms` | `print_form_id` | Formas de impresión |
| `acm_awr_voucher_booklets` | `voucher_booklet_id` | Talonarios |
| `acm_awr_sale_points` | `sale_point_id` | Puntos de venta |
| `acm_awr_print_forms` | `print_form_id` | Formas de impresión (no_print/preprinted/with_header) |
| `dms_balance_transfers` | `balance_transfer_id` | Transferencias de saldos |
| `rel_sale_point_vouchers` | `rel_sale_point_voucher_id` | Comprobantes asociados a un punto de venta |


## BAAS y MFE Nuevos (Épica DMSDELIVER-1815 - Repuestos: Emisión de Facturas - TC CREADA)

> **Nota:** TC creada DEV-4597 (bajo Epic DEV-4587 "FACTURA COMPRA", confirmada por el TL). Subtareas: L1a=DEV-4598 (tablas tecnicas lectura+precarga), L1b=DEV-4599 (ABM collection_conditions), L1c=DEV-4600 (nucleo comprobante venta cabecera+detalle+percepciones+cuotas+rel, con logica automatica), L1d=DEV-4601 (ALTER partners/company/branches/albaran, sin DevOps), L2=DEV-4602 (modulo DMS Comprobantes + comandos + admin condiciones), L4=DEV-4603 (MFEs). DevOps: DEV-4595 (repos: baas/mfe-spare-part-sale-invoices + baas-lookup-collection-conditions + mfe-admin-lookup-collection-conditions + 4 baas-lookup tecnicas), DEV-4596 (scripts: CREATE TABLE nuevas, con DDP+2 SQL). Primera funcionalidad de FACTURACION (venta); se reutilizara en unidades/servicios. Solo comprobante FACTURA en cuenta corriente (NC/ND y Contado/desde OV fuera de alcance). US 1817/1873 To Be Approved -> fuera. OUTPUT en erd-documents/DMSDELIVER-1815/.

| BAAS | Tablas principales | Función |
|------|-------------------|---------|
| `baas-spare-part-sale-invoices` | `dms_spare_part_sale_invoices` (cabecera), `dms_spare_part_sale_invoice_items` (detalle), `dms_spare_part_sale_invoice_perceptions`, `dms_spare_part_sale_invoice_installments` (cuotas) | Emision de Facturas de VENTA de repuestos (cabecera-detalle-percepciones-cuotas en un solo BAAS). Logica automatica al confirmar: calculo percepciones IVA/IIBB (con padron), punto de venta+numeracion, generacion cuotas por condicion de cobro, generacion remito de egreso, impacto linea de credito/kardex. **OJO: distinta de `dms_spare_part_invoices` (COMPRA/ingreso, epica 1770).** |
| `baas-lookup-collection-conditions` | `acm_awr_collection_conditions`, `acm_awr_collection_condition_due_types` | ABM Condiciones de Cobro en Cuenta Corriente (admin > Comprobantes). code UQ. Cuotas/anticipo/vencimiento. |
| (tecnicas de apoyo) | `acm_awr_spare_part_sale_invoice_entry_types` (forma de ingreso Repuestos/Descriptiva), `acm_awr_iibb_alicuota_types` (Fija/Padron), `acm_awr_billing_statuses` (estado facturacion del remito) | Solo lectura, precarga. |

| MFE | Categoría menú | Función |
|-----|---------------|---------|
| `mfe-spare-part-sale-invoices` | Inventarios y Suministros (modulo DMS "Comprobantes") | Emision de Facturas de venta de repuestos (de alta, sin listado). Selectores sucursal/sector/comprobante/condicion de pago; cabecera+detalle+totales; impresion PDF (document-templates+templates-merge, 3 plantillas) |
| `mfe-admin-lookup-collection-conditions` | Admin > Comprobantes | ABM Condiciones de Cobro en Cuenta Corriente |

**ALTER a tablas existentes (1815, sin repos nuevos):** `dms_partners` (+ `dms_partner_iibb_perceptions` nueva: percepcion IVA flag + listado IIBB del cliente), `acm_awr_company` (PK `acm_awr_company_id`; columnas nuevas con prefijo `acm_awr_company_`: iibb, activity_start_date, iva_perception_agent_flag, iibb_perception_agent_flag; + `acm_awr_company_iva_perceptions` + `acm_awr_company_iibb_jurisdictions` nuevas: datos fiscales empresa), `acm_awr_branches` (localidad/provincia/CP/email), `dms_albaran` (billing_status_id + proforma_id nullable sin FK). + `rel_albaran_spare_part_sale_invoices` (N:M remito-factura). La cabecera `dms_spare_part_sale_invoices` tiene FK a `dms_price_lists` (Lista de Precios, baas-price-lists) y a `acm_awr_voucher_type_forms` (Formularios, tabla nueva de 1716).

**Relaciones service-to-service (1815):** ver `mapa-servicios-relaciones.md`.

## BAAS y MFE Nuevos (Epica DMSDELIVER-1794 - Adecuaciones Unidades Usadas I-II - BAJADA A JIRA 18/09)

> **Nota:** Epica bajo DEV-49 (segmento Usados). Analisis 14/09 + reviews 16-17-18/09. **BAJADA A JIRA en 4 TC (opcion B, todo separado):**
> - **TC-Movimientos DEV-4742** (implements 1814/1921): L1 DEV-4743 (ventas) + L1 DEV-4744 (compras). Sin DevOps.
> - **TC-Comprobantes BU DEV-4745** (implements 1709/1623/1742/1712/1751/1710): L1 DEV-4746 / L2 DEV-4747 / L4 DEV-4748. DevOps repos DEV-4739 + scripts DEV-4740. blocked by TC-Movimientos (DEV-4742).
> - **TC-Mandato DEV-4749** (implements 1624/1837/1838/1752): L1 DEV-4750 / L2 DEV-4751 / L4 DEV-4752. DevOps repos DEV-4738 + scripts DEV-4741.
> - **TC-Adecuaciones DEV-4753** (implements 1771/1637/1764): L1 DEV-4754 / L2 DEV-4755 / L4 DEV-4756. Sin DevOps.
>
> **MODELO CERRADO (Clara/TL 18/09):**
> - **Movimiento VENTAS (US-1814)** -> ALTER sobre `dms_spare_part_sale_invoices` (facturacion, 1815). `movimientos-comerciales-alter.sql`.
> - **Movimiento COMPRAS (US-1921)** -> ALTER sobre `dms_supplier_invoices` (comprobantes proveedores, DEV-1055/1711). `movimientos-compras-alter.sql`.
> - **Comprobante de Toma BU (BU/FCBU/NCBU) NO tiene tabla propia:** ES una fila de `dms_supplier_invoices` (= el Movimiento Comercial COMPRAS). Se descarto `dms_used_vehicle_vouchers`. Se comparte SOLO la tabla; el modulo BU tiene BAAS/MFE propios que operan sobre ella. Verificado contra US-1623 (columnas MCV/MCC) + prototipo: los datos de la unidad (patente/chasis/marca/etc, grisados) NO se persisten -> JOIN a dms_stock_units; CUIT/Condicion IVA del cliente SI se persisten (historico congelado, trazabilidad 1814; la Cond IVA puede mutar en la ficha).
> Simetria: comprobante de venta = movimiento de ventas; comprobante de proveedor = movimiento de compras + comprobante de toma BU.
> Se DESCARTARON las tablas propias `dms_commercial_sale_movements`/`dms_commercial_purchase_movements` (diseño 17/09 superado) y `dms_used_vehicle_vouchers` (superado 18/09).
> **Regla nullabilidad (TL 18/09):** respetar NOT NULL existentes; campos nuevos por ALTER = NULL.
> **NC = contrasiento** (US-1712): fila nueva TipoComprobante=NC, importes negativos, FK autorref origin_movement_id.
> **ModuloOrigen:** codigo VARCHAR(50) por modulo generador (constante), sin tabla tecnica ni FK. **TipoIva (compras):** FK a `acm_awr_vat_types` (existente).
> Detalle en erd-documents/DMSDELIVER-1794/ (comprobantes-toma-bu.sql/.erd.json, comprobantes-mandato.sql/.erd.json, movimientos-*-alter.sql, CONSULTAS-FUNCIONALES, ESTADO-18-09.md).

| BAAS | Tablas principales | Función |
|------|-------------------|---------|
| (Movimiento VENTAS, US-1814) | `dms_spare_part_sale_invoices` (ALTER, tabla de 1815) | Movimiento comercial por venta = la tabla de comprobante de venta de 1815. ALTER agrega campos de movimiento (ModuloOrigen codigo, IdOperacionOrigen, origin_movement_id autorref contrasiento, Sector, Talonario, Vencimiento, SaldoPendiente, datos historicos cliente CUIT/provincia/cond IVA, desglose importes, Moneda/Cotizacion, Vendedor, IdAsientoContable, movement_state, anulacion), todos NULL. Sin BAAS nuevo (escritura por logica de los modulos generadores). Sin DevOps |
| (Movimiento COMPRAS, US-1921) | `dms_supplier_invoices` (ALTER, tabla de 1055/1711) | Movimiento comercial por compra = la tabla de comprobante de proveedor. ALTER agrega origin_module, origin_operation_id, origin_movement_id (autorref contrasiento NC), vat_type_id (FK acm_awr_vat_types), period, iva_alicuota/computable, movement_balance_amt, apply_tax_flag, movement_state, todos NULL. Sin BAAS nuevo. Sin DevOps |
| `baas-used-vehicle-vouchers` | `dms_supplier_invoices` (ALTER, compartida - NO tabla propia) + `acm_awr_used_vehicle_voucher_types` (tecnica NUEVA: take/invoice/credit_note) | Comprobantes de Toma del Bien Usado: Toma BU + Factura FCBU (factura de 3ro) + NC NCBU. El comprobante ES una fila de dms_supplier_invoices (= Movimiento Compras). ALTER agrega 9 campos propios de toma (used_voucher_type_id FK tecnica, stock_unit_id, customer_id, sale_movement_id link al MCV, credit_sales_flag, composition_percentage, used_concept_code, client_cuit + client_iva_condition historicos). Datos de unidad por JOIN a dms_stock_units. Logica: Credito Ventas -> genera MCV en dms_spare_part_sale_invoices; Debito Proveedores -> no. NCBU contrasiento. Anulacion (1751) recalcula composicion. Comandos: used_vehicle_vouchers.find/read/create/create_invoice/create_credit_note/void/print. DevOps repos DEV-4739 + scripts DEV-4740 (tecnica) |
| `baas-mandate-vouchers` | `dms_mandate_vouchers` (tabla NUEVA) | Comprobantes de Mandato (US-1624/1837/1838/1752). Vehiculo de 3ro en consignacion; unidad tipo toma=Consignacion, ingresa Por Venir. NO genera movimiento comercial. Numeracion MA- (document_sequences). CHECK precio pactado > 0. find/read/create/void/print. Anular valida unidad Por Venir. DevOps repos DEV-4738 + scripts DEV-4741 |

| MFE | Categoría menú | Función |
|-----|---------------|---------|
| `mfe-used-vehicle-vouchers` | Usados (modulo DMS) | Modulo Comprobantes de Toma del Bien Usado. Pestañas 0km/Usados. Listado + Nueva Toma / Nueva Factura + acciones Visualizar/Descargar CSV/Anular/Registrar NC. Consulta read-only (1710) |
| `mfe-mandate-vouchers` | Usados (modulo DMS) | Modulo Comprobantes de Mandato. Listado + Nuevo Mandato + Visualizar/Descargar/Anular |

**Adecuaciones sobre EXISTENTES (1794 TC-3, sin repos nuevos):** `baas-stock-units`/`mfe-stock-units` (rama stage; dms_stock_units): reorg campos datos unidad + patente uppercase (1771, sin ALTER, columna existe), ocultar boton "Alta Usado" por comando nuevo stock_units.manual_used_create (1637), autocargar tipo de toma (consignment_type_id existente Propio/Consignacion) / canal (business_channel_id existente) / estado Por Venir / condicion Usado, grisar deposito, precio de toma sin impuesto + impuesto separado (1764, ALTER stock_unit_used_purchase_tax_amt). `baas-units-proforma`/`mfe-units-proforma`: integracion desde boleto (dispara toma / factura BU). Campos ya existentes en dms_stock_units verificados: consignment_type_id, business_channel_id, product_tax_code_id, status_id, license_plate, used_std_sale_price_amt, used_std_purchase_price_amt.

**US DMSDELIVER-1921 (Movimientos Comerciales COMPRAS):** paso a Ready To Develop (17/09) y ENTRO en alcance -> bajada en TC-Movimientos (DEV-4742) junto con 1814. ALTER sobre dms_supplier_invoices.

**Relaciones service-to-service (1794):** ver `mapa-servicios-relaciones.md`.
