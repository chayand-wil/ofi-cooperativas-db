-- ============================================================================
-- OFI Cooperativas - Vistas Requeridas (Sección 3.2)
-- Requisito: ejecutar primero mapeo_postgresql.sql
-- ============================================================================

DROP VIEW IF EXISTS v_rendimiento_terrenos;
DROP VIEW IF EXISTS v_trazabilidad_lote;
DROP VIEW IF EXISTS v_contratos_avance;
DROP VIEW IF EXISTS v_pagos_pendientes;
DROP VIEW IF EXISTS v_socios_activos_terrenos;
DROP VIEW IF EXISTS v_saldo_bodegas;
DROP VIEW IF EXISTS v_resumen_temporada;

-- 1) Total de quintales por semana, tipo de cafe y categoria de productor.
CREATE VIEW v_resumen_temporada AS
WITH temporada AS (
    SELECT
        CASE
            WHEN EXTRACT(MONTH FROM CURRENT_DATE) >= 12
                THEN MAKE_DATE(EXTRACT(YEAR FROM CURRENT_DATE)::INT, 12, 1)
            ELSE MAKE_DATE(EXTRACT(YEAR FROM CURRENT_DATE)::INT - 1, 12, 1)
        END AS inicio,
        CASE
            WHEN EXTRACT(MONTH FROM CURRENT_DATE) >= 12
                THEN MAKE_DATE(EXTRACT(YEAR FROM CURRENT_DATE)::INT + 1, 5, 31)
            ELSE MAKE_DATE(EXTRACT(YEAR FROM CURRENT_DATE)::INT, 5, 31)
        END AS fin
)
SELECT
    DATE_TRUNC('week', r.fecha_recibo)::DATE AS semana_inicio,
    tc.nombre AS tipo_cafe,
    CASE
        WHEN EXISTS (
            SELECT 1
            FROM socios s
            WHERE s.productor_id = r.productor_id
              AND s.estado_membresia = 'activo'
        ) THEN 'socio'
        ELSE 'externo'
    END AS categoria_productor,
    COUNT(*) AS total_recibos,
    SUM(COALESCE(r.peso_neto_qq, r.peso_bruto_qq)) AS quintales_totales
FROM recibos r
JOIN tipos_cafe tc ON tc.id = r.tipo_cafe_id
CROSS JOIN temporada t
WHERE r.fecha_recibo BETWEEN t.inicio AND t.fin
GROUP BY
    DATE_TRUNC('week', r.fecha_recibo)::DATE,
    tc.nombre,
    CASE
        WHEN EXISTS (
            SELECT 1
            FROM socios s
            WHERE s.productor_id = r.productor_id
              AND s.estado_membresia = 'activo'
        ) THEN 'socio'
        ELSE 'externo'
    END;


-- 2) Saldo actual por bodega y clasificacion.
CREATE VIEW v_saldo_bodegas AS
SELECT
    b.id AS bodega_id,
    b.codigo AS codigo_bodega,
    b.nombre AS nombre_bodega,
    c.nombre AS cooperativa,
    tc.nombre AS tipo_cafe,
    cc.nombre AS clasificacion,
    ic.cantidad_qq,
    ic.ultima_actualizacion
FROM inventario_cafe ic
JOIN bodegas b ON b.id = ic.bodega_id
JOIN cooperativas c ON c.id = b.cooperativa_id
JOIN tipos_cafe tc ON tc.id = ic.tipo_cafe_id
JOIN clasificaciones_cafe cc ON cc.id = ic.clasificacion_id;


-- 3) Socios activos, terrenos aprobados y area total acumulada.
CREATE VIEW v_socios_activos_terrenos AS
SELECT
    s.id AS socio_id,
    p.id AS productor_id,
    p.nombre || ' ' || p.apellido AS productor,
    s.tipo_asociacion,
    c.nombre AS cooperativa,
    COUNT(DISTINCT t.id) FILTER (
        WHERE EXISTS (
            SELECT 1
            FROM evaluaciones_tecnicas et
            WHERE et.terreno_id = t.id
              AND et.estado = 'aprobada'
        )
    ) AS terrenos_aprobados,
    COALESCE(
        SUM(
            CASE
                WHEN EXISTS (
                    SELECT 1
                    FROM evaluaciones_tecnicas et
                    WHERE et.terreno_id = t.id
                      AND et.estado = 'aprobada'
                ) THEN COALESCE(t.area_calculada_cuerdas, t.area_estimada_cuerdas, 0)
                ELSE 0
            END
        ),
        0
    ) AS area_total_cuerdas
