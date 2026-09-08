-- ================================================================
-- DMSDELIVER-1815 - Repuestos: Emision de Facturas
-- DDL maestro (tablas nuevas). Refleja los DER:
--   nucleo-comprobante-venta.erd.json + ampliaciones-config.erd.json
-- US en alcance (Ready To Develop): 1833, 1840, 1851, 1852, 1861,
--   1816, 1841, 1842, 1843, 1845, 1846, 1848, 1818, 1853
-- OJO: dms_spare_part_invoices (compra/ingreso, DMSDELIVER-1770) es OTRA tabla.
--      La de VENTA de esta epica es dms_spare_part_sale_invoices.
-- Los ALTER de tablas existentes (partners/company/branches/albaran)
--   van en un archivo aparte (el dev los lleva; sin DevOps de scripts).
-- ================================================================

-- ----------------------------------------------------------------
-- 1) TABLAS TECNICAS (acm_awr_) - solo lectura / precarga
-- ----------------------------------------------------------------

-- Forma de ingreso del detalle (Repuestos / Descriptiva) - US-1842
DO $$
BEGIN
  IF EXISTS (SELECT 1 FROM information_schema.tables WHERE table_schema='public' AND table_name='acm_awr_spare_part_sale_invoice_entry_types') THEN
    EXECUTE 'DROP TABLE public.acm_awr_spare_part_sale_invoice_entry_types CASCADE';
  END IF;
END $$;

CREATE TABLE acm_awr_spare_part_sale_invoice_entry_types
(
    entry_type_id              INTEGER GENERATED ALWAYS AS IDENTITY NOT NULL,
    entry_type_code            VARCHAR(50)  NOT NULL,
    entry_type_name            VARCHAR(100) NOT NULL,
    entry_type_description     VARCHAR(200),
    entry_type_visible         NUMERIC(1)   NOT NULL DEFAULT 1,
    entry_type_visible_order   INTEGER      NOT NULL DEFAULT 99999,
    entry_type_deleted         NUMERIC(1)   NOT NULL DEFAULT 0,
    entry_type_created_dt      TIMESTAMP    NOT NULL DEFAULT CURRENT_TIMESTAMP,
    entry_type_created_user_id INTEGER      NOT NULL,
    entry_type_updated_dt      TIMESTAMP,
    entry_type_updated_user_id INTEGER,
    entry_type_deleted_dt      TIMESTAMP,
    entry_type_deleted_user_id INTEGER
);
ALTER TABLE acm_awr_spare_part_sale_invoice_entry_types ADD PRIMARY KEY (entry_type_id);
ALTER TABLE acm_awr_spare_part_sale_invoice_entry_types ADD CONSTRAINT fk_users_TO_acm_awr_spart_sale_inv_entry_types_created_user FOREIGN KEY (entry_type_created_user_id) REFERENCES users(user_id);
ALTER TABLE acm_awr_spare_part_sale_invoice_entry_types ADD CONSTRAINT fk_users_TO_acm_awr_spart_sale_inv_entry_types_updated_user FOREIGN KEY (entry_type_updated_user_id) REFERENCES users(user_id);
ALTER TABLE acm_awr_spare_part_sale_invoice_entry_types ADD CONSTRAINT fk_users_TO_acm_awr_spart_sale_inv_entry_types_deleted_user FOREIGN KEY (entry_type_deleted_user_id) REFERENCES users(user_id);
CREATE UNIQUE INDEX UX_acm_awr_spare_part_sale_invoice_entry_types_code ON acm_awr_spare_part_sale_invoice_entry_types(entry_type_code) WHERE (entry_type_deleted = 0);


-- Tipo de vencimiento de la condicion de cobro (Fecha Factura / Quincena) - US-1833
DO $$
BEGIN
  IF EXISTS (SELECT 1 FROM information_schema.tables WHERE table_schema='public' AND table_name='acm_awr_collection_condition_due_types') THEN
    EXECUTE 'DROP TABLE public.acm_awr_collection_condition_due_types CASCADE';
  END IF;
END $$;

CREATE TABLE acm_awr_collection_condition_due_types
(
    collection_condition_due_type_id              INTEGER GENERATED ALWAYS AS IDENTITY NOT NULL,
    collection_condition_due_type_code            VARCHAR(50)  NOT NULL,
    collection_condition_due_type_name            VARCHAR(100) NOT NULL,
    collection_condition_due_type_description     VARCHAR(200),
    collection_condition_due_type_visible         NUMERIC(1)   NOT NULL DEFAULT 1,
    collection_condition_due_type_visible_order   INTEGER      NOT NULL DEFAULT 99999,
    collection_condition_due_type_deleted         NUMERIC(1)   NOT NULL DEFAULT 0,
    collection_condition_due_type_created_dt      TIMESTAMP    NOT NULL DEFAULT CURRENT_TIMESTAMP,
    collection_condition_due_type_created_user_id INTEGER      NOT NULL,
    collection_condition_due_type_updated_dt      TIMESTAMP,
    collection_condition_due_type_updated_user_id INTEGER,
    collection_condition_due_type_deleted_dt      TIMESTAMP,
    collection_condition_due_type_deleted_user_id INTEGER
);
ALTER TABLE acm_awr_collection_condition_due_types ADD PRIMARY KEY (collection_condition_due_type_id);
ALTER TABLE acm_awr_collection_condition_due_types ADD CONSTRAINT fk_users_TO_acm_awr_coll_cond_due_types_created_user FOREIGN KEY (collection_condition_due_type_created_user_id) REFERENCES users(user_id);
ALTER TABLE acm_awr_collection_condition_due_types ADD CONSTRAINT fk_users_TO_acm_awr_coll_cond_due_types_updated_user FOREIGN KEY (collection_condition_due_type_updated_user_id) REFERENCES users(user_id);
ALTER TABLE acm_awr_collection_condition_due_types ADD CONSTRAINT fk_users_TO_acm_awr_coll_cond_due_types_deleted_user FOREIGN KEY (collection_condition_due_type_deleted_user_id) REFERENCES users(user_id);
CREATE UNIQUE INDEX UX_acm_awr_collection_condition_due_types_code ON acm_awr_collection_condition_due_types(collection_condition_due_type_code) WHERE (collection_condition_due_type_deleted = 0);


