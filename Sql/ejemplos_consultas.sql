-- ============================================================================
-- Ejemplos de Consultas SQL - OFI Cooperativas
-- Técnicas: JOINs, WHERE, agregaciones, CTEs, subconsultas, validaciones
-- ============================================================================

-- ============================================================================
-- Índice: Operadores y Sentencias (qué sirven)
-- ============================================================================
-- SELECT: recuperar filas desde una o varias tablas.
-- JOIN (INNER, LEFT, RIGHT, FULL): combinar filas entre tablas según una condición.
-- CROSS JOIN: producto cartesiano (combinar todas las filas).
-- WHERE: filtrar filas por condición booleana.
-- IN / NOT IN: comprobar pertenencia en una lista o subconsulta.
-- BETWEEN: rango inclusivo (fechas, números).
-- GROUP BY: agrupar filas para agregaciones (COUNT, SUM, AVG, etc.).
-- HAVING: filtrar grupos (post-aggregation).
-- COUNT / SUM / AVG / MIN / MAX: funciones de agregación para cálculos por grupo.
-- DISTINCT: eliminar duplicados en resultados.
-- ORDER BY / LIMIT / OFFSET: ordenar y paginar resultados.
-- EXISTS / NOT EXISTS: verificar existencia (subconsultas eficientes).
-- Subconsultas correlacionadas: subquery que depende de la fila externa.
-- WITH (CTE): consultas comunes reutilizables y legibles.
-- Window functions (ROW_NUMBER, RANK, LAG, LEAD, FIRST_VALUE): cálculos por partición sin agrupar.
-- STRING_AGG / ARRAY_AGG / FILTER: agregaciones avanzadas y condicionales.
-- DATE_TRUNC / EXTRACT / MAKE_DATE: manipulación y extracción de componentes de fecha.
-- COALESCE / NULLIF: manejo de NULLs y evitar divisiones por cero.
-- CASE: expresiones condicionales en SELECT.
-- CAST / ::tipo: conversión explícita de tipos.
-- UNION / UNION ALL / EXCEPT / INTERSECT: operaciones entre conjuntos de resultados.
-- JSONB / ARRAY: tipos para datos semiestructurados y colecciones.
-- TRANSACTIONS (BEGIN / COMMIT / ROLLBACK): agrupar operaciones atómicas.
-- CALL (procedimientos): invocar lógica almacenada (procedures).
-- INSERT / UPDATE / DELETE: modificaciones de datos.
-- TRIGGERS: lógica automática al INSERT/UPDATE/DELETE (validaciones, auditoría).
-- RAISE EXCEPTION / RAISE NOTICE: control y mensajes dentro de PL/pgSQL.
-- SERIAL / IDENTITY / UUID: estrategias de claves primarias/autonumeradas.
-- ============================================================================

-- 1. INNER JOIN básico: recibos con datos del productor y bodega
SELECT r.numero, p.nombre, b.nombre AS bodega
FROM recibos r
INNER JOIN productores p ON p.id = r.productor_id
INNER JOIN bodegas b ON b.id = r.bodega_id
LIMIT 5;

-- 2. LEFT JOIN: socios con terrenos (incluir socios sin terrenos)
SELECT s.id, p.nombre, COUNT(t.id) AS terrenos_asignados
FROM socios s
LEFT JOIN terrenos t ON t.productor_id = s.productor_id
GROUP BY s.id, p.nombre
LIMIT 10;

-- 3. CROSS JOIN: combinación de temporadas con tipos de café
SELECT t.inicio, tc.nombre
FROM (
    SELECT MAKE_DATE(2025, 12, 1) AS inicio
    UNION ALL
    SELECT MAKE_DATE(2026, 1, 1)
) t
CROSS JOIN tipos_cafe tc
LIMIT 10;

-- 4. WHERE con condiciones simples
SELECT * FROM recibos WHERE fecha_recibo >= '2026-01-01' AND peso_neto_qq > 10 LIMIT 5;

-- 5. WHERE con IN
SELECT * FROM empleados WHERE rol_id IN (1, 2, 3) LIMIT 5;

-- 6. WHERE con BETWEEN
SELECT * FROM recibos WHERE fecha_recibo BETWEEN '2025-12-01' AND '2026-02-01' LIMIT 5;

