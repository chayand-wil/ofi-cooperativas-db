-- ============================================================================
-- OFI Cooperativas - Consultas SQL de Análisis (solo puntos 1 y 2)
-- Requiere ejecutar antes:
--   1) Sql/DDL.sql o la secuencia equivalente
--   2) Sql/Inserts.sql
-- ============================================================================

-- 1) Ranking de socios por rentabilidad compuesta en la temporada activa.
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
), base AS (
    SELECT
        s.id AS socio_id,
        p.nombre || ' ' || p.apellido AS socio,
        s.tipo_asociacion,
        SUM(COALESCE(r.peso_neto_qq, r.peso_bruto_qq)) AS total_quintales_entregados,
        SUM(COALESCE(fc.quintales_netos * fc.precio_unitario, 0)) AS monto_bruto_pagado,
        SUM(COALESCE(be.monto_total_bono, 0)) AS monto_bonos_especialidad
    FROM socios s
    JOIN productores p ON p.id = s.productor_id
    CROSS JOIN temporada t
    LEFT JOIN recibos r
        ON r.productor_id = p.id
       AND r.fecha_recibo BETWEEN t.inicio AND t.fin
    LEFT JOIN facturas_compra fc ON fc.recibo_id = r.id
    LEFT JOIN bonos_especialidad be ON be.recibo_id = r.id
    WHERE s.estado_membresia = 'activo'
    GROUP BY s.id, p.nombre, p.apellido, s.tipo_asociacion
)
SELECT
    socio_id,
    socio,
    tipo_asociacion,
    total_quintales_entregados,
    monto_bruto_pagado,
    monto_bonos_especialidad,
    (monto_bruto_pagado + monto_bonos_especialidad) AS monto_total_acumulado,
    RANK() OVER (
        PARTITION BY tipo_asociacion
        ORDER BY (monto_bruto_pagado + monto_bonos_especialidad) DESC
    ) AS ranking
FROM base
ORDER BY tipo_asociacion, ranking, socio;

-- 2) Terrenos improductivos con evaluacion vigente.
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
), ultimo_visitado AS (
    SELECT
        vt.terreno_id,
        MAX(v.fecha_real_ejecucion) AS ultima_visita_completada
    FROM visitas_tecnicas v
    JOIN visita_terrenos vt ON vt.visita_id = v.id
    WHERE v.estado = 'completada'
    GROUP BY vt.terreno_id
)
SELECT
    te.nombre AS terreno,
    m.nombre AS municipio,
    s.tipo_asociacion,
    uv.ultima_visita_completada,
    emp.nombre || ' ' || emp.apellido AS tecnico
FROM terrenos te
JOIN municipios m ON m.id = te.municipio_id
JOIN socios s ON s.productor_id = te.productor_id AND s.estado_membresia = 'activo'
JOIN evaluaciones_tecnicas et ON et.terreno_id = te.id
JOIN ultimo_visitado uv ON uv.terreno_id = te.id
JOIN visitas_tecnicas v ON v.fecha_real_ejecucion = uv.ultima_visita_completada AND v.estado = 'completada'
JOIN empleados emp ON emp.id = v.tecnico_id
WHERE et.estado = 'aprobada'
  AND et.fecha_evaluacion >= CURRENT_DATE - INTERVAL '2 years'
  AND NOT EXISTS (
      SELECT 1
      FROM recibos r
      CROSS JOIN temporada t
      WHERE r.productor_id = te.productor_id
        AND r.fecha_recibo BETWEEN t.inicio AND t.fin
  )
ORDER BY te.nombre;