FROM socios s
JOIN productores p ON p.id = s.productor_id
JOIN cooperativas c ON c.id = s.cooperativa_id
LEFT JOIN terrenos t ON t.productor_id = p.id
WHERE s.estado_membresia = 'activo'
GROUP BY s.id, p.id, p.nombre, p.apellido, s.tipo_asociacion, c.nombre;


-- 4) Facturas pendientes de pago y saldo remanente.
CREATE VIEW v_pagos_pendientes AS
SELECT
    fc.id AS factura_id,
    fc.numero AS numero_factura,
    fc.fecha_factura,
    r.numero AS numero_recibo,
    p.id AS productor_id,
    p.nombre || ' ' || p.apellido AS productor,
    fc.monto_total,
    COALESCE(fc.anticipo, 0) AS anticipo,
    fc.saldo_pagar,
    CASE
        WHEN fc.saldo_pagar > 0 THEN 'pendiente'
        ELSE 'liquidada'
    END AS estado_pago
FROM facturas_compra fc
JOIN recibos r ON r.id = fc.recibo_id
JOIN productores p ON p.id = r.productor_id
WHERE fc.saldo_pagar > 0
   OR fc.estado = 'pendiente';


-- 5) Avance de contratos vigentes.
CREATE VIEW v_contratos_avance AS
SELECT
    ce.id AS contrato_id,
    ce.numero AS numero_contrato,
    ee.nombre AS empresa,
    ce.estado,
    ce.qq_totales_pactados AS quintales_pactados,
    COALESCE(SUM(e.quintales_exportados), 0) AS quintales_exportados,
    GREATEST(ce.qq_totales_pactados - COALESCE(SUM(e.quintales_exportados), 0), 0) AS quintales_pendientes,
    ROUND(
        CASE
            WHEN ce.qq_totales_pactados = 0 THEN 0
            ELSE (COALESCE(SUM(e.quintales_exportados), 0) / ce.qq_totales_pactados) * 100
        END,
        2
    ) AS porcentaje_cumplimiento,
    ce.fecha_entrega_est
FROM contratos_exportacion ce
JOIN empresas_extranjeras ee ON ee.id = ce.empresa_id
LEFT JOIN exportaciones e ON e.contrato_id = ce.id
WHERE ce.estado = 'vigente'
GROUP BY ce.id, ce.numero, ee.nombre, ce.estado, ce.qq_totales_pactados, ce.fecha_entrega_est;


-- 6) Historial de trazabilidad por lote (filtrar por lote_codigo en consulta).
CREATE VIEW v_trazabilidad_lote AS
SELECT
    lp.id AS lote_id,
    lp.codigo AS lote_codigo,
    r.id AS recibo_id,
    r.numero AS recibo_numero,
    r.fecha_recibo,
    p.id AS productor_id,
    p.nombre || ' ' || p.apellido AS productor,
    b.id AS bodega_recepcion_id,
    b.nombre AS bodega_recepcion,
    tc.id AS tipo_cafe_id,
    tc.nombre AS tipo_cafe,
    bh.fecha AS fecha_beneficiado_humedo,
    bh.volumen_entrada_qq,
    bh.merma_kg,
    s.fecha_inicio AS fecha_inicio_secado,
    s.fecha_fin AS fecha_fin_secado,
    bs.fecha AS fecha_beneficiado_seco,
    bs.qq_pergamino_entrada,
    bs.qq_oro_resultado,
    bs.porcentaje_rendimiento,
    cc.id AS clasificacion_id,
    cc.nombre AS clasificacion,
    cl.cantidad_qq AS cantidad_clasificada_qq,
    tr.id AS traslado_id,
    tr.numero AS traslado_numero,
    tr.fecha_salida AS traslado_fecha_salida,
    e.id AS exportacion_id,
    e.numero AS exportacion_numero,
    e.fecha_despacho,
    ce.numero AS contrato_numero,
    ee.nombre AS empresa_destino