-- 7. COUNT: contar recibos por productor
SELECT p.nombre, COUNT(*) AS total_recibos
FROM recibos r
JOIN productores p ON p.id = r.productor_id
GROUP BY r.productor_id, p.nombre
LIMIT 10;

-- 8. SUM y AVG: quintales totales y promedio por bodega
SELECT b.nombre, SUM(ic.cantidad_qq) AS total_qq, AVG(ic.cantidad_qq) AS promedio_qq
FROM inventario_cafe ic
JOIN bodegas b ON b.id = ic.bodega_id
GROUP BY ic.bodega_id, b.nombre
LIMIT 10;

-- 9. GROUP BY con HAVING: productores con más de 2 recibos
SELECT p.nombre, COUNT(*) AS total_recibos
FROM recibos r
JOIN productores p ON p.id = r.productor_id
GROUP BY r.productor_id, p.nombre
HAVING COUNT(*) > 2
LIMIT 10;

-- 10. MAX y MIN: fecha más antigua y más reciente de recibos
SELECT 
    MIN(fecha_recibo) AS primer_recibo,
    MAX(fecha_recibo) AS ultimo_recibo,
    MAX(peso_neto_qq) AS peso_max,
    MIN(peso_neto_qq) AS peso_min
FROM recibos;

-- 11. COALESCE: manejo de NULL en facturas (anticipo o 0)
SELECT id, numero, COALESCE(anticipo, 0) AS anticipo_seguro
FROM facturas_compra
LIMIT 5;

-- 12. NULLIF: evitar división por cero
SELECT 
    id, 
    precio_anterior, 
    precio_nuevo,
    ROUND((precio_nuevo - precio_anterior) / NULLIF(precio_anterior, 0) * 100, 2) AS variacion_pct
FROM log_precios
WHERE precio_anterior IS NOT NULL
LIMIT 5;

-- 13. CASE: clasificar socios por tipo de asociación
SELECT 
    s.id,
    p.nombre,
    CASE 
        WHEN s.tipo_asociacion = 'A' THEN 'Premium'
        WHEN s.tipo_asociacion = 'B' THEN 'Estándar'
        WHEN s.tipo_asociacion = 'C' THEN 'Básico'
        ELSE 'Indefinido'
    END AS categoria
FROM socios s
JOIN productores p ON p.id = s.productor_id
LIMIT 10;

-- 14. IS NULL y IS NOT NULL: empleados sin teléfono
SELECT * FROM empleados WHERE telefono IS NULL LIMIT 5;

-- 15. DISTINCT: tipos de café únicos en recibos
SELECT DISTINCT tc.nombre
FROM recibos r
JOIN tipos_cafe tc ON tc.id = r.tipo_cafe_id;

-- 16. ORDER BY con DESC: recibos ordenados por fecha descendente
SELECT numero, fecha_recibo FROM recibos ORDER BY fecha_recibo DESC LIMIT 5;

-- 17. LIMIT y OFFSET: paginación (página 2, 10 registros por página)
SELECT * FROM empleados ORDER BY id LIMIT 10 OFFSET 10;

-- 18. EXISTS: productores que tienen al menos un recibo
SELECT DISTINCT p.nombre
FROM productores p
WHERE EXISTS (SELECT 1 FROM recibos r WHERE r.productor_id = p.id)
LIMIT 10;

-- 19. NOT EXISTS: productores SIN recibos
SELECT p.nombre
FROM productores p
WHERE NOT EXISTS (SELECT 1 FROM recibos r WHERE r.productor_id = p.id)
LIMIT 5;

-- 20. Subconsulta con IN: empleados que registraron recibos
SELECT DISTINCT e.nombre
FROM empleados e
WHERE e.id IN (SELECT DISTINCT bodeguero_id FROM recibos)
LIMIT 5;

-- 21. Common Table Expression (CTE): facturas pendientes
WITH facturas_sin_pagar AS (
    SELECT id, numero, saldo_pagar
    FROM facturas_compra
    WHERE saldo_pagar > 0
)
SELECT COUNT(*) AS total_pendiente FROM facturas_sin_pagar;