-- Tipo de alicuota IIBB (Fija / Padron) - US-1851
DO $$
BEGIN
  IF EXISTS (SELECT 1 FROM information_schema.tables WHERE table_schema='public' AND table_name='acm_awr_iibb_alicuota_types') THEN
    EXECUTE 'DROP TABLE public.acm_awr_iibb_alicuota_types CASCADE';
  END IF;
END $$;

CREATE TABLE acm_awr_iibb_alicuota_types
(
    iibb_alicuota_type_id              INTEGER GENERATED ALWAYS AS IDENTITY NOT NULL,
    iibb_alicuota_type_code            VARCHAR(50)  NOT NULL,
    iibb_alicuota_type_name            VARCHAR(100) NOT NULL,
    iibb_alicuota_type_description     VARCHAR(200),
    iibb_alicuota_type_visible         NUMERIC(1)   NOT NULL DEFAULT 1,
    iibb_alicuota_type_visible_order   INTEGER      NOT NULL DEFAULT 99999,
    iibb_alicuota_type_deleted         NUMERIC(1)   NOT NULL DEFAULT 0,
    iibb_alicuota_type_created_dt      TIMESTAMP    NOT NULL DEFAULT CURRENT_TIMESTAMP,
    iibb_alicuota_type_created_user_id INTEGER      NOT NULL,
    iibb_alicuota_type_updated_dt      TIMESTAMP,
    iibb_alicuota_type_updated_user_id INTEGER,
    iibb_alicuota_type_deleted_dt      TIMESTAMP,
    iibb_alicuota_type_deleted_user_id INTEGER
);
ALTER TABLE acm_awr_iibb_alicuota_types ADD PRIMARY KEY (iibb_alicuota_type_id);
ALTER TABLE acm_awr_iibb_alicuota_types ADD CONSTRAINT fk_users_TO_acm_awr_iibb_alicuota_types_created_user FOREIGN KEY (iibb_alicuota_type_created_user_id) REFERENCES users(user_id);
ALTER TABLE acm_awr_iibb_alicuota_types ADD CONSTRAINT fk_users_TO_acm_awr_iibb_alicuota_types_updated_user FOREIGN KEY (iibb_alicuota_type_updated_user_id) REFERENCES users(user_id);
ALTER TABLE acm_awr_iibb_alicuota_types ADD CONSTRAINT fk_users_TO_acm_awr_iibb_alicuota_types_deleted_user FOREIGN KEY (iibb_alicuota_type_deleted_user_id) REFERENCES users(user_id);
CREATE UNIQUE INDEX UX_acm_awr_iibb_alicuota_types_code ON acm_awr_iibb_alicuota_types(iibb_alicuota_type_code) WHERE (iibb_alicuota_type_deleted = 0);


-- Estado de facturacion del remito (No facturado / Parcial / Facturado) - US-1861
DO $$
BEGIN
  IF EXISTS (SELECT 1 FROM information_schema.tables WHERE table_schema='public' AND table_name='acm_awr_billing_statuses') THEN
    EXECUTE 'DROP TABLE public.acm_awr_billing_statuses CASCADE';
  END IF;
END $$;

CREATE TABLE acm_awr_billing_statuses
(
    billing_status_id              INTEGER GENERATED ALWAYS AS IDENTITY NOT NULL,
    billing_status_code            VARCHAR(50)  NOT NULL,
    billing_status_name            VARCHAR(100) NOT NULL,
    billing_status_description     VARCHAR(200),
    billing_status_visible         NUMERIC(1)   NOT NULL DEFAULT 1,
    billing_status_visible_order   INTEGER      NOT NULL DEFAULT 99999,
    billing_status_deleted         NUMERIC(1)   NOT NULL DEFAULT 0,
    billing_status_created_dt      TIMESTAMP    NOT NULL DEFAULT CURRENT_TIMESTAMP,
    billing_status_created_user_id INTEGER      NOT NULL,
    billing_status_updated_dt      TIMESTAMP,
    billing_status_updated_user_id INTEGER,
    billing_status_deleted_dt      TIMESTAMP,
    billing_status_deleted_user_id INTEGER
);
ALTER TABLE acm_awr_billing_statuses ADD PRIMARY KEY (billing_status_id);
ALTER TABLE acm_awr_billing_statuses ADD CONSTRAINT fk_users_TO_acm_awr_billing_statuses_created_user FOREIGN KEY (billing_status_created_user_id) REFERENCES users(user_id);
ALTER TABLE acm_awr_billing_statuses ADD CONSTRAINT fk_users_TO_acm_awr_billing_statuses_updated_user FOREIGN KEY (billing_status_updated_user_id) REFERENCES users(user_id);
ALTER TABLE acm_awr_billing_statuses ADD CONSTRAINT fk_users_TO_acm_awr_billing_statuses_deleted_user FOREIGN KEY (billing_status_deleted_user_id) REFERENCES users(user_id);
CREATE UNIQUE INDEX UX_acm_awr_billing_statuses_code ON acm_awr_billing_statuses(billing_status_code) WHERE (billing_status_deleted = 0);


-- ----------------------------------------------------------------
-- 2) CONDICIONES DE COBRO EN CUENTA CORRIENTE (acm_awr_) - US-1833
--    ABM (Admin > Comprobantes). FK a due_types (si no cuotas).
-- ----------------------------------------------------------------
DO $$
BEGIN
  IF EXISTS (SELECT 1 FROM information_schema.tables WHERE table_schema='public' AND table_name='acm_awr_collection_conditions') THEN
    EXECUTE 'DROP TABLE public.acm_awr_collection_conditions CASCADE';
  END IF;
END $$;

