-- ================================================================
-- DMSDELIVER-1815 - Precargas de tablas tecnicas (solo lectura)
-- ================================================================

-- Forma de ingreso del detalle (Repuestos / Descriptiva) - US-1842
DO $$
BEGIN
  IF EXISTS (SELECT 1 FROM information_schema.tables WHERE table_schema='public' AND table_name='acm_awr_spare_part_sale_invoice_entry_types') THEN
    EXECUTE 'TRUNCATE TABLE public.acm_awr_spare_part_sale_invoice_entry_types RESTART IDENTITY CASCADE';
    INSERT INTO public.acm_awr_spare_part_sale_invoice_entry_types
      (entry_type_code, entry_type_name, entry_type_description, entry_type_visible, entry_type_visible_order, entry_type_deleted, entry_type_created_dt, entry_type_created_user_id, entry_type_updated_dt, entry_type_updated_user_id, entry_type_deleted_dt, entry_type_deleted_user_id)
    VALUES
      ('spare_parts', 'Repuestos', NULL, 1, 1, 0, NOW(), (SELECT udf_super_admin_user_id()), NULL, NULL, NULL, NULL),
      ('descriptive', 'Descriptiva', NULL, 1, 2, 0, NOW(), (SELECT udf_super_admin_user_id()), NULL, NULL, NULL, NULL);
  END IF;
END $$;

-- Tipo de vencimiento de la condicion de cobro (Fecha Factura / Quincena) - US-1833
DO $$
BEGIN
  IF EXISTS (SELECT 1 FROM information_schema.tables WHERE table_schema='public' AND table_name='acm_awr_collection_condition_due_types') THEN
    EXECUTE 'TRUNCATE TABLE public.acm_awr_collection_condition_due_types RESTART IDENTITY CASCADE';
    INSERT INTO public.acm_awr_collection_condition_due_types
      (collection_condition_due_type_code, collection_condition_due_type_name, collection_condition_due_type_description, collection_condition_due_type_visible, collection_condition_due_type_visible_order, collection_condition_due_type_deleted, collection_condition_due_type_created_dt, collection_condition_due_type_created_user_id, collection_condition_due_type_updated_dt, collection_condition_due_type_updated_user_id, collection_condition_due_type_deleted_dt, collection_condition_due_type_deleted_user_id)
    VALUES
      ('invoice_date', 'Fecha Factura', NULL, 1, 1, 0, NOW(), (SELECT udf_super_admin_user_id()), NULL, NULL, NULL, NULL),
      ('fortnight', 'Quincena', NULL, 1, 2, 0, NOW(), (SELECT udf_super_admin_user_id()), NULL, NULL, NULL, NULL);
  END IF;
END $$;

-- Tipo de alicuota IIBB (Fija / Padron) - US-1851
DO $$
BEGIN
  IF EXISTS (SELECT 1 FROM information_schema.tables WHERE table_schema='public' AND table_name='acm_awr_iibb_alicuota_types') THEN
    EXECUTE 'TRUNCATE TABLE public.acm_awr_iibb_alicuota_types RESTART IDENTITY CASCADE';
    INSERT INTO public.acm_awr_iibb_alicuota_types
      (iibb_alicuota_type_code, iibb_alicuota_type_name, iibb_alicuota_type_description, iibb_alicuota_type_visible, iibb_alicuota_type_visible_order, iibb_alicuota_type_deleted, iibb_alicuota_type_created_dt, iibb_alicuota_type_created_user_id, iibb_alicuota_type_updated_dt, iibb_alicuota_type_updated_user_id, iibb_alicuota_type_deleted_dt, iibb_alicuota_type_deleted_user_id)
    VALUES
      ('fixed', 'Fija', NULL, 1, 1, 0, NOW(), (SELECT udf_super_admin_user_id()), NULL, NULL, NULL, NULL),
      ('padron', 'Padron', NULL, 1, 2, 0, NOW(), (SELECT udf_super_admin_user_id()), NULL, NULL, NULL, NULL);
  END IF;
END $$;

-- Estado de facturacion del remito (No facturado / Parcial / Facturado) - US-1861
DO $$
BEGIN
  IF EXISTS (SELECT 1 FROM information_schema.tables WHERE table_schema='public' AND table_name='acm_awr_billing_statuses') THEN
    EXECUTE 'TRUNCATE TABLE public.acm_awr_billing_statuses RESTART IDENTITY CASCADE';
    INSERT INTO public.acm_awr_billing_statuses
      (billing_status_code, billing_status_name, billing_status_description, billing_status_visible, billing_status_visible_order, billing_status_deleted, billing_status_created_dt, billing_status_created_user_id, billing_status_updated_dt, billing_status_updated_user_id, billing_status_deleted_dt, billing_status_deleted_user_id)
    VALUES
      ('not_billed', 'No facturado', NULL, 1, 1, 0, NOW(), (SELECT udf_super_admin_user_id()), NULL, NULL, NULL, NULL),
      ('partially_billed', 'Facturado parcialmente', NULL, 1, 2, 0, NOW(), (SELECT udf_super_admin_user_id()), NULL, NULL, NULL, NULL),
      ('billed', 'Facturado', NULL, 1, 3, 0, NOW(), (SELECT udf_super_admin_user_id()), NULL, NULL, NULL, NULL);
  END IF;
END $$;
