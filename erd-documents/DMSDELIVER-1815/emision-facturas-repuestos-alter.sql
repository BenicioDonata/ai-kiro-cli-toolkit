-- ================================================================
-- DMSDELIVER-1815 - Repuestos: Emision de Facturas
-- ALTER de tablas EXISTENTES (el dev los lleva a STAGE/PROD; SIN DevOps de scripts).
-- Refleja el DER ampliaciones-config.erd.json (tablas amarillas).
-- ================================================================

-- ----------------------------------------------------------------
-- dms_partners (US-1840) - Percepcion de IVA (exclusivo cliente)
-- ----------------------------------------------------------------
ALTER TABLE dms_partners ADD COLUMN partner_iva_perception_flag NUMERIC(1) NOT NULL DEFAULT 0;

-- ----------------------------------------------------------------
-- acm_awr_company (US-1851) - Datos fiscales de la empresa
-- Nota: la tabla usa prefijo acm_awr_company_ (Opcion A: columnas nuevas con el mismo prefijo).
-- ----------------------------------------------------------------
ALTER TABLE acm_awr_company ADD COLUMN acm_awr_company_iibb VARCHAR(50);
ALTER TABLE acm_awr_company ADD COLUMN acm_awr_company_activity_start_date DATE;
ALTER TABLE acm_awr_company ADD COLUMN acm_awr_company_iva_perception_agent_flag NUMERIC(1) NOT NULL DEFAULT 0;
ALTER TABLE acm_awr_company ADD COLUMN acm_awr_company_iibb_perception_agent_flag NUMERIC(1) NOT NULL DEFAULT 0;

-- ----------------------------------------------------------------
-- acm_awr_branches (US-1852) - Domicilio de la sucursal
-- ----------------------------------------------------------------
ALTER TABLE acm_awr_branches ADD COLUMN branch_province_id INTEGER;
ALTER TABLE acm_awr_branches ADD COLUMN branch_locality VARCHAR(100);
ALTER TABLE acm_awr_branches ADD COLUMN branch_postal_code VARCHAR(20);
ALTER TABLE acm_awr_branches ADD COLUMN branch_email VARCHAR(200);
ALTER TABLE acm_awr_branches ADD CONSTRAINT fk_provincia_TO_acm_awr_branches FOREIGN KEY (branch_province_id) REFERENCES acm_awr_provincia(provincia_id);
CREATE INDEX IDX_acm_awr_branches_province_id ON acm_awr_branches(branch_province_id);

-- ----------------------------------------------------------------
-- dms_albaran (US-1861) - Estado de facturacion + Proforma (nullable, sin FK activa)
-- ----------------------------------------------------------------
ALTER TABLE dms_albaran ADD COLUMN albaran_billing_status_id INTEGER;
ALTER TABLE dms_albaran ADD COLUMN albaran_proforma_id INTEGER;
ALTER TABLE dms_albaran ADD CONSTRAINT fk_billing_statuses_TO_dms_albaran FOREIGN KEY (albaran_billing_status_id) REFERENCES acm_awr_billing_statuses(billing_status_id);
CREATE INDEX IDX_dms_albaran_billing_status_id ON dms_albaran(albaran_billing_status_id);
-- Nota: albaran_proforma_id queda nullable SIN FK activa (Proforma de Repuestos DMSDELIVER-1875 aun no creada).