CREATE TABLE acm_awr_collection_conditions
(
    collection_condition_id                  INTEGER GENERATED ALWAYS AS IDENTITY NOT NULL,
    collection_condition_due_type_id         INTEGER,
    collection_condition_code                VARCHAR(50)   NOT NULL,
    collection_condition_name                VARCHAR(100)  NOT NULL,
    collection_condition_installments_flag   NUMERIC(1)    NOT NULL,
    collection_condition_advance_percentage  NUMERIC(18,2),
    collection_condition_installments_qty    INTEGER,
    collection_condition_due_every           INTEGER,
    collection_condition_days_qty            INTEGER,
    collection_condition_active_flag         NUMERIC(1)    NOT NULL DEFAULT 1,
    collection_condition_deleted             NUMERIC(1)    NOT NULL DEFAULT 0,
    collection_condition_created_dt          TIMESTAMP     NOT NULL DEFAULT CURRENT_TIMESTAMP,
    collection_condition_created_user_id     INTEGER       NOT NULL,
    collection_condition_updated_dt          TIMESTAMP,
    collection_condition_updated_user_id     INTEGER,
    collection_condition_deleted_dt          TIMESTAMP,
    collection_condition_deleted_user_id     INTEGER
);
ALTER TABLE acm_awr_collection_conditions ADD PRIMARY KEY (collection_condition_id);
ALTER TABLE acm_awr_collection_conditions ADD CONSTRAINT fk_coll_cond_due_types_TO_acm_awr_collection_conditions FOREIGN KEY (collection_condition_due_type_id) REFERENCES acm_awr_collection_condition_due_types(collection_condition_due_type_id);
ALTER TABLE acm_awr_collection_conditions ADD CONSTRAINT fk_users_TO_acm_awr_collection_conditions_created_user FOREIGN KEY (collection_condition_created_user_id) REFERENCES users(user_id);
ALTER TABLE acm_awr_collection_conditions ADD CONSTRAINT fk_users_TO_acm_awr_collection_conditions_updated_user FOREIGN KEY (collection_condition_updated_user_id) REFERENCES users(user_id);
ALTER TABLE acm_awr_collection_conditions ADD CONSTRAINT fk_users_TO_acm_awr_collection_conditions_deleted_user FOREIGN KEY (collection_condition_deleted_user_id) REFERENCES users(user_id);
CREATE UNIQUE INDEX UX_acm_awr_collection_conditions_code ON acm_awr_collection_conditions(collection_condition_code) WHERE (collection_condition_deleted = 0);
CREATE INDEX IDX_acm_awr_collection_conditions_due_type_id ON acm_awr_collection_conditions(collection_condition_due_type_id);


-- ----------------------------------------------------------------
-- 3) LISTADO PERCEPCIONES IIBB DEL CLIENTE (dms_) 1:N - US-1840
-- ----------------------------------------------------------------
DO $$
BEGIN
  IF EXISTS (SELECT 1 FROM information_schema.tables WHERE table_schema='public' AND table_name='dms_partner_iibb_perceptions') THEN
    EXECUTE 'DROP TABLE public.dms_partner_iibb_perceptions CASCADE';
  END IF;
END $$;

CREATE TABLE dms_partner_iibb_perceptions
(
    partner_iibb_perception_id              INTEGER GENERATED ALWAYS AS IDENTITY NOT NULL,
    partner_iibb_perception_partner_id      INTEGER    NOT NULL,
    partner_iibb_perception_tax_code_id     INTEGER    NOT NULL,
    partner_iibb_perception_exempt_flag     NUMERIC(1) NOT NULL DEFAULT 0,
    partner_iibb_perception_multilateral_flag NUMERIC(1) NOT NULL DEFAULT 0,
    partner_iibb_perception_deleted_flag    NUMERIC(1) NOT NULL DEFAULT 0,
    partner_iibb_perception_created_dt      TIMESTAMP  NOT NULL DEFAULT CURRENT_TIMESTAMP,
    partner_iibb_perception_created_user_id INTEGER    NOT NULL,
    partner_iibb_perception_updated_dt      TIMESTAMP,
    partner_iibb_perception_updated_user_id INTEGER,
    partner_iibb_perception_deleted_dt      TIMESTAMP,
    partner_iibb_perception_deleted_user_id INTEGER
);
ALTER TABLE dms_partner_iibb_perceptions ADD PRIMARY KEY (partner_iibb_perception_id);
ALTER TABLE dms_partner_iibb_perceptions ADD CONSTRAINT fk_dms_partners_TO_dms_partner_iibb_perceptions FOREIGN KEY (partner_iibb_perception_partner_id) REFERENCES dms_partners(partner_id);
ALTER TABLE dms_partner_iibb_perceptions ADD CONSTRAINT fk_tax_codes_TO_dms_partner_iibb_perceptions FOREIGN KEY (partner_iibb_perception_tax_code_id) REFERENCES acm_awr_product_tax_codes(product_tax_code_id);
ALTER TABLE dms_partner_iibb_perceptions ADD CONSTRAINT fk_users_TO_dms_partner_iibb_perceptions_created_user FOREIGN KEY (partner_iibb_perception_created_user_id) REFERENCES users(user_id);
ALTER TABLE dms_partner_iibb_perceptions ADD CONSTRAINT fk_users_TO_dms_partner_iibb_perceptions_updated_user FOREIGN KEY (partner_iibb_perception_updated_user_id) REFERENCES users(user_id);
ALTER TABLE dms_partner_iibb_perceptions ADD CONSTRAINT fk_users_TO_dms_partner_iibb_perceptions_deleted_user FOREIGN KEY (partner_iibb_perception_deleted_user_id) REFERENCES users(user_id);
CREATE INDEX IDX_dms_partner_iibb_perceptions_partner_id ON dms_partner_iibb_perceptions(partner_iibb_perception_partner_id);
CREATE INDEX IDX_dms_partner_iibb_perceptions_tax_code_id ON dms_partner_iibb_perceptions(partner_iibb_perception_tax_code_id);


-- ----------------------------------------------------------------
-- 4) LISTADO PERCEPCION IVA DE LA EMPRESA (acm_awr_) 1:N - US-1851
-- ----------------------------------------------------------------
DO $$
BEGIN
  IF EXISTS (SELECT 1 FROM information_schema.tables WHERE table_schema='public' AND table_name='acm_awr_company_iva_perceptions') THEN
    EXECUTE 'DROP TABLE public.acm_awr_company_iva_perceptions CASCADE';
  END IF;
END $$;