-- ============================================================================
-- 3) Eficiencia del beneficiado por cooperativa y mes.
-- ============================================================================
WITH base AS (
    SELECT
        c.id AS cooperativa_id,
        c.nombre AS cooperativa,
        DATE_TRUNC('month', bs.fecha)::DATE AS mes,
        AVG(bs.porcentaje_rendimiento) AS promedio_rendimiento,
        SUM(bs.qq_pergamino_entrada) AS total_quintales_procesados,
        SUM(COALESCE(bh.merma_kg, 0)) AS merma_total_acumulada
    FROM beneficiado_seco bs
    JOIN beneficiado_humedo bh ON bh.lote_id = bs.lote_id
    JOIN lotes_procesamiento lp ON lp.id = bs.lote_id
    JOIN recibos r ON r.id = lp.recibo_id
    JOIN bodegas b ON b.id = r.bodega_id
    JOIN cooperativas c ON c.id = b.cooperativa_id
    GROUP BY c.id, c.nombre, DATE_TRUNC('month', bs.fecha)::DATE
)
SELECT
    cooperativa,
    mes,
    ROUND(promedio_rendimiento, 2) AS promedio_rendimiento,
    total_quintales_procesados,
    ROUND(merma_total_acumulada, 2) AS merma_total_acumulada,
    CASE
        WHEN promedio_rendimiento >= 80 THEN 'Alto'
        WHEN promedio_rendimiento >= 70 THEN 'Medio'
        ELSE 'Bajo'
    END AS clasificacion_rendimiento
FROM base
ORDER BY cooperativa, mes;


-- ============================================================================
-- 4) Contratos en riesgo con proyeccion de deficit.
-- ============================================================================
WITH avance AS (
    SELECT
        ce.id AS contrato_id,
        ce.numero AS numero_contrato,
        ee.nombre AS empresa,
        ee.pais,
        ce.qq_totales_pactados,
        COALESCE(SUM(ex.quintales_exportados), 0) AS quintales_exportados,
        GREATEST(ce.qq_totales_pactados - COALESCE(SUM(ex.quintales_exportados), 0), 0) AS quintales_pendientes,
        ROUND(
            CASE
                WHEN ce.qq_totales_pactados = 0 THEN 0
                ELSE (COALESCE(SUM(ex.quintales_exportados), 0) / ce.qq_totales_pactados) * 100
            END,
            2
        ) AS porcentaje_cumplimiento,
        ce.fecha_entrega_est,
        (ce.fecha_entrega_est - CURRENT_DATE) AS dias_restantes
    FROM contratos_exportacion ce
    JOIN empresas_extranjeras ee ON ee.id = ce.empresa_id
    LEFT JOIN exportaciones ex ON ex.contrato_id = ce.id
    WHERE ce.estado = 'vigente'
    GROUP BY ce.id, ce.numero, ee.nombre, ee.pais, ce.qq_totales_pactados, ce.fecha_entrega_est
)
SELECT *
FROM avance
WHERE fecha_entrega_est BETWEEN CURRENT_DATE AND (CURRENT_DATE + 30)
  AND porcentaje_cumplimiento < 60
  AND quintales_pendientes > 50
ORDER BY dias_restantes, numero_contrato;


-- ============================================================================
-- 5) Comparativa de productividad socios vs externos por tipo de cafe.
-- ============================================================================
WITH base AS (
    SELECT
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
        AVG(COALESCE(r.peso_neto_qq, r.peso_bruto_qq)) AS promedio_quintales_por_recibo,
        AVG(fc.precio_unitario) AS precio_promedio_pagado,
        AVG(cc.puntaje_taza) AS puntaje_promedio_taza
    FROM recibos r
    JOIN tipos_cafe tc ON tc.id = r.tipo_cafe_id
    JOIN facturas_compra fc ON fc.recibo_id = r.id
    LEFT JOIN control_calidad cc ON cc.recibo_id = r.id
    GROUP BY tc.nombre,
             CASE
                 WHEN EXISTS (
                     SELECT 1
                     FROM socios s
                     WHERE s.productor_id = r.productor_id
                       AND s.estado_membresia = 'activo'
                 ) THEN 'socio'
                 ELSE 'externo'
             END
)
SELECT
    s.tipo_cafe,
    ROUND(s.promedio_quintales_por_recibo, 2) AS prom_quintales_socio,
    ROUND(e.promedio_quintales_por_recibo, 2) AS prom_quintales_externo,
    ROUND(s.precio_promedio_pagado, 2) AS precio_promedio_socio,
    ROUND(e.precio_promedio_pagado, 2) AS precio_promedio_externo,
    ROUND(s.puntaje_promedio_taza, 2) AS puntaje_promedio_socio,
    ROUND(e.puntaje_promedio_taza, 2) AS puntaje_promedio_externo,
    ROUND(
        ((s.precio_promedio_pagado - e.precio_promedio_pagado) / NULLIF(e.precio_promedio_pagado, 0)) * 100,
        2
    ) AS diferencia_porcentual_precio