FROM lotes_procesamiento lp
JOIN recibos r ON r.id = lp.recibo_id
JOIN productores p ON p.id = r.productor_id
JOIN bodegas b ON b.id = r.bodega_id
JOIN tipos_cafe tc ON tc.id = r.tipo_cafe_id
LEFT JOIN beneficiado_humedo bh ON bh.lote_id = lp.id
LEFT JOIN secado s ON s.lote_id = lp.id
LEFT JOIN beneficiado_seco bs ON bs.lote_id = lp.id
LEFT JOIN clasificaciones_lote cl ON cl.lote_id = lp.id
LEFT JOIN clasificaciones_cafe cc ON cc.id = cl.clasificacion_id
LEFT JOIN LATERAL (
    SELECT t.*
    FROM traslados t
    WHERE t.bodega_origen_id = r.bodega_id
      AND (cc.id IS NULL OR t.clasificacion_id = cc.id)
      AND t.fecha_salida::DATE >= r.fecha_recibo
    ORDER BY t.fecha_salida DESC
    LIMIT 1
) tr ON TRUE
LEFT JOIN LATERAL (
    SELECT ex.*
    FROM exportaciones ex
    JOIN contrato_detalle cd ON cd.contrato_id = ex.contrato_id
    WHERE cd.tipo_cafe_id = r.tipo_cafe_id
      AND (cc.id IS NULL OR cd.clasificacion_id = cc.id)
      AND ex.fecha_despacho >= r.fecha_recibo
    ORDER BY ex.fecha_despacho DESC
    LIMIT 1
) e ON TRUE
LEFT JOIN contratos_exportacion ce ON ce.id = e.contrato_id
LEFT JOIN empresas_extranjeras ee ON ee.id = ce.empresa_id;


-- 7) Rendimiento por terreno (asociado por productor y temporada activa).
CREATE VIEW v_rendimiento_terrenos AS
WITH temporada AS (
    SELECT
        CASE
            WHEN EXTRACT(MONTH FROM CURRENT_DATE) >= 12
                THEN MAKE_DATE(EXTRACT(YEAR FROM CURRENT_DATE)::INT, 12, 1)
            ELSE MAKE_DATE(EXTRACT(YEAR FROM CURRENT_DATE)::INT - 1, 12, 1)
        END AS inicio,
        CASE
            WHEN EXTRACT(MONTH FROM CURRENT_DATE) >= 12
                THEN MAKE_DATE(EXTRACT(YEAR FROM CURRENT_DATE)::INT + 1, 5, 31)
            ELSE MAKE_DATE(EXTRACT(YEAR FROM CURRENT_DATE)::INT, 5, 31)
        END AS fin
), entregas AS (
    SELECT
        r.productor_id,
        SUM(COALESCE(r.peso_neto_qq, r.peso_bruto_qq)) AS total_entregado_qq,
        BOOL_OR(COALESCE(cc.es_especialidad, FALSE)) AS genero_especialidad
    FROM recibos r
    LEFT JOIN control_calidad cc ON cc.recibo_id = r.id
    CROSS JOIN temporada t
    WHERE r.fecha_recibo BETWEEN t.inicio AND t.fin
    GROUP BY r.productor_id
), clases AS (
    SELECT
        r.productor_id,
        STRING_AGG(DISTINCT ccf.nombre::TEXT, ', ' ORDER BY ccf.nombre::TEXT) AS clasificaciones_obtenidas
    FROM lotes_procesamiento lp
    JOIN recibos r ON r.id = lp.recibo_id
    JOIN clasificaciones_lote cl ON cl.lote_id = lp.id
    JOIN clasificaciones_cafe ccf ON ccf.id = cl.clasificacion_id
    CROSS JOIN temporada t
    WHERE r.fecha_recibo BETWEEN t.inicio AND t.fin
    GROUP BY r.productor_id
)
SELECT
    te.id AS terreno_id,
    te.codigo AS terreno_codigo,
    te.nombre AS terreno,
    m.nombre AS municipio,
    p.id AS productor_id,
    p.nombre || ' ' || p.apellido AS productor,
    COALESCE(en.total_entregado_qq, 0) AS total_cafe_temporada_qq,
    COALESCE(cl.clasificaciones_obtenidas, 'Sin clasificacion') AS clasificaciones_obtenidas,
    COALESCE(en.genero_especialidad, FALSE) AS genero_cafe_especialidad
FROM terrenos te
JOIN municipios m ON m.id = te.municipio_id
JOIN productores p ON p.id = te.productor_id
LEFT JOIN entregas en ON en.productor_id = p.id
LEFT JOIN clases cl ON cl.productor_id = p.id;