CREATE TABLE acm_awr_company_iva_perceptions
(
    company_iva_perception_id              INTEGER GENERATED ALWAYS AS IDENTITY NOT NULL,
    company_iva_perception_company_id      INTEGER       NOT NULL,
    company_iva_perception_tax_code_id     INTEGER       NOT NULL,
    company_iva_perception_minimum_amt     NUMERIC(18,2) NOT NULL,
    company_iva_perception_percentage      NUMERIC(5,2)  NOT NULL,
    company_iva_perception_deleted         NUMERIC(1)    NOT NULL DEFAULT 0,
    company_iva_perception_created_dt      TIMESTAMP     NOT NULL DEFAULT CURRENT_TIMESTAMP,
    company_iva_perception_created_user_id INTEGER       NOT NULL,
    company_iva_perception_updated_dt      TIMESTAMP,
    company_iva_perception_updated_user_id INTEGER,
    company_iva_perception_deleted_dt      TIMESTAMP,
    company_iva_perception_deleted_user_id INTEGER
);
ALTER TABLE acm_awr_company_iva_perceptions ADD PRIMARY KEY (company_iva_perception_id);
ALTER TABLE acm_awr_company_iva_perceptions ADD CONSTRAINT fk_company_TO_acm_awr_company_iva_perceptions FOREIGN KEY (company_iva_perception_company_id) REFERENCES acm_awr_company(acm_awr_company_id);
ALTER TABLE acm_awr_company_iva_perceptions ADD CONSTRAINT fk_tax_codes_TO_acm_awr_company_iva_perceptions FOREIGN KEY (company_iva_perception_tax_code_id) REFERENCES acm_awr_product_tax_codes(product_tax_code_id);
ALTER TABLE acm_awr_company_iva_perceptions ADD CONSTRAINT fk_users_TO_acm_awr_company_iva_perceptions_created_user FOREIGN KEY (company_iva_perception_created_user_id) REFERENCES users(user_id);
ALTER TABLE acm_awr_company_iva_perceptions ADD CONSTRAINT fk_users_TO_acm_awr_company_iva_perceptions_updated_user FOREIGN KEY (company_iva_perception_updated_user_id) REFERENCES users(user_id);
ALTER TABLE acm_awr_company_iva_perceptions ADD CONSTRAINT fk_users_TO_acm_awr_company_iva_perceptions_deleted_user FOREIGN KEY (company_iva_perception_deleted_user_id) REFERENCES users(user_id);
CREATE INDEX IDX_acm_awr_company_iva_perceptions_company_id ON acm_awr_company_iva_perceptions(company_iva_perception_company_id);
CREATE INDEX IDX_acm_awr_company_iva_perceptions_tax_code_id ON acm_awr_company_iva_perceptions(company_iva_perception_tax_code_id);


-- ----------------------------------------------------------------
-- 5) LISTADO JURISDICCIONES IIBB DE LA EMPRESA (acm_awr_) 1:N - US-1851
-- ----------------------------------------------------------------
DO $$
BEGIN
  IF EXISTS (SELECT 1 FROM information_schema.tables WHERE table_schema='public' AND table_name='acm_awr_company_iibb_jurisdictions') THEN
    EXECUTE 'DROP TABLE public.acm_awr_company_iibb_jurisdictions CASCADE';
  END IF;
END $$;

CREATE TABLE acm_awr_company_iibb_jurisdictions
(
    company_iibb_jurisdiction_id              INTEGER GENERATED ALWAYS AS IDENTITY NOT NULL,
    company_iibb_jurisdiction_company_id      INTEGER       NOT NULL,
    company_iibb_jurisdiction_tax_code_id     INTEGER       NOT NULL,
    company_iibb_jurisdiction_alicuota_type_id INTEGER      NOT NULL,
    company_iibb_jurisdiction_minimum_amt     NUMERIC(18,2) NOT NULL,
    company_iibb_jurisdiction_default_alicuota NUMERIC(5,2),
    company_iibb_jurisdiction_deleted         NUMERIC(1)    NOT NULL DEFAULT 0,
    company_iibb_jurisdiction_created_dt      TIMESTAMP     NOT NULL DEFAULT CURRENT_TIMESTAMP,
    company_iibb_jurisdiction_created_user_id INTEGER       NOT NULL,
    company_iibb_jurisdiction_updated_dt      TIMESTAMP,
    company_iibb_jurisdiction_updated_user_id INTEGER,
    company_iibb_jurisdiction_deleted_dt      TIMESTAMP,
    company_iibb_jurisdiction_deleted_user_id INTEGER
);
ALTER TABLE acm_awr_company_iibb_jurisdictions ADD PRIMARY KEY (company_iibb_jurisdiction_id);
ALTER TABLE acm_awr_company_iibb_jurisdictions ADD CONSTRAINT fk_company_TO_acm_awr_company_iibb_jurisdictions FOREIGN KEY (company_iibb_jurisdiction_company_id) REFERENCES acm_awr_company(acm_awr_company_id);
ALTER TABLE acm_awr_company_iibb_jurisdictions ADD CONSTRAINT fk_tax_codes_TO_acm_awr_company_iibb_jurisdictions FOREIGN KEY (company_iibb_jurisdiction_tax_code_id) REFERENCES acm_awr_product_tax_codes(product_tax_code_id);
ALTER TABLE acm_awr_company_iibb_jurisdictions ADD CONSTRAINT fk_alicuota_types_TO_acm_awr_company_iibb_jurisdictions FOREIGN KEY (company_iibb_jurisdiction_alicuota_type_id) REFERENCES acm_awr_iibb_alicuota_types(iibb_alicuota_type_id);
ALTER TABLE acm_awr_company_iibb_jurisdictions ADD CONSTRAINT fk_users_TO_acm_awr_company_iibb_jurisdictions_created_user FOREIGN KEY (company_iibb_jurisdiction_created_user_id) REFERENCES users(user_id);
ALTER TABLE acm_awr_company_iibb_jurisdictions ADD CONSTRAINT fk_users_TO_acm_awr_company_iibb_jurisdictions_updated_user FOREIGN KEY (company_iibb_jurisdiction_updated_user_id) REFERENCES users(user_id);
ALTER TABLE acm_awr_company_iibb_jurisdictions ADD CONSTRAINT fk_users_TO_acm_awr_company_iibb_jurisdictions_deleted_user FOREIGN KEY (company_iibb_jurisdiction_deleted_user_id) REFERENCES users(user_id);
CREATE INDEX IDX_acm_awr_company_iibb_jurisdictions_company_id ON acm_awr_company_iibb_jurisdictions(company_iibb_jurisdiction_company_id);
CREATE INDEX IDX_acm_awr_company_iibb_jurisdictions_tax_code_id ON acm_awr_company_iibb_jurisdictions(company_iibb_jurisdiction_tax_code_id);
CREATE INDEX IDX_acm_awr_company_iibb_jurisdictions_alicuota_type_id ON acm_awr_company_iibb_jurisdictions(company_iibb_jurisdiction_alicuota_type_id);