-- 22. CTE múltiple: socios activos y sus entregas en temporada
WITH temporada AS (
    SELECT 
        MAKE_DATE(EXTRACT(YEAR FROM CURRENT_DATE)::INT - 1, 12, 1) AS inicio,
        MAKE_DATE(EXTRACT(YEAR FROM CURRENT_DATE)::INT, 5, 31) AS fin
),
entregas AS (
    SELECT r.productor_id, COUNT(*) AS total_entregas
    FROM recibos r, temporada t
    WHERE r.fecha_recibo BETWEEN t.inicio AND t.fin
    GROUP BY r.productor_id
)
SELECT s.id, p.nombre, e.total_entregas
FROM socios s
LEFT JOIN entregas e ON e.productor_id = s.productor_id
JOIN productores p ON p.id = s.productor_id
WHERE s.estado_membresia = 'activo'
LIMIT 10;

-- 23. Window Functions: ROW_NUMBER para ranking de recibos por productor
SELECT
    p.nombre,
    r.numero,
    r.peso_neto_qq,
    ROW_NUMBER() OVER (PARTITION BY r.productor_id ORDER BY r.fecha_recibo DESC) AS recibo_ranking
FROM recibos r
JOIN productores p ON p.id = r.productor_id
LIMIT 10;

-- 24. Window Functions: LEAD y LAG para comparar precios consecutivos
SELECT
    id,
    precio_quintal,
    LAG(precio_quintal) OVER (ORDER BY id) AS precio_anterior,
    LEAD(precio_quintal) OVER (ORDER BY id) AS precio_siguiente,
    precio_quintal - LAG(precio_quintal) OVER (ORDER BY id) AS cambio
FROM precios_cafe
LIMIT 10;

-- 25. Window Functions: FIRST_VALUE y LAST_VALUE (como en fn_area_terreno)
SELECT
    numero_orden,
    coord_x,
    coord_y,
    FIRST_VALUE(coord_x) OVER (ORDER BY numero_orden) AS x_inicial,
    LAST_VALUE(coord_x) OVER (ORDER BY numero_orden ROWS BETWEEN UNBOUNDED PRECEDING AND UNBOUNDED FOLLOWING) AS x_final
FROM esquineros_terreno
WHERE terreno_id = 1
LIMIT 5;

-- 26. STRING_AGG: clasificaciones agrupadas por lote
SELECT
    lp.codigo,
    STRING_AGG(cc.nombre, ', ' ORDER BY cc.nombre) AS clasificaciones
FROM lotes_procesamiento lp
LEFT JOIN clasificaciones_lote cl ON cl.lote_id = lp.id
LEFT JOIN clasificaciones_cafe cc ON cc.id = cl.clasificacion_id
GROUP BY lp.id, lp.codigo
LIMIT 5;

-- 27. DATE_TRUNC: agrupar por semana
SELECT
    DATE_TRUNC('week', fecha_recibo)::DATE AS semana_inicio,
    COUNT(*) AS recibos_semana
FROM recibos
GROUP BY DATE_TRUNC('week', fecha_recibo)
ORDER BY semana_inicio DESC
LIMIT 10;

-- 28. EXTRACT: filtrar por mes
SELECT * FROM recibos
WHERE EXTRACT(MONTH FROM fecha_recibo) = 1
LIMIT 5;

-- 29. MAKE_DATE: crear fechas dinámicas
SELECT 
    MAKE_DATE(2025, 12, 1) AS inicio_temporada,
    MAKE_DATE(2026, 5, 31) AS fin_temporada;

-- 30. ROUND: redondear cálculos de precios
SELECT
    id,
    precio_quintal,
    ROUND(precio_quintal * 1.10, 2) AS precio_con_recargo_10pct
FROM precios_cafe
LIMIT 5;

-- 31. Validación: filtrar facturas con inconsistencias
SELECT id, numero, monto_total, anticipo, saldo_pagar
FROM facturas_compra
WHERE (monto_total - anticipo) <> saldo_pagar
LIMIT 5;

-- 32. UNION: combinar dos consultas diferentes
SELECT p.nombre, 'Bodeguero' AS rol FROM empleados p WHERE rol_id = 4
UNION
SELECT p.nombre, 'Supervisor' AS rol FROM empleados p WHERE rol_id = 5
LIMIT 10;