FROM base s
JOIN base e
  ON e.tipo_cafe = s.tipo_cafe
 AND e.categoria_productor = 'externo'
WHERE s.categoria_productor = 'socio'
ORDER BY s.tipo_cafe;


-- ============================================================================
-- 6) Trazabilidad financiera de lotes de especialidad.
-- ============================================================================
SELECT
    lp.codigo AS lote,
    r.numero AS numero_recibo,
    p.nombre || ' ' || p.apellido AS productor,
    te.nombre AS terreno_origen,
    m.nombre AS municipio,
    r.fecha_recibo,
    cc.puntaje_taza,
    fc.monto_total AS monto_compra_base,
    be.monto_total_bono AS monto_bono,
    clf.nombre AS clasificacion_final,
    ex.numero AS numero_exportacion,
    ee.nombre AS empresa_destino,
    ee.pais AS pais_destino
FROM lotes_procesamiento lp
JOIN recibos r ON r.id = lp.recibo_id
JOIN productores p ON p.id = r.productor_id
LEFT JOIN terrenos te ON te.productor_id = p.id
LEFT JOIN municipios m ON m.id = te.municipio_id
JOIN control_calidad cc ON cc.recibo_id = r.id
JOIN facturas_compra fc ON fc.recibo_id = r.id
LEFT JOIN bonos_especialidad be ON be.recibo_id = r.id
LEFT JOIN clasificaciones_lote cl ON cl.lote_id = lp.id
LEFT JOIN clasificaciones_cafe clf ON clf.id = cl.clasificacion_id
LEFT JOIN LATERAL (
    SELECT ex2.numero, ee2.nombre, ee2.pais
    FROM exportaciones ex2
    JOIN contratos_exportacion ce2 ON ce2.id = ex2.contrato_id
    JOIN empresas_extranjeras ee2 ON ee2.id = ce2.empresa_id
    JOIN contrato_detalle cd2 ON cd2.contrato_id = ce2.id
    WHERE cd2.tipo_cafe_id = r.tipo_cafe_id
      AND cd2.clasificacion_id = cl.clasificacion_id
      AND ex2.fecha_despacho >= r.fecha_recibo
    ORDER BY ex2.fecha_despacho
    LIMIT 1
) ex ON TRUE
LEFT JOIN empresas_extranjeras ee ON ee.nombre = ex.nombre
WHERE cc.puntaje_taza >= 80
  AND r.fecha_recibo BETWEEN DATE '2025-12-01' AND DATE '2026-05-31'
ORDER BY r.fecha_recibo, lp.codigo;


-- ============================================================================
-- 7) Carga laboral de cargadores por bodega.
-- ============================================================================
WITH turnos AS (
    SELECT
        e.id AS cargador_id,
        e.nombre || ' ' || e.apellido AS cargador,
        b.id AS bodega_id,
        b.nombre AS bodega,
        COUNT(*) AS numero_turnos,
        SUM(td.sacos_descargados) AS total_sacos,
        AVG(td.sacos_descargados::NUMERIC) AS promedio_sacos_por_turno,
        AVG(EXTRACT(EPOCH FROM (td.hora_fin - td.hora_inicio)) / 3600.0) AS promedio_horas_por_turno
    FROM turnos_descarga td
    JOIN empleados e ON e.id = td.cargador_id
    JOIN recibos r ON r.id = td.recibo_id
    JOIN bodegas b ON b.id = r.bodega_id
    WHERE e.rol_id = 7
      AND r.fecha_recibo BETWEEN DATE '2025-12-01' AND DATE '2026-05-31'
    GROUP BY e.id, e.nombre, e.apellido, b.id, b.nombre
), bodega_frecuente AS (
    SELECT *
    FROM (
        SELECT
            e.id AS cargador_id,
            b.nombre AS bodega,
            COUNT(*) AS veces,
            ROW_NUMBER() OVER (PARTITION BY e.id ORDER BY COUNT(*) DESC, b.nombre) AS rn
        FROM turnos_descarga td
        JOIN empleados e ON e.id = td.cargador_id
        JOIN recibos r ON r.id = td.recibo_id
        JOIN bodegas b ON b.id = r.bodega_id
        WHERE e.rol_id = 7
          AND r.fecha_recibo BETWEEN DATE '2025-12-01' AND DATE '2026-05-31'
        GROUP BY e.id, b.nombre
    ) x
    WHERE rn = 1
)
SELECT
    t.cargador,
    t.numero_turnos,
    t.total_sacos,
    ROUND(t.promedio_sacos_por_turno, 2) AS promedio_sacos_por_turno,
    ROUND(t.promedio_horas_por_turno, 2) AS promedio_horas_por_turno,
    bf.bodega AS bodega_mas_frecuente