-- ----------------------------------------------------------------
-- 6) COMPROBANTE DE VENTA DE REPUESTOS - CABECERA (dms_) - US-1841/1843/1818
-- ----------------------------------------------------------------
DO $$
BEGIN
  IF EXISTS (SELECT 1 FROM information_schema.tables WHERE table_schema='public' AND table_name='dms_spare_part_sale_invoices') THEN
    EXECUTE 'DROP TABLE public.dms_spare_part_sale_invoices CASCADE';
  END IF;
END $$;

CREATE TABLE dms_spare_part_sale_invoices
(
    spare_part_sale_invoice_id                   INTEGER GENERATED ALWAYS AS IDENTITY NOT NULL,
    spare_part_sale_invoice_branch_id            INTEGER       NOT NULL,
    spare_part_sale_invoice_partner_id           INTEGER       NOT NULL,
    spare_part_sale_invoice_voucher_type_id      INTEGER       NOT NULL,
    spare_part_sale_invoice_voucher_type_form_id INTEGER       NOT NULL,
    spare_part_sale_invoice_payment_condition_id INTEGER       NOT NULL,
    spare_part_sale_invoice_collection_condition_id INTEGER,
    spare_part_sale_invoice_sale_order_id        INTEGER,
    spare_part_sale_invoice_price_list_id        INTEGER       NOT NULL,
    spare_part_sale_invoice_iva_tax_id           INTEGER       NOT NULL,
    spare_part_sale_invoice_responsible_user_id  INTEGER       NOT NULL,
    spare_part_sale_invoice_date                 DATE          NOT NULL,
    spare_part_sale_invoice_pos_number           VARCHAR(5),
    spare_part_sale_invoice_number               VARCHAR(8),
    spare_part_sale_invoice_emission_type        VARCHAR(50),
    spare_part_sale_invoice_cai                  VARCHAR(50),
    spare_part_sale_invoice_cai_due_date         DATE,
    spare_part_sale_invoice_discount_percentage  NUMERIC(5,2),
    spare_part_sale_invoice_net_taxed_amt        NUMERIC(18,3),
    spare_part_sale_invoice_net_untaxed_amt      NUMERIC(18,3),
    spare_part_sale_invoice_iva_21_amt           NUMERIC(18,3),
    spare_part_sale_invoice_iva_105_amt          NUMERIC(18,3),
    spare_part_sale_invoice_subtotal_no_disc_amt NUMERIC(18,3),
    spare_part_sale_invoice_subtotal_disc_amt    NUMERIC(18,3),
    spare_part_sale_invoice_iva_perception_amt   NUMERIC(18,3),
    spare_part_sale_invoice_iibb_perception_amt  NUMERIC(18,3),
    spare_part_sale_invoice_total_amt            NUMERIC(18,3),
    spare_part_sale_invoice_deleted_flag         NUMERIC(1)    NOT NULL DEFAULT 0,
    spare_part_sale_invoice_created_dt           TIMESTAMP     NOT NULL DEFAULT CURRENT_TIMESTAMP,
    spare_part_sale_invoice_created_user_id      INTEGER       NOT NULL,
    spare_part_sale_invoice_updated_dt           TIMESTAMP,
    spare_part_sale_invoice_updated_user_id      INTEGER,
    spare_part_sale_invoice_deleted_dt           TIMESTAMP,
    spare_part_sale_invoice_deleted_user_id      INTEGER
);
ALTER TABLE dms_spare_part_sale_invoices ADD PRIMARY KEY (spare_part_sale_invoice_id);
ALTER TABLE dms_spare_part_sale_invoices ADD CONSTRAINT fk_branches_TO_dms_spare_part_sale_invoices FOREIGN KEY (spare_part_sale_invoice_branch_id) REFERENCES acm_awr_branches(acm_awr_branches_id);
ALTER TABLE dms_spare_part_sale_invoices ADD CONSTRAINT fk_partners_TO_dms_spare_part_sale_invoices FOREIGN KEY (spare_part_sale_invoice_partner_id) REFERENCES dms_partners(partner_id);
ALTER TABLE dms_spare_part_sale_invoices ADD CONSTRAINT fk_voucher_types_TO_dms_spare_part_sale_invoices FOREIGN KEY (spare_part_sale_invoice_voucher_type_id) REFERENCES acm_awr_voucher_types(voucher_type_id);
ALTER TABLE dms_spare_part_sale_invoices ADD CONSTRAINT fk_voucher_type_forms_TO_dms_spare_part_sale_invoices FOREIGN KEY (spare_part_sale_invoice_voucher_type_form_id) REFERENCES acm_awr_voucher_type_forms(voucher_type_form_id);
ALTER TABLE dms_spare_part_sale_invoices ADD CONSTRAINT fk_payment_conditions_TO_dms_spare_part_sale_invoices FOREIGN KEY (spare_part_sale_invoice_payment_condition_id) REFERENCES acm_awr_so_payment_conditions(payment_condition_id);
ALTER TABLE dms_spare_part_sale_invoices ADD CONSTRAINT fk_collection_conditions_TO_dms_spare_part_sale_invoices FOREIGN KEY (spare_part_sale_invoice_collection_condition_id) REFERENCES acm_awr_collection_conditions(collection_condition_id);
ALTER TABLE dms_spare_part_sale_invoices ADD CONSTRAINT fk_sale_orders_TO_dms_spare_part_sale_invoices FOREIGN KEY (spare_part_sale_invoice_sale_order_id) REFERENCES dms_sale_orders(sale_order_id);
ALTER TABLE dms_spare_part_sale_invoices ADD CONSTRAINT fk_price_lists_TO_dms_spare_part_sale_invoices FOREIGN KEY (spare_part_sale_invoice_price_list_id) REFERENCES dms_price_lists(price_list_id);
ALTER TABLE dms_spare_part_sale_invoices ADD CONSTRAINT fk_tax_codes_TO_dms_spare_part_sale_invoices_iva FOREIGN KEY (spare_part_sale_invoice_iva_tax_id) REFERENCES acm_awr_product_tax_codes(product_tax_code_id);
ALTER TABLE dms_spare_part_sale_invoices ADD CONSTRAINT fk_users_TO_dms_spare_part_sale_invoices_responsible FOREIGN KEY (spare_part_sale_invoice_responsible_user_id) REFERENCES users(user_id);
ALTER TABLE dms_spare_part_sale_invoices ADD CONSTRAINT fk_users_TO_dms_spare_part_sale_invoices_created_user FOREIGN KEY (spare_part_sale_invoice_created_user_id) REFERENCES users(user_id);
ALTER TABLE dms_spare_part_sale_invoices ADD CONSTRAINT fk_users_TO_dms_spare_part_sale_invoices_updated_user FOREIGN KEY (spare_part_sale_invoice_updated_user_id) REFERENCES users(user_id);
ALTER TABLE dms_spare_part_sale_invoices ADD CONSTRAINT fk_users_TO_dms_spare_part_sale_invoices_deleted_user FOREIGN KEY (spare_part_sale_invoice_deleted_user_id) REFERENCES users(user_id);
CREATE INDEX IDX_dms_spare_part_sale_invoices_branch_id ON dms_spare_part_sale_invoices(spare_part_sale_invoice_branch_id);
CREATE INDEX IDX_dms_spare_part_sale_invoices_partner_id ON dms_spare_part_sale_invoices(spare_part_sale_invoice_partner_id);
CREATE INDEX IDX_dms_spare_part_sale_invoices_voucher_type_id ON dms_spare_part_sale_invoices(spare_part_sale_invoice_voucher_type_id);
CREATE INDEX IDX_dms_spare_part_sale_invoices_voucher_type_form_id ON dms_spare_part_sale_invoices(spare_part_sale_invoice_voucher_type_form_id);
CREATE INDEX IDX_dms_spare_part_sale_invoices_payment_condition_id ON dms_spare_part_sale_invoices(spare_part_sale_invoice_payment_condition_id);
CREATE INDEX IDX_dms_spare_part_sale_invoices_collection_condition_id ON dms_spare_part_sale_invoices(spare_part_sale_invoice_collection_condition_id);
CREATE INDEX IDX_dms_spare_part_sale_invoices_sale_order_id ON dms_spare_part_sale_invoices(spare_part_sale_invoice_sale_order_id);
CREATE INDEX IDX_dms_spare_part_sale_invoices_price_list_id ON dms_spare_part_sale_invoices(spare_part_sale_invoice_price_list_id);
CREATE INDEX IDX_dms_spare_part_sale_invoices_iva_tax_id ON dms_spare_part_sale_invoices(spare_part_sale_invoice_iva_tax_id);
CREATE INDEX IDX_dms_spare_part_sale_invoices_responsible_user_id ON dms_spare_part_sale_invoices(spare_part_sale_invoice_responsible_user_id);