-- 33. EXCEPT: empleados que tienen rol pero no registraron recibos como bodeguero
SELECT DISTINCT e.id
FROM empleados e
EXCEPT
SELECT DISTINCT bodeguero_id FROM recibos;

-- 34. Validación con booleano: productos especiales
SELECT
    cc.es_especialidad,
    COUNT(*) AS total_registros
FROM control_calidad cc
GROUP BY cc.es_especialidad;

-- 35. Array operations: terrenos asignados a una visita
SELECT
    vt.visita_id,
    ARRAY_AGG(vt.terreno_id) AS terrenos_array,
    COUNT(*) AS total_terrenos
FROM visita_terrenos vt
GROUP BY vt.visita_id
LIMIT 5;

-- 36. FILTER: contar solo registros con condición
SELECT
    b.nombre,
    COUNT(*) AS total_inventario,
    COUNT(*) FILTER (WHERE ic.cantidad_qq > 20) AS alto_inventario
FROM inventario_cafe ic
JOIN bodegas b ON b.id = ic.bodega_id
GROUP BY b.id, b.nombre
LIMIT 5;

-- 37. CAST: conversión de tipos
SELECT 
    id,
    CAST(peso_bruto_qq AS INTEGER) AS peso_entero,
    CAST(fecha_recibo AS TEXT) AS fecha_texto
FROM recibos
LIMIT 5;

-- 38. ORDER BY múltiple: ordenar por bodega y luego por cantidad
SELECT bodega_id, cantidad_qq, tipo_cafe_id
FROM inventario_cafe
ORDER BY bodega_id ASC, cantidad_qq DESC
LIMIT 10;

-- 39. Subconsulta correlacionada: promedio de peso por tipo de café
SELECT
    tc.nombre,
    (SELECT AVG(r.peso_neto_qq) FROM recibos r WHERE r.tipo_cafe_id = tc.id) AS promedio_peso
FROM tipos_cafe tc
LIMIT 10;

-- 40. Validación de rango: auditoría de cambios razonables
SELECT
    ae.empleado_id,
    ae.campo_modificado,
    ae.valor_anterior,
    ae.valor_nuevo,
    CASE
        WHEN ae.campo_modificado = 'salario_base'
             AND CAST(ae.valor_nuevo AS DECIMAL) > CAST(ae.valor_anterior AS DECIMAL) * 1.5
        THEN 'ALERTA: Aumento > 50%'
        ELSE 'Normal'
    END AS validacion
FROM auditoria_empleados ae
WHERE ae.campo_modificado = 'salario_base'
LIMIT 10;

-- ============================================================================
-- Apéndice: Tipos de datos usados y ejemplos
-- ============================================================================
-- Tipos numéricos
-- INTEGER / INT
-- BIGINT
-- DECIMAL / NUMERIC(precision, scale)
-- Ejemplo:
-- id SERIAL PRIMARY KEY,
-- cantidad_qq DECIMAL(10,2) NOT NULL

-- Tipos de texto
-- VARCHAR(n), TEXT
-- Ejemplo:
-- nombre VARCHAR(100) NOT NULL,
-- descripcion TEXT

-- Tipos fecha/hora
-- DATE, TIME, TIMESTAMP [WITH TIME ZONE]
-- Ejemplo:
-- fecha_recibo DATE,
-- hora_recibo TIME,
-- created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()

-- Booleano
-- BOOLEAN
-- Ejemplo: es_especialidad BOOLEAN DEFAULT FALSE

-- Tipos especializados
-- UUID (identificadores), JSONB (datos semiestructurados), ARRAY types
-- Ejemplo: metadata JSONB, etiquetas TEXT[]

-- Enums
-- Se usan enums definidos como tipos (por ejemplo: forma_pago, estado)
-- Ejemplo de uso en columna: forma_pago forma_pago_enum NOT NULL

-- Nota: en Postgres modernos se recomienda usar IDENTITY en lugar de SERIAL para nuevas tablas:
-- id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY

-- ============================================================================
-- FIN EJEMPLOS
-- ============================================================================
