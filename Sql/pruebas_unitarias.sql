-- Nota: por cuestiones de prueba algunas instrucciones se 
-- ejecutan dentro de bloques BEGIN...ROLLBACK para evitar cambios permanentes en la base de datos.    
-- Pruebas unitarias 

-- Funciones
-- fn_precio_compra
SELECT fn_precio_compra(1,1,'2026-05-01') AS fn_precio_compra;

-- fn_saldo_contrato
SELECT fn_saldo_contrato(1) AS fn_saldo_contrato;

-- fn_clasificar_socio
SELECT fn_clasificar_socio(1) AS fn_clasificar_socio;

-- fn_area_terreno
SELECT fn_area_terreno(1) AS fn_area_terreno;




-- Procedures (ejecutar cada bloque; están envueltos en transacción y hacen ROLLBACK)


-- sp_registrar_recibo
BEGIN;
CALL sp_registrar_recibo(
  'REC-TEST-UNIT1', 1, 1, 2, 3, 1,
  25.00, 35.50, '2026-05-01', '08:30:00', 1, 'efectivo', 100.00,
  NULL, NULL, NULL, 85.50, 11.5, 75.0, 'Ninguno'
);
SELECT COUNT(*) AS recibos_creados FROM recibos WHERE numero = 'REC-TEST-UNIT';
SELECT COUNT(*) AS facturas_creadas FROM facturas_compra WHERE numero = 'F-REC-TEST-UNIT';
SELECT COUNT(*) AS control_creado FROM control_calidad WHERE recibo_id = (SELECT id FROM recibos WHERE numero = 'REC-TEST-UNIT');
ROLLBACK;
-- Triggers demostrados: trg_actualizar_inventario_recibo, trg_bono_especialidad (si crea control_calidad)


-- sp_trasladar_cafe
BEGIN;
CALL sp_trasladar_cafe(
  'TRA-TEST-UNIT', 1, 2, 1, 7, 5.00,
  6, 1, 2, 4, '2026-05-01 10:00:00', 'Prueba'
);
SELECT numero, estado FROM traslados WHERE numero = 'TRA-TEST-UNIT';
SELECT COUNT(*) AS movimientos_creados FROM movimientos_inventario WHERE referencia_id = (SELECT id FROM traslados WHERE numero = 'TRA-TEST-UNIT' LIMIT 1);
ROLLBACK;
-- Triggers demostrados: ninguno directo (procedimiento inserta traslados y movimientos_inventario)


-- sp_registrar_exportacion (prueba de rechazo esperado si excede saldo)
BEGIN;
CALL sp_registrar_exportacion(
  'EXP-TEST-UNIT', 1, 4, 6, 1, 1,
  '2026-05-01', 50.00, 1, 1
);
ROLLBACK;
-- Triggers demostrados: trg_validar_contrato (BEFORE INSERT ON exportaciones)


-- sp_agendar_visita
BEGIN;
CALL sp_agendar_visita(1, 2, '2026-05-15', ARRAY[1,4]);
SELECT COUNT(*) AS visitas_creadas FROM visitas_tecnicas WHERE gerente_id = 1 AND tecnico_id = 2 AND fecha_programada = '2026-05-15';
SELECT COUNT(*) AS terrenos_asignados FROM visita_terrenos WHERE visita_id IN (SELECT id FROM visitas_tecnicas WHERE gerente_id = 1 AND tecnico_id = 2 AND fecha_programada = '2026-05-15');
ROLLBACK;
-- Triggers demostrados: ninguno directo (inserta visitas_tecnicas y visita_terrenos)


-- sp_aprobar_evaluacion
BEGIN;
CALL sp_aprobar_evaluacion(1, 2, 'aprobada', 'Prueba unidad', '2026-05-02');
SELECT id, estado, supervisor_id, fecha_decision FROM evaluaciones_tecnicas WHERE id = 1;
ROLLBACK;
-- Triggers demostrados: actualizaciones en evaluaciones_tecnicas y socios (fn_clasificar_socio utilizada)







-- Triggers: acciones que los disparan 
-- trg_auditoria_empleados: update que cambia salario
BEGIN;
UPDATE empleados SET salario_base = salario_base + 1 WHERE id = 1;
SELECT COUNT(*) AS registros_audit FROM auditoria_empleados WHERE empleado_id = 1 AND campo_modificado = 'salario_base';
ROLLBACK;
-- Triggers demostrados: trg_auditoria_empleados

-- trg_log_precios: update de precio
BEGIN;
UPDATE precios_cafe SET precio_quintal = precio_quintal + 10 WHERE id = 1;
SELECT COUNT(*) AS logs_precios FROM log_precios WHERE precio_id = 1;
ROLLBACK;
-- Triggers demostrados: trg_log_precios

-- trg_bono_especialidad: insertar control_calidad con puntaje alto
BEGIN;
INSERT INTO control_calidad (recibo_id, responsable_id, porcentaje_humedad, rendimiento_estimado, defectos, puntaje_taza, es_especialidad, fecha_evaluacion, created_at, updated_at)
VALUES (1, 2, 11.0, 75.0, 'Ninguno', 88.0, TRUE, '2026-01-10', NOW(), NOW());
SELECT COUNT(*) AS bonos_creados FROM bonos_especialidad WHERE recibo_id = 1;
ROLLBACK;
-- Triggers demostrados: trg_bono_especialidad

-- trg_prevent_delete_socio_activo: intento de delete dentro de bloque para capturar excepción
DO $$ BEGIN
  BEGIN
    DELETE FROM socios WHERE productor_id = 1;
  EXCEPTION WHEN OTHERS THEN
    RAISE NOTICE 'Delete prevented: %', SQLERRM;
  END;
END $$;

-- Triggers demostrados: trg_prevent_delete_socio_activo

-- Prueba rol: trg_validar_rol_empleado y trg_historial_rol
DO $$ BEGIN
  BEGIN
    UPDATE empleados SET rol_id = (CASE WHEN rol_id = 1 THEN 2 ELSE 1 END) WHERE id = 3;
    RAISE NOTICE 'Role update attempted for empleado 3';
  EXCEPTION WHEN OTHERS THEN
    RAISE NOTICE 'Role update prevented: %', SQLERRM;
  END;
END $$;

-- Triggers demostrados: trg_validar_rol_empleado, trg_historial_rol
-- Fin pruebas unitarias






-- Pruebas vistas (concisas)
-- 1. v_resumen_temporada
SELECT * FROM v_resumen_temporada ORDER BY semana_inicio, tipo_cafe LIMIT 10;

-- 2. v_saldo_bodegas
SELECT * FROM v_saldo_bodegas ORDER BY bodega_id, tipo_cafe LIMIT 10;

-- 3. v_socios_activos_terrenos
SELECT * FROM v_socios_activos_terrenos ORDER BY socio_id LIMIT 10;

-- 4. v_pagos_pendientes
SELECT * FROM v_pagos_pendientes ORDER BY factura_id LIMIT 10;

-- 5. v_contratos_avance
SELECT * FROM v_contratos_avance ORDER BY contrato_id LIMIT 10;

-- 6. v_trazabilidad_lote
SELECT * FROM v_trazabilidad_lote ORDER BY lote_id LIMIT 10;

-- 7. v_rendimiento_terrenos
SELECT * FROM v_rendimiento_terrenos ORDER BY terreno_id LIMIT 10;