-- ----------------------------------------------------------------
-- 7) COMPROBANTE DE VENTA - DETALLE / LINEAS (dms_) - US-1842
-- ----------------------------------------------------------------
DO $$
BEGIN
  IF EXISTS (SELECT 1 FROM information_schema.tables WHERE table_schema='public' AND table_name='dms_spare_part_sale_invoice_items') THEN
    EXECUTE 'DROP TABLE public.dms_spare_part_sale_invoice_items CASCADE';
  END IF;
END $$;

CREATE TABLE dms_spare_part_sale_invoice_items
(
    spare_part_sale_invoice_item_id                 INTEGER GENERATED ALWAYS AS IDENTITY NOT NULL,
    spare_part_sale_invoice_item_invoice_id         INTEGER       NOT NULL,
    spare_part_sale_invoice_item_entry_type_id      INTEGER       NOT NULL,
    spare_part_sale_invoice_item_product_catalog_id INTEGER,
    spare_part_sale_invoice_item_accounting_concept_id INTEGER    NOT NULL,
    spare_part_sale_invoice_item_tax_code_id        INTEGER,
    spare_part_sale_invoice_item_description        VARCHAR(200),
    spare_part_sale_invoice_item_lot                VARCHAR(50),
    spare_part_sale_invoice_item_grava_flag         NUMERIC(1),
    spare_part_sale_invoice_item_alicuota           NUMERIC(5,2),
    spare_part_sale_invoice_item_quantity           NUMERIC(18,3),
    spare_part_sale_invoice_item_unit_cost_amt      NUMERIC(18,3),
    spare_part_sale_invoice_item_price_amt          NUMERIC(18,3),
    spare_part_sale_invoice_item_discount_percentage NUMERIC(5,2),
    spare_part_sale_invoice_item_subtotal_no_tax_amt NUMERIC(18,3),
    spare_part_sale_invoice_item_subtotal_tax_amt   NUMERIC(18,3),
    spare_part_sale_invoice_item_deleted_flag       NUMERIC(1)    NOT NULL DEFAULT 0,
    spare_part_sale_invoice_item_created_dt         TIMESTAMP     NOT NULL DEFAULT CURRENT_TIMESTAMP,
    spare_part_sale_invoice_item_created_user_id    INTEGER       NOT NULL,
    spare_part_sale_invoice_item_updated_dt         TIMESTAMP,
    spare_part_sale_invoice_item_updated_user_id    INTEGER,
    spare_part_sale_invoice_item_deleted_dt         TIMESTAMP,
    spare_part_sale_invoice_item_deleted_user_id    INTEGER
);
ALTER TABLE dms_spare_part_sale_invoice_items ADD PRIMARY KEY (spare_part_sale_invoice_item_id);
ALTER TABLE dms_spare_part_sale_invoice_items ADD CONSTRAINT fk_invoice_TO_dms_spare_part_sale_invoice_items FOREIGN KEY (spare_part_sale_invoice_item_invoice_id) REFERENCES dms_spare_part_sale_invoices(spare_part_sale_invoice_id);
ALTER TABLE dms_spare_part_sale_invoice_items ADD CONSTRAINT fk_entry_types_TO_dms_spare_part_sale_invoice_items FOREIGN KEY (spare_part_sale_invoice_item_entry_type_id) REFERENCES acm_awr_spare_part_sale_invoice_entry_types(entry_type_id);
ALTER TABLE dms_spare_part_sale_invoice_items ADD CONSTRAINT fk_products_TO_dms_spare_part_sale_invoice_items FOREIGN KEY (spare_part_sale_invoice_item_product_catalog_id) REFERENCES dms_products_catalog(product_catalog_id);
ALTER TABLE dms_spare_part_sale_invoice_items ADD CONSTRAINT fk_acc_concepts_TO_dms_spare_part_sale_invoice_items FOREIGN KEY (spare_part_sale_invoice_item_accounting_concept_id) REFERENCES dms_accounting_concepts(accounting_concept_id);
ALTER TABLE dms_spare_part_sale_invoice_items ADD CONSTRAINT fk_tax_codes_TO_dms_spare_part_sale_invoice_items FOREIGN KEY (spare_part_sale_invoice_item_tax_code_id) REFERENCES acm_awr_product_tax_codes(product_tax_code_id);
ALTER TABLE dms_spare_part_sale_invoice_items ADD CONSTRAINT fk_users_TO_dms_spart_sale_inv_items_created_user FOREIGN KEY (spare_part_sale_invoice_item_created_user_id) REFERENCES users(user_id);
ALTER TABLE dms_spare_part_sale_invoice_items ADD CONSTRAINT fk_users_TO_dms_spart_sale_inv_items_updated_user FOREIGN KEY (spare_part_sale_invoice_item_updated_user_id) REFERENCES users(user_id);
ALTER TABLE dms_spare_part_sale_invoice_items ADD CONSTRAINT fk_users_TO_dms_spart_sale_inv_items_deleted_user FOREIGN KEY (spare_part_sale_invoice_item_deleted_user_id) REFERENCES users(user_id);
CREATE INDEX IDX_dms_spart_sale_inv_items_invoice_id ON dms_spare_part_sale_invoice_items(spare_part_sale_invoice_item_invoice_id);
CREATE INDEX IDX_dms_spart_sale_inv_items_entry_type_id ON dms_spare_part_sale_invoice_items(spare_part_sale_invoice_item_entry_type_id);
CREATE INDEX IDX_dms_spart_sale_inv_items_product_catalog_id ON dms_spare_part_sale_invoice_items(spare_part_sale_invoice_item_product_catalog_id);
CREATE INDEX IDX_dms_spart_sale_inv_items_accounting_concept_id ON dms_spare_part_sale_invoice_items(spare_part_sale_invoice_item_accounting_concept_id);
CREATE INDEX IDX_dms_spart_sale_inv_items_tax_code_id ON dms_spare_part_sale_invoice_items(spare_part_sale_invoice_item_tax_code_id);