FROM turnos t
LEFT JOIN bodega_frecuente bf ON bf.cargador_id = t.cargador_id
WHERE t.numero_turnos > 5
ORDER BY t.total_sacos DESC, t.cargador;


-- ============================================================================
-- 8) Impacto de variaciones de precio en pagos realizados.
-- ============================================================================
WITH cambios AS (
    SELECT
        lp.tipo_cafe_id,
        tc.nombre AS tipo_cafe,
        DATE_TRUNC('day', lp.fecha_cambio)::DATE AS fecha_cambio,
        lp.precio_anterior,
        lp.precio_nuevo,
        lp.variacion_abs,
        lp.variacion_pct,
        LEAD(DATE_TRUNC('day', lp.fecha_cambio)::DATE) OVER (
            PARTITION BY lp.tipo_cafe_id
            ORDER BY lp.fecha_cambio, lp.id
        ) AS siguiente_cambio,
        COUNT(*) OVER (PARTITION BY lp.tipo_cafe_id) AS total_cambios_tipo
    FROM log_precios lp
    JOIN tipos_cafe tc ON tc.id = lp.tipo_cafe_id
    WHERE lp.precio_anterior IS NOT NULL
), facturacion_post_cambio AS (
    SELECT
        c.tipo_cafe_id,
        c.tipo_cafe,
        c.fecha_cambio,
        c.precio_anterior,
        c.precio_nuevo,
        c.variacion_abs,
        c.variacion_pct,
        SUM(COALESCE(r.peso_neto_qq, r.peso_bruto_qq)) AS quintales_comprados,
        SUM(fc.monto_total) AS monto_total_pagado,
        c.total_cambios_tipo
    FROM cambios c
    LEFT JOIN recibos r
      ON r.tipo_cafe_id = c.tipo_cafe_id
     AND r.fecha_recibo >= c.fecha_cambio
     AND (
         c.siguiente_cambio IS NULL
         OR r.fecha_recibo < c.siguiente_cambio
     )
    LEFT JOIN facturas_compra fc ON fc.recibo_id = r.id
    GROUP BY c.tipo_cafe_id, c.tipo_cafe, c.fecha_cambio, c.precio_anterior, c.precio_nuevo,
             c.variacion_abs, c.variacion_pct, c.total_cambios_tipo
)
SELECT
    tipo_cafe,
    fecha_cambio,
    precio_anterior,
    precio_nuevo,
    variacion_abs,
    variacion_pct,
    quintales_comprados,
    monto_total_pagado
FROM facturacion_post_cambio
WHERE total_cambios_tipo >= 2
ORDER BY tipo_cafe, fecha_cambio;


