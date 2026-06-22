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