-- ----------------------------------------------------------------
-- 8) COMPROBANTE DE VENTA - PERCEPCIONES IVA/IIBB (dms_) - US-1845/1846
-- ----------------------------------------------------------------
DO $$
BEGIN
  IF EXISTS (SELECT 1 FROM information_schema.tables WHERE table_schema='public' AND table_name='dms_spare_part_sale_invoice_perceptions') THEN
    EXECUTE 'DROP TABLE public.dms_spare_part_sale_invoice_perceptions CASCADE';
  END IF;
END $$;

CREATE TABLE dms_spare_part_sale_invoice_perceptions
(
    spare_part_sale_invoice_perception_id           INTEGER GENERATED ALWAYS AS IDENTITY NOT NULL,
    spare_part_sale_invoice_perception_invoice_id   INTEGER       NOT NULL,
    spare_part_sale_invoice_perception_tax_code_id  INTEGER,
    spare_part_sale_invoice_perception_type         VARCHAR(10)   NOT NULL,
    spare_part_sale_invoice_perception_base_amt     NUMERIC(18,3),
    spare_part_sale_invoice_perception_alicuota     NUMERIC(5,2),
    spare_part_sale_invoice_perception_amt          NUMERIC(18,3),
    spare_part_sale_invoice_perception_deleted_flag NUMERIC(1)    NOT NULL DEFAULT 0,
    spare_part_sale_invoice_perception_created_dt   TIMESTAMP     NOT NULL DEFAULT CURRENT_TIMESTAMP,
    spare_part_sale_invoice_perception_created_user_id INTEGER    NOT NULL,
    spare_part_sale_invoice_perception_updated_dt   TIMESTAMP,
    spare_part_sale_invoice_perception_updated_user_id INTEGER,
    spare_part_sale_invoice_perception_deleted_dt   TIMESTAMP,
    spare_part_sale_invoice_perception_deleted_user_id INTEGER
);
ALTER TABLE dms_spare_part_sale_invoice_perceptions ADD PRIMARY KEY (spare_part_sale_invoice_perception_id);
ALTER TABLE dms_spare_part_sale_invoice_perceptions ADD CONSTRAINT fk_invoice_TO_dms_spart_sale_inv_perceptions FOREIGN KEY (spare_part_sale_invoice_perception_invoice_id) REFERENCES dms_spare_part_sale_invoices(spare_part_sale_invoice_id);
ALTER TABLE dms_spare_part_sale_invoice_perceptions ADD CONSTRAINT fk_tax_codes_TO_dms_spart_sale_inv_perceptions FOREIGN KEY (spare_part_sale_invoice_perception_tax_code_id) REFERENCES acm_awr_product_tax_codes(product_tax_code_id);
ALTER TABLE dms_spare_part_sale_invoice_perceptions ADD CONSTRAINT fk_users_TO_dms_spart_sale_inv_perceptions_created_user FOREIGN KEY (spare_part_sale_invoice_perception_created_user_id) REFERENCES users(user_id);
ALTER TABLE dms_spare_part_sale_invoice_perceptions ADD CONSTRAINT fk_users_TO_dms_spart_sale_inv_perceptions_updated_user FOREIGN KEY (spare_part_sale_invoice_perception_updated_user_id) REFERENCES users(user_id);
ALTER TABLE dms_spare_part_sale_invoice_perceptions ADD CONSTRAINT fk_users_TO_dms_spart_sale_inv_perceptions_deleted_user FOREIGN KEY (spare_part_sale_invoice_perception_deleted_user_id) REFERENCES users(user_id);
CREATE INDEX IDX_dms_spart_sale_inv_perceptions_invoice_id ON dms_spare_part_sale_invoice_perceptions(spare_part_sale_invoice_perception_invoice_id);
CREATE INDEX IDX_dms_spart_sale_inv_perceptions_tax_code_id ON dms_spare_part_sale_invoice_perceptions(spare_part_sale_invoice_perception_tax_code_id);