-- ============================================================================
-- 9) Desempeno tecnico de agronomos con impacto en produccion.
-- ============================================================================
WITH tecnicos AS (
    SELECT id AS tecnico_id, nombre || ' ' || apellido AS tecnico
    FROM empleados
    WHERE rol_id = 3
      AND estado = 'activo'
), evaluaciones AS (
    SELECT
        et.tecnico_id,
        COUNT(*) AS evaluaciones_realizadas,
        COUNT(*) FILTER (WHERE et.estado = 'aprobada') AS evaluaciones_aprobadas,
        ROUND(
            COUNT(*) FILTER (WHERE et.estado = 'aprobada')::NUMERIC
            / NULLIF(COUNT(*), 0) * 100,
            2
        ) AS tasa_aprobacion
    FROM evaluaciones_tecnicas et
    GROUP BY et.tecnico_id
), visitas AS (
    SELECT
        v.tecnico_id,
        COUNT(*) FILTER (WHERE v.estado = 'completada') AS visitas_completadas,
        COUNT(DISTINCT vt.terreno_id) FILTER (WHERE v.estado = 'completada') AS terrenos_distintos_visitados
    FROM visitas_tecnicas v
    LEFT JOIN visita_terrenos vt ON vt.visita_id = v.id
    GROUP BY v.tecnico_id
), produccion AS (
    SELECT
        et.tecnico_id,
        SUM(COALESCE(r.peso_neto_qq, r.peso_bruto_qq)) AS total_quintales_terrenos_aprobados,
        SUM(CASE WHEN cc.es_especialidad THEN COALESCE(r.peso_neto_qq, r.peso_bruto_qq) ELSE 0 END) AS quintales_especialidad
    FROM evaluaciones_tecnicas et
    JOIN terrenos te ON te.id = et.terreno_id
    JOIN recibos r ON r.productor_id = te.productor_id
    JOIN control_calidad cc ON cc.recibo_id = r.id
    WHERE et.estado = 'aprobada'
      AND r.fecha_recibo BETWEEN DATE '2025-12-01' AND DATE '2026-05-31'
    GROUP BY et.tecnico_id
)
SELECT
    t.tecnico,
    COALESCE(e.evaluaciones_realizadas, 0) AS evaluaciones_realizadas,
    COALESCE(e.evaluaciones_aprobadas, 0) AS evaluaciones_aprobadas,
    COALESCE(e.tasa_aprobacion, 0) AS tasa_aprobacion,
    COALESCE(v.visitas_completadas, 0) AS visitas_completadas,
    COALESCE(v.terrenos_distintos_visitados, 0) AS terrenos_distintos_visitados,
    COALESCE(p.total_quintales_terrenos_aprobados, 0) AS total_quintales_terrenos_aprobados,
    COALESCE(p.quintales_especialidad, 0) AS quintales_especialidad
FROM tecnicos t
LEFT JOIN evaluaciones e ON e.tecnico_id = t.tecnico_id
LEFT JOIN visitas v ON v.tecnico_id = t.tecnico_id
LEFT JOIN produccion p ON p.tecnico_id = t.tecnico_id
ORDER BY total_quintales_terrenos_aprobados DESC, t.tecnico;