-- ----------------------------------------------------------------
-- 9) COMPROBANTE DE VENTA - CUOTAS (dms_) - US-1818/1833
-- ----------------------------------------------------------------
DO $$
BEGIN
  IF EXISTS (SELECT 1 FROM information_schema.tables WHERE table_schema='public' AND table_name='dms_spare_part_sale_invoice_installments') THEN
    EXECUTE 'DROP TABLE public.dms_spare_part_sale_invoice_installments CASCADE';
  END IF;
END $$;

CREATE TABLE dms_spare_part_sale_invoice_installments
(
    spare_part_sale_invoice_installment_id            INTEGER GENERATED ALWAYS AS IDENTITY NOT NULL,
    spare_part_sale_invoice_installment_invoice_id    INTEGER       NOT NULL,
    spare_part_sale_invoice_installment_number        INTEGER       NOT NULL,
    spare_part_sale_invoice_installment_due_date      DATE          NOT NULL,
    spare_part_sale_invoice_installment_amt           NUMERIC(18,3) NOT NULL,
    spare_part_sale_invoice_installment_advance_flag  NUMERIC(1)    NOT NULL DEFAULT 0,
    spare_part_sale_invoice_installment_deleted_flag  NUMERIC(1)    NOT NULL DEFAULT 0,
    spare_part_sale_invoice_installment_created_dt    TIMESTAMP     NOT NULL DEFAULT CURRENT_TIMESTAMP,
    spare_part_sale_invoice_installment_created_user_id INTEGER     NOT NULL,
    spare_part_sale_invoice_installment_updated_dt    TIMESTAMP,
    spare_part_sale_invoice_installment_updated_user_id INTEGER,
    spare_part_sale_invoice_installment_deleted_dt    TIMESTAMP,
    spare_part_sale_invoice_installment_deleted_user_id INTEGER
);
ALTER TABLE dms_spare_part_sale_invoice_installments ADD PRIMARY KEY (spare_part_sale_invoice_installment_id);
ALTER TABLE dms_spare_part_sale_invoice_installments ADD CONSTRAINT fk_invoice_TO_dms_spart_sale_inv_installments FOREIGN KEY (spare_part_sale_invoice_installment_invoice_id) REFERENCES dms_spare_part_sale_invoices(spare_part_sale_invoice_id);
ALTER TABLE dms_spare_part_sale_invoice_installments ADD CONSTRAINT fk_users_TO_dms_spart_sale_inv_installments_created_user FOREIGN KEY (spare_part_sale_invoice_installment_created_user_id) REFERENCES users(user_id);
ALTER TABLE dms_spare_part_sale_invoice_installments ADD CONSTRAINT fk_users_TO_dms_spart_sale_inv_installments_updated_user FOREIGN KEY (spare_part_sale_invoice_installment_updated_user_id) REFERENCES users(user_id);
ALTER TABLE dms_spare_part_sale_invoice_installments ADD CONSTRAINT fk_users_TO_dms_spart_sale_inv_installments_deleted_user FOREIGN KEY (spare_part_sale_invoice_installment_deleted_user_id) REFERENCES users(user_id);
CREATE INDEX IDX_dms_spart_sale_inv_installments_invoice_id ON dms_spare_part_sale_invoice_installments(spare_part_sale_invoice_installment_invoice_id);


-- ----------------------------------------------------------------
-- 10) RELACION N:M REMITO <-> FACTURA DE VENTA (rel_) - US-1861/1853
-- ----------------------------------------------------------------
DO $$
BEGIN
  IF EXISTS (SELECT 1 FROM information_schema.tables WHERE table_schema='public' AND table_name='rel_albaran_spare_part_sale_invoices') THEN
    EXECUTE 'DROP TABLE public.rel_albaran_spare_part_sale_invoices CASCADE';
  END IF;
END $$;

CREATE TABLE rel_albaran_spare_part_sale_invoices
(
    rel_albaran_spare_part_sale_invoice_id INTEGER GENERATED ALWAYS AS IDENTITY NOT NULL,
    rel_albaran_id                         INTEGER NOT NULL,
    rel_spare_part_sale_invoice_id         INTEGER NOT NULL
);
ALTER TABLE rel_albaran_spare_part_sale_invoices ADD PRIMARY KEY (rel_albaran_spare_part_sale_invoice_id);
ALTER TABLE rel_albaran_spare_part_sale_invoices ADD CONSTRAINT fk_albaran_TO_rel_albaran_spare_part_sale_invoices FOREIGN KEY (rel_albaran_id) REFERENCES dms_albaran(albaran_id);
ALTER TABLE rel_albaran_spare_part_sale_invoices ADD CONSTRAINT fk_invoice_TO_rel_albaran_spare_part_sale_invoices FOREIGN KEY (rel_spare_part_sale_invoice_id) REFERENCES dms_spare_part_sale_invoices(spare_part_sale_invoice_id);
CREATE INDEX IDX_rel_albaran_spart_sale_inv_albaran_id ON rel_albaran_spare_part_sale_invoices(rel_albaran_id);
CREATE INDEX IDX_rel_albaran_spart_sale_inv_invoice_id ON rel_albaran_spare_part_sale_invoices(rel_spare_part_sale_invoice_id);