-- ============================================================================
-- 10) Reporte consolidado mensual de la bodega central.
-- ============================================================================
WITH base AS (
    SELECT
        DATE_TRUNC('month', t.fecha_llegada)::DATE AS mes,
        'traslado' AS tipo_movimiento,
        c.nombre AS clasificacion,
        NULL::TEXT AS empresa_destino,
        e.nombre || ' ' || e.apellido AS transportista,
        t.cantidad_qq AS cantidad_qq
    FROM traslados t
    JOIN clasificaciones_cafe c ON c.id = t.clasificacion_id
    JOIN empleados e ON e.id = t.transportista_id
    WHERE t.bodega_destino_id = 4
      AND t.fecha_llegada IS NOT NULL

    UNION ALL

    SELECT
        DATE_TRUNC('month', ex.fecha_despacho)::DATE AS mes,
        'exportacion' AS tipo_movimiento,
        NULL::clasificacion_cafe_enum AS clasificacion,
        ee.nombre AS empresa_destino,
        e.nombre || ' ' || e.apellido AS transportista,
        ex.quintales_exportados AS cantidad_qq
    FROM exportaciones ex
    JOIN contratos_exportacion ce ON ce.id = ex.contrato_id
    JOIN empresas_extranjeras ee ON ee.id = ce.empresa_id
    JOIN empleados e ON e.id = ex.transportista_id
    WHERE ex.bodega_origen_id = 4
), meses AS (
    SELECT DISTINCT mes
    FROM base
), resumen_traslados AS (
    SELECT
        mes,
        SUM(cantidad_qq) FILTER (WHERE clasificacion = 'Extra') AS recibidos_extra,
        SUM(cantidad_qq) FILTER (WHERE clasificacion = 'Superior') AS recibidos_superior,
        SUM(cantidad_qq) FILTER (WHERE clasificacion = 'Segunda') AS recibidos_segunda,
        SUM(cantidad_qq) FILTER (WHERE clasificacion = 'Tercera') AS recibidos_tercera,
        SUM(cantidad_qq) FILTER (WHERE clasificacion = 'Caracol') AS recibidos_caracol,
        SUM(cantidad_qq) FILTER (WHERE clasificacion = 'Peaberry') AS recibidos_peaberry,
        SUM(cantidad_qq) FILTER (WHERE clasificacion = 'Descarte') AS recibidos_descarte,
        SUM(cantidad_qq) AS total_traslados
    FROM base
    WHERE tipo_movimiento = 'traslado'
    GROUP BY mes
), resumen_exportaciones AS (
    SELECT
        mes,
        SUM(cantidad_qq) FILTER (WHERE empresa_destino = 'NordCoffee LLC') AS exportados_nordcoffee,
        SUM(cantidad_qq) FILTER (WHERE empresa_destino = 'AromaTrade GmbH') AS exportados_aromatrade,
        SUM(cantidad_qq) AS total_exportaciones
    FROM base
    WHERE tipo_movimiento = 'exportacion'
    GROUP BY mes
), saldo AS (
    SELECT
        m.mes,
        COALESCE(rt.total_traslados, 0) AS total_traslados,
        COALESCE(re.total_exportaciones, 0) AS total_exportaciones,
        SUM(COALESCE(rt.total_traslados, 0) - COALESCE(re.total_exportaciones, 0)) OVER (ORDER BY m.mes) AS saldo_teorico_cierre
    FROM meses m
    LEFT JOIN resumen_traslados rt ON rt.mes = m.mes
    LEFT JOIN resumen_exportaciones re ON re.mes = m.mes
), top_traslados AS (
    SELECT DISTINCT ON (mes)
        mes,
        transportista
    FROM (
        SELECT
            DATE_TRUNC('month', t.fecha_llegada)::DATE AS mes,
            e.nombre || ' ' || e.apellido AS transportista,
            SUM(t.cantidad_qq) AS total_qq
        FROM traslados t
        JOIN empleados e ON e.id = t.transportista_id
        WHERE t.bodega_destino_id = 4
          AND t.fecha_llegada IS NOT NULL
        GROUP BY DATE_TRUNC('month', t.fecha_llegada)::DATE, e.nombre, e.apellido
    ) x
    ORDER BY mes, total_qq DESC, transportista
), top_exportaciones AS (
    SELECT DISTINCT ON (mes)
        mes,
        transportista
    FROM (
        SELECT
            DATE_TRUNC('month', ex.fecha_despacho)::DATE AS mes,
            e.nombre || ' ' || e.apellido AS transportista,
            SUM(ex.quintales_exportados) AS total_qq
        FROM exportaciones ex
        JOIN empleados e ON e.id = ex.transportista_id
        WHERE ex.bodega_origen_id = 4
        GROUP BY DATE_TRUNC('month', ex.fecha_despacho)::DATE, e.nombre, e.apellido
    ) x
    ORDER BY mes, total_qq DESC, transportista
)
SELECT
    rt.mes,
    rt.recibidos_extra,
    rt.recibidos_superior,
    rt.recibidos_segunda,
    rt.recibidos_tercera,
    rt.recibidos_caracol,
    rt.recibidos_peaberry,
    rt.recibidos_descarte,
    re.exportados_nordcoffee,
    re.exportados_aromatrade,
    s.saldo_teorico_cierre,
    tt.transportista AS transportista_mayor_traslado,
    te.transportista AS transportista_mayor_exportacion
FROM resumen_traslados rt
LEFT JOIN resumen_exportaciones re ON re.mes = rt.mes
LEFT JOIN saldo s ON s.mes = rt.mes
LEFT JOIN top_traslados tt ON tt.mes = rt.mes
LEFT JOIN top_exportaciones te ON te.mes = rt.mes
WHERE (COALESCE(rt.total_traslados, 0) + COALESCE(re.total_exportaciones, 0)) > 100
ORDER BY rt.mes;
