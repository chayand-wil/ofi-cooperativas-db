-- ============================================================================
-- OFI Cooperativas - Datos Semilla
-- Requiere ejecutar antes:
--   1) Sql/mapeo_postgresql.sql
--   2) Sql/fase1_logica_negocio.sql
-- ============================================================================

BEGIN;

-- ============================================================================
-- CATALOGOS
-- ============================================================================

INSERT INTO municipios (id, nombre, departamento, created_at, updated_at) VALUES
(1, 'Huehuetenango', 'Huehuetenango', NOW(), NOW()),
(2, 'Chiantla', 'Huehuetenango', NOW(), NOW()),
(3, 'Cuilco', 'Huehuetenango', NOW(), NOW()),
(4, 'La Democracia', 'Huehuetenango', NOW(), NOW());

INSERT INTO roles (id, nombre, descripcion, created_at, updated_at) VALUES
(1, 'gerente_general', 'Gerente General', NOW(), NOW()),
(2, 'supervisor', 'Supervisor', NOW(), NOW()),
(3, 'tecnico_agronomo', 'Tecnico Agronomo', NOW(), NOW()),
(4, 'contador', 'Contador', NOW(), NOW()),
(5, 'bodeguero', 'Bodeguero', NOW(), NOW()),
(6, 'transportista', 'Transportista', NOW(), NOW()),
(7, 'cargador', 'Cargador', NOW(), NOW()),
(8, 'administrador', 'Administrador', NOW(), NOW());

INSERT INTO tipos_cafe (id, nombre, descripcion, created_at, updated_at) VALUES
(1, 'cereza', 'Cafe con pulpa', NOW(), NOW()),
(2, 'pergamino_humedo', 'Cafe despulpado sin secar', NOW(), NOW()),
(3, 'pergamino_seco', 'Cafe listo para beneficiado', NOW(), NOW()),
(4, 'cafe_oro', 'Cafe verde', NOW(), NOW());

INSERT INTO clasificaciones_cafe (id, nombre, descripcion, created_at, updated_at) VALUES
(1, 'Extra', 'Clasificacion Extra', NOW(), NOW()),
(2, 'Superior', 'Clasificacion Superior', NOW(), NOW()),
(3, 'Segunda', 'Clasificacion Segunda', NOW(), NOW()),
(4, 'Tercera', 'Clasificacion Tercera', NOW(), NOW()),
(5, 'Caracol', 'Clasificacion Caracol', NOW(), NOW()),
(6, 'Peaberry', 'Clasificacion Peaberry', NOW(), NOW()),
(7, 'Descarte', 'Clasificacion Descarte', NOW(), NOW());

INSERT INTO tipos_insumo (id, nombre, descripcion, created_at, updated_at) VALUES
(1, 'insecticida', 'Insecticida', NOW(), NOW()),
(2, 'fungicida', 'Fungicida', NOW(), NOW()),
(3, 'abono_organico', 'Abono organico', NOW(), NOW()),
(4, 'almacigo', 'Almacigo', NOW(), NOW());

INSERT INTO variedades_cafe (id, nombre, created_at, updated_at) VALUES
(1, 'Bourbon', NOW(), NOW()),
(2, 'Caturra', NOW(), NOW()),
(3, 'Catuaí', NOW(), NOW()),
(4, 'Geisha', NOW(), NOW()),
(5, 'Typica', NOW(), NOW()),
(6, 'Otra', NOW(), NOW());

INSERT INTO empresas_extranjeras (id, nombre, pais, ciudad, contacto, correo, telefono, activa, created_at, updated_at) VALUES
(1, 'NordCoffee LLC', 'Estados Unidos', 'Miami', 'Alice Brown', 'alice@nordcoffee.com', '+1-305-555-0101', TRUE, NOW(), NOW()),
(2, 'AromaTrade GmbH', 'Alemania', 'Hamburgo', 'Hans Keller', 'hans@aromatrade.de', '+49-40-555-0202', TRUE, NOW(), NOW());

INSERT INTO bonos_especialidad_config (id, puntaje_min, puntaje_max, bono_quintal, temporada_inicio, temporada_fin, created_at, updated_at) VALUES
(1, 80.00, 100.00, 12.50, DATE '2025-12-01', DATE '2026-05-31', NOW(), NOW());

-- ============================================================================
-- ESTRUCTURA ORGANIZACIONAL
-- ============================================================================

INSERT INTO cooperativas (id, nombre, municipio_id, direccion, telefono, correo, activa, created_at, updated_at) VALUES
(1, 'Cooperativa Centro', 1, 'Zona 1, Huehuetenango', '502-1000', 'centro@ofi.gt', TRUE, NOW(), NOW()),
(2, 'Cooperativa Norte', 2, 'Chiantla Centro', '502-2000', 'norte@ofi.gt', TRUE, NOW(), NOW()),
(3, 'Cooperativa Sur', 3, 'Cuilco Centro', '502-3000', 'sur@ofi.gt', TRUE, NOW(), NOW());

INSERT INTO bodegas (id, codigo, nombre, cooperativa_id, es_central, capacidad_qq, bodeguero_id, created_at, updated_at) VALUES
(1, 'BOD-01', 'Bodega Centro 1', 1, FALSE, 5000.00, NULL, NOW(), NOW()),
(2, 'BOD-02', 'Bodega Norte', 2, FALSE, 4200.00, NULL, NOW(), NOW()),
(3, 'BOD-03', 'Bodega Sur', 3, FALSE, 3900.00, NULL, NOW(), NOW()),
(4, 'BOD-CENTRAL', 'Bodega Central Huehuetenango', 1, TRUE, 12000.00, NULL, NOW(), NOW());

-- ============================================================================
-- PERSONAS
-- ============================================================================

INSERT INTO empleados (
    id, codigo, nombre, apellido, dpi, nit, telefono, direccion, fecha_ingreso,
    salario_base, rol_id, cooperativa_id, num_colegiado, tipo_licencia, num_licencia,
    estado, created_at, updated_at
) VALUES
(1,  'EMP-001', 'Juan',    'Perez',   '100000000001', 'NIT-001', '55500001', 'Huehuetenango', DATE '2025-01-10', 12000.00, 1, 1, NULL, NULL, NULL, 'activo', NOW(), NOW()),
(2,  'EMP-002', 'Maria',   'Lopez',   '100000000002', 'NIT-002', '55500002', 'Huehuetenango', DATE '2025-01-11',  8500.00, 2, 1, NULL, NULL, NULL, 'activo', NOW(), NOW()),
(3,  'EMP-003', 'Carlos',  'Ruiz',    '100000000003', 'NIT-003', '55500003', 'Chiantla',      DATE '2025-01-12',  9000.00, 3, 1, 'AGRO-1001', NULL, NULL, 'activo', NOW(), NOW()),
(4,  'EMP-004', 'Ana',     'Diaz',    '100000000004', 'NIT-004', '55500004', 'Chiantla',      DATE '2025-01-12',  9000.00, 3, 2, 'AGRO-1002', NULL, NULL, 'activo', NOW(), NOW()),
(5,  'EMP-005', 'Luis',    'Gomez',   '100000000005', 'NIT-005', '55500005', 'Huehuetenango', DATE '2025-01-13',  7000.00, 4, 1, NULL, NULL, NULL, 'activo', NOW(), NOW()),
(6,  'EMP-006', 'Pedro',   'Mendez',  '100000000006', 'NIT-006', '55500006', 'Huehuetenango', DATE '2025-01-14',  6500.00, 5, 1, NULL, NULL, NULL, 'activo', NOW(), NOW()),
(7,  'EMP-007', 'Jorge',   'Cruz',    '100000000007', 'NIT-007', '55500007', 'Huehuetenango', DATE '2025-01-15',  7200.00, 6, 1, NULL, 'B', 'LIC-7001', 'activo', NOW(), NOW()),
(8,  'EMP-008', 'Sofia',   'Hernandez','100000000008', 'NIT-008', '55500008', 'Huehuetenango', DATE '2025-01-16',  4500.00, 7, 1, NULL, NULL, NULL, 'activo', NOW(), NOW()),
(9,  'EMP-009', 'Elena',   'Torres',  '100000000009', 'NIT-009', '55500009', 'Chiantla',      DATE '2025-01-17',  8500.00, 2, 2, NULL, NULL, NULL, 'activo', NOW(), NOW()),
(10, 'EMP-010', 'Ramon',   'Molina',  '100000000010', 'NIT-010', '55500010', 'Chiantla',      DATE '2025-01-18',  6600.00, 5, 2, NULL, NULL, NULL, 'activo', NOW(), NOW()),
(11, 'EMP-011', 'Lucia',   'Vasquez', '100000000011', 'NIT-011', '55500011', 'Chiantla',      DATE '2025-01-19',  7300.00, 6, 2, NULL, 'C', 'LIC-7002', 'activo', NOW(), NOW()),
(12, 'EMP-012', 'Marta',   'Soto',    '100000000012', 'NIT-012', '55500012', 'Chiantla',      DATE '2025-01-20',  4400.00, 7, 2, NULL, NULL, NULL, 'activo', NOW(), NOW()),
(13, 'EMP-013', 'Oscar',   'Velasquez','100000000013', 'NIT-013', '55500013', 'Cuilco',        DATE '2025-01-21',  9000.00, 3, 3, 'AGRO-1003', NULL, NULL, 'activo', NOW(), NOW()),
(14, 'EMP-014', 'Raul',    'Paz',     '100000000014', 'NIT-014', '55500014', 'Cuilco',        DATE '2025-01-22',  6500.00, 5, 3, NULL, NULL, NULL, 'activo', NOW(), NOW()),
(15, 'EMP-015', 'Julia',   'Reyes',   '100000000015', 'NIT-015', '55500015', 'Cuilco',        DATE '2025-01-23',  8000.00, 8, 3, NULL, NULL, NULL, 'activo', NOW(), NOW());

-- crear un insert
INSERT INTO empleados (
    codigo, nombre, apellido, dpi, nit, telefono, direccion,
     fecha_ingreso,    salario_base, rol_id, cooperativa_id,
      num_colegiado, tipo_licencia, num_licencia,
    estado, created_at, updated_at
) VALUES
('EMP-016', 'Wilson', 'Chayan', '100000000016', 'NIT-016',
 '55500016', 'Cuilco', DATE '2025-01-24', 7500.00, 1, 3,
  NULL, NULL, NULL, 'inactivo', NOW(), NOW());
 
 -- crear un insert debe tronar por que ya hay un gerente general activo
INSERT INTO empleados (
    codigo, nombre, apellido, dpi, nit, telefono, direccion,
     fecha_ingreso,    salario_base, rol_id, cooperativa_id,
      num_colegiado, tipo_licencia, num_licencia,
    estado, created_at, updated_at
) VALUES
('EMP-017', 'Jon', 'acc', '100000000016', 'NIT-016',
 '55500016', 'Cuilco', DATE '2025-01-24', 7500.00, 1, 3,
  NULL, NULL, NULL, 'inactivo', NOW(), NOW());
 




UPDATE bodegas SET bodeguero_id = 6 WHERE id = 1;
UPDATE bodegas SET bodeguero_id = 10 WHERE id = 2;
UPDATE bodegas SET bodeguero_id = 14 WHERE id = 3;
UPDATE bodegas SET bodeguero_id = 6 WHERE id = 4;

INSERT INTO productores (
    id, nombre, apellido, dpi, nit, telefono, municipio_id, aldea,
    fecha_registro, es_socio, created_at, updated_at
) VALUES
(1,  'Socio01',   'Apellido01', '100000000101', 'NIT-101', '55510001', 1, 'Aldea 1',  DATE '2025-11-01', TRUE,  NOW(), NOW()),
(2,  'Socio02',   'Apellido02', '100000000102', 'NIT-102', '55510002', 2, 'Aldea 2',  DATE '2025-11-02', TRUE,  NOW(), NOW()),
(3,  'Socio03',   'Apellido03', '100000000103', 'NIT-103', '55510003', 3, 'Aldea 3',  DATE '2025-11-03', TRUE,  NOW(), NOW()),
(4,  'Socio04',   'Apellido04', '100000000104', 'NIT-104', '55510004', 4, 'Aldea 4',  DATE '2025-11-04', TRUE,  NOW(), NOW()),
(5,  'Socio05',   'Apellido05', '100000000105', 'NIT-105', '55510005', 1, 'Aldea 5',  DATE '2025-11-05', TRUE,  NOW(), NOW()),
(6,  'Socio06',   'Apellido06', '100000000106', 'NIT-106', '55510006', 2, 'Aldea 6',  DATE '2025-11-06', TRUE,  NOW(), NOW()),
(7,  'Socio07',   'Apellido07', '100000000107', 'NIT-107', '55510007', 3, 'Aldea 7',  DATE '2025-11-07', TRUE,  NOW(), NOW()),
(8,  'Socio08',   'Apellido08', '100000000108', 'NIT-108', '55510008', 4, 'Aldea 8',  DATE '2025-11-08', TRUE,  NOW(), NOW()),
(9,  'Socio09',   'Apellido09', '100000000109', 'NIT-109', '55510009', 1, 'Aldea 9',  DATE '2025-11-09', TRUE,  NOW(), NOW()),
(10, 'Socio10',   'Apellido10', '100000000110', 'NIT-110', '55510010', 2, 'Aldea 10', DATE '2025-11-10', TRUE,  NOW(), NOW()),
(11, 'Socio11',   'Apellido11', '100000000111', 'NIT-111', '55510011', 3, 'Aldea 11', DATE '2025-11-11', TRUE,  NOW(), NOW()),
(12, 'Socio12',   'Apellido12', '100000000112', 'NIT-112', '55510012', 4, 'Aldea 12', DATE '2025-11-12', TRUE,  NOW(), NOW()),
(13, 'Socio13',   'Apellido13', '100000000113', 'NIT-113', '55510013', 1, 'Aldea 13', DATE '2025-11-13', TRUE,  NOW(), NOW()),
(14, 'Socio14',   'Apellido14', '100000000114', 'NIT-114', '55510014', 2, 'Aldea 14', DATE '2025-11-14', TRUE,  NOW(), NOW()),
(15, 'Socio15',   'Apellido15', '100000000115', 'NIT-115', '55510015', 3, 'Aldea 15', DATE '2025-11-15', TRUE,  NOW(), NOW()),
(16, 'Externo16', 'Apellido16', '100000000116', 'NIT-116', '55510016', 4, 'Aldea 16', DATE '2025-11-16', FALSE, NOW(), NOW()),
(17, 'Externo17', 'Apellido17', '100000000117', 'NIT-117', '55510017', 1, 'Aldea 17', DATE '2025-11-17', FALSE, NOW(), NOW()),
(18, 'Externo18', 'Apellido18', '100000000118', 'NIT-118', '55510018', 2, 'Aldea 18', DATE '2025-11-18', FALSE, NOW(), NOW()),
(19, 'Externo19', 'Apellido19', '100000000119', 'NIT-119', '55510019', 3, 'Aldea 19', DATE '2025-11-19', FALSE, NOW(), NOW()),
(20, 'Externo20', 'Apellido20', '100000000120', 'NIT-120', '55510020', 4, 'Aldea 20', DATE '2025-11-20', FALSE, NOW(), NOW());

INSERT INTO socios (
    id, productor_id, cooperativa_id, fecha_ingreso_socio, tipo_asociacion,
    estado_membresia, created_at, updated_at
) VALUES
(1, 1, 1, DATE '2025-12-01', 'A', 'activo', NOW(), NOW()),
(2, 2, 1, DATE '2025-12-02', 'B', 'activo', NOW(), NOW()),
(3, 3, 1, DATE '2025-12-03', 'C', 'activo', NOW(), NOW()),
(4, 4, 2, DATE '2025-12-04', 'A', 'activo', NOW(), NOW()),
(5, 5, 2, DATE '2025-12-05', 'B', 'activo', NOW(), NOW()),
(6, 6, 2, DATE '2025-12-06', 'C', 'activo', NOW(), NOW()),
(7, 7, 2, DATE '2025-12-07', 'A', 'activo', NOW(), NOW()),
(8, 8, 2, DATE '2025-12-08', 'B', 'activo', NOW(), NOW()),
(9, 9, 3, DATE '2025-12-09', 'C', 'activo', NOW(), NOW()),
(10, 10, 3, DATE '2025-12-10', 'A', 'activo', NOW(), NOW()),
(11, 11, 3, DATE '2025-12-11', 'B', 'activo', NOW(), NOW()),
(12, 12, 3, DATE '2025-12-12', 'C', 'activo', NOW(), NOW()),
(13, 13, 1, DATE '2025-12-13', 'A', 'activo', NOW(), NOW()),
(14, 14, 1, DATE '2025-12-14', 'B', 'activo', NOW(), NOW()),
(15, 15, 1, DATE '2025-12-15', 'C', 'activo', NOW(), NOW());

-- ============================================================================
-- TERRENOS, ESQUINEROS Y EVALUACIONES
-- ============================================================================

INSERT INTO terrenos (
    id, codigo, nombre, productor_id, municipio_id, aldea,
    altitud_msnm, area_estimada_cuerdas, area_calculada_cuerdas,
    created_at, updated_at
) VALUES
(1,  'TER-01',  'Parcela 01',  1,  1, 'Aldea 1',  1500.00, 2.50, 2.50, NOW(), NOW()),
(2,  'TER-02',  'Parcela 02',  2,  2, 'Aldea 2',  1510.00, 2.70, 2.70, NOW(), NOW()),
(3,  'TER-03',  'Parcela 03',  3,  3, 'Aldea 3',  1520.00, 2.90, 2.90, NOW(), NOW()),
(4,  'TER-04',  'Parcela 04',  4,  4, 'Aldea 4',  1530.00, 3.10, 3.10, NOW(), NOW()),
(5,  'TER-05',  'Parcela 05',  5,  1, 'Aldea 5',  1540.00, 3.30, 3.30, NOW(), NOW()),
(6,  'TER-06',  'Parcela 06',  6,  2, 'Aldea 6',  1550.00, 3.00, 3.00, NOW(), NOW()),
(7,  'TER-07',  'Parcela 07',  7,  3, 'Aldea 7',  1560.00, 2.80, 2.80, NOW(), NOW()),
(8,  'TER-08',  'Parcela 08',  8,  4, 'Aldea 8',  1570.00, 2.60, 2.60, NOW(), NOW()),
(9,  'TER-09',  'Parcela 09',  9,  1, 'Aldea 9',  1580.00, 2.40, 2.40, NOW(), NOW()),
(10, 'TER-10',  'Parcela 10', 10, 2, 'Aldea 10', 1590.00, 2.20, 2.20, NOW(), NOW()),
(11, 'TER-11',  'Parcela 11', 11, 3, 'Aldea 11', 1600.00, 2.10, 2.10, NOW(), NOW()),
(12, 'TER-12',  'Parcela 12', 12, 4, 'Aldea 12', 1610.00, 2.05, 2.05, NOW(), NOW()),
(13, 'TER-13',  'Parcela 13', 13, 1, 'Aldea 13', 1620.00, 2.00, 2.00, NOW(), NOW()),
(14, 'TER-14',  'Parcela 14', 14, 2, 'Aldea 14', 1630.00, 1.95, 1.95, NOW(), NOW()),
(15, 'TER-15',  'Parcela 15', 15, 3, 'Aldea 15', 1640.00, 1.90, 1.90, NOW(), NOW()),
(16, 'TER-16',  'Parcela 16', 16, 4, 'Aldea 16', 1650.00, 2.75, 2.75, NOW(), NOW()),
(17, 'TER-17',  'Parcela 17', 17, 1, 'Aldea 17', 1660.00, 2.85, 2.85, NOW(), NOW()),
(18, 'TER-18',  'Parcela 18', 18, 2, 'Aldea 18', 1670.00, 2.95, 2.95, NOW(), NOW()),
(19, 'TER-19',  'Parcela 19', 19, 3, 'Aldea 19', 1680.00, 3.05, 3.05, NOW(), NOW()),
(20, 'TER-20',  'Parcela 20', 20, 4, 'Aldea 20', 1690.00, 3.15, 3.15, NOW(), NOW());

INSERT INTO esquineros_terreno (id, terreno_id, numero_orden, coord_x, coord_y, created_at, updated_at)
SELECT
    ((t - 1) * 3) + o AS id,
    t AS terreno_id,
    o AS numero_orden,
    500000.00000000 + (t * 10) + o AS coord_x,
    1700000.00000000 + (t * 8) + o AS coord_y,
    NOW(), NOW()
FROM generate_series(1, 20) AS t
CROSS JOIN generate_series(1, 3) AS o
ORDER BY t, o;

INSERT INTO evaluaciones_tecnicas (
    id, terreno_id, tecnico_id, supervisor_id, fecha_evaluacion,
    plantas_por_cuerda, edad_cafetal_anios, variedad_id,
    observaciones_suelo, porcentaje_pendiente, puntuacion_tecnica,
    estado, comentario_supervisor, fecha_decision, foto_url,
    created_at, updated_at
)
SELECT
    gs AS id,
    gs AS terreno_id,
    CASE WHEN gs % 3 = 1 THEN 3 WHEN gs % 3 = 2 THEN 4 ELSE 13 END AS tecnico_id,
    CASE WHEN gs % 2 = 0 THEN 9 ELSE 2 END AS supervisor_id,
    DATE '2026-01-05' + ((gs - 1) * 2) AS fecha_evaluacion,
    120 + (gs * 2) AS plantas_por_cuerda,
    3 + (gs % 4) AS edad_cafetal_anios,
    ((gs - 1) % 6) + 1 AS variedad_id,
    'Suelo franco y buen drenaje' AS observaciones_suelo,
    10.00 + (gs % 15) AS porcentaje_pendiente,
    CASE
        WHEN gs IN (14, 15) THEN 85.00 + (gs % 5)
        WHEN gs % 4 = 0 THEN 82.00 + (gs % 4)
        WHEN gs % 4 = 1 THEN 74.00 + (gs % 4)
        ELSE 58.00 + (gs % 7)
    END AS puntuacion_tecnica,
    (CASE
        WHEN gs IN (14, 15) THEN 'aprobada'
        WHEN gs % 4 = 0 THEN 'aprobada'
        WHEN gs % 4 = 1 THEN 'pendiente'
        ELSE 'rechazada'
    END)::estado_evaluacion_enum AS estado,
    CASE
        WHEN gs IN (14, 15) OR gs % 4 = 0 THEN 'Evaluacion aprobada'
        WHEN gs % 4 = 1 THEN 'En revision'
        ELSE 'Rechazada por calidad del terreno'
    END AS comentario_supervisor,
    CASE
        WHEN gs IN (14, 15) OR gs % 4 = 0 THEN DATE '2026-02-15' + gs
        ELSE NULL
    END AS fecha_decision,
    CONCAT('https://img.ofi.gt/evaluaciones/', gs, '.jpg') AS foto_url,
    NOW(), NOW()
FROM generate_series(1, 20) AS gs;

-- ============================================================================
-- VISITAS TECNICAS
-- ============================================================================

INSERT INTO visitas_tecnicas (
    id, gerente_id, tecnico_id, fecha_programada, fecha_real_ejecucion,
    estado, observaciones_generales, created_at, updated_at
) VALUES
(1, 1, 3, DATE '2026-03-20', DATE '2026-03-20', 'completada', 'Visita completada', NOW(), NOW()),
(2, 1, 4, DATE '2026-04-10', DATE '2026-04-11', 'completada', 'Visita completada', NOW(), NOW()),
(3, 1, 13, DATE '2026-05-05', NULL, 'programada', 'Visita agendada', NOW(), NOW());

INSERT INTO visita_terrenos (
    id, visita_id, terreno_id, tipo_aplicacion, producto, dosis_recomendada,
    instrucciones, hallazgos, actividades_realizadas, created_at, updated_at
) VALUES
(1, 1, 14, 'fertilizacion', 'Fertilizante NPK', '2 qq/ha', 'Aplicar en dos pasadas', 'Buen estado', 'Aplicacion realizada', NOW(), NOW()),
(2, 1, 15, 'control_plagas', 'Insecticida biológico', '1.5 L/ha', 'Aplicar en horas frescas', 'Sin plagas severas', 'Aplicacion realizada', NOW(), NOW()),
(3, 2, 1, 'poda', 'Herramienta manual', 'N/A', 'Poda sanitaria', 'Ramas secas', 'Poda ejecutada', NOW(), NOW()),
(4, 2, 2, 'riego', 'Agua', 'N/A', 'Riego de apoyo', 'Humedad baja', 'Riego ejecutado', NOW(), NOW()),
(5, 2, 3, 'muestreo_suelo', 'Kit de analisis', 'N/A', 'Tomar muestra compuesta', 'Muestra tomada', 'Muestreo realizado', NOW(), NOW()),
(6, 3, 16, 'fertilizacion', 'Fertilizante foliar', '1 qq/ha', 'Programada', NULL, NULL, NOW(), NOW());

-- ============================================================================
-- PRECIOS DE CAFÉ Y CAMBIOS PARA LOGS
-- ============================================================================

INSERT INTO precios_cafe (id, tipo_cafe_id, precio_quintal, fecha_vigencia, fecha_fin, created_at, updated_at) VALUES
(1, 1, 110.00, DATE '2025-12-01', DATE '2026-01-31', NOW(), NOW()),
(2, 1, 115.00, DATE '2026-02-01', DATE '2026-03-31', NOW(), NOW()),
(3, 1, 118.00, DATE '2026-04-01', NULL, NOW(), NOW()),
(4, 2,  85.00, DATE '2025-12-01', DATE '2026-01-31', NOW(), NOW()),
(5, 2,  88.00, DATE '2026-02-01', DATE '2026-03-31', NOW(), NOW()),
(6, 2,  91.00, DATE '2026-04-01', NULL, NOW(), NOW()),
(7, 3,  78.00, DATE '2025-12-01', DATE '2026-01-31', NOW(), NOW()),
(8, 3,  81.00, DATE '2026-02-01', DATE '2026-03-31', NOW(), NOW()),
(9, 3,  84.00, DATE '2026-04-01', NULL, NOW(), NOW());

UPDATE precios_cafe SET precio_quintal = 117.00 WHERE id = 2;
UPDATE precios_cafe SET precio_quintal = 121.00 WHERE id = 3;
UPDATE precios_cafe SET precio_quintal = 89.00  WHERE id = 5;
UPDATE precios_cafe SET precio_quintal = 93.00  WHERE id = 6;
UPDATE precios_cafe SET precio_quintal = 83.00  WHERE id = 8;
UPDATE precios_cafe SET precio_quintal = 87.00  WHERE id = 9;

-- ============================================================================
-- ASSETS
-- ============================================================================

INSERT INTO activos (
    id, codigo, descripcion, categoria, fecha_adquisicion, valor_compra,
    estado, cooperativa_id, responsable_id, observaciones, created_at, updated_at
) VALUES
(1, 'ACT-001', 'Camion Mitsubishi', 'vehiculo', DATE '2024-01-10', 180000.00, 'en_uso', 1, 7, 'Vehiculo de traslado', NOW(), NOW()),
(2, 'ACT-002', 'Pick-up Toyota', 'vehiculo', DATE '2024-02-15', 150000.00, 'en_uso', 2, 11, 'Vehiculo de exportacion', NOW(), NOW()),
(3, 'ACT-003', 'Camion Freightliner', 'vehiculo', DATE '2024-03-20', 240000.00, 'en_uso', 3, 11, 'Vehiculo principal', NOW(), NOW()),
(4, 'ACT-004', 'Trilladora', 'maquinaria', DATE '2023-07-01', 85000.00, 'en_uso', 1, 6, 'Equipo de beneficiado', NOW(), NOW()),
(5, 'ACT-005', 'Montacargas', 'herramienta', DATE '2023-08-01', 45000.00, 'en_reparacion', 1, 6, 'Pendiente mantenimiento', NOW(), NOW());

-- ============================================================================
-- RECEPCION Y COMPRA DE CAFE
-- ============================================================================

INSERT INTO recibos (
    id, numero, bodega_id, productor_id, bodeguero_id, supervisor_id, tipo_cafe_id,
    peso_bruto_qq, peso_neto_qq, fecha_recibo, hora_recibo, created_at, updated_at
)
WITH src AS (
    SELECT
        gs,
        (ARRAY[1,2,3,4,5,6,7,8,9,10,11,12,13,16,17,18,19,20])[((gs - 1) % 18) + 1] AS productor_id,
        CASE WHEN gs % 4 = 1 THEN 1 WHEN gs % 4 = 2 THEN 2 WHEN gs % 4 = 3 THEN 3 ELSE 4 END AS bodega_id,
        CASE WHEN gs % 3 = 1 THEN 1 WHEN gs % 3 = 2 THEN 2 ELSE 3 END AS tipo_cafe_id,
        DATE '2025-12-01' + ((gs - 1) * 4) AS fecha_recibo,
        10 + (gs % 6) AS peso_bruto_qq,
        9.50 + (gs % 6) AS peso_neto_qq,
        CASE WHEN gs % 4 IN (1, 3) THEN 6 WHEN gs % 4 = 2 THEN 10 ELSE 14 END AS bodeguero_id,
        CASE WHEN gs % 2 = 0 THEN 9 ELSE 2 END AS supervisor_id
    FROM generate_series(1, 30) AS gs
)
SELECT
    gs,
    CONCAT('REC-', LPAD(gs::TEXT, 3, '0')),
    bodega_id,
    productor_id,
    bodeguero_id,
    supervisor_id,
    tipo_cafe_id,
    peso_bruto_qq,
    peso_neto_qq,
    fecha_recibo,
    TIME '08:30',
    NOW(), NOW()
FROM src;

INSERT INTO control_calidad (
    id, recibo_id, responsable_id, porcentaje_humedad, rendimiento_estimado,
    defectos, puntaje_taza, es_especialidad, fecha_evaluacion, created_at, updated_at
)
SELECT
    gs,
    gs,
    CASE WHEN gs % 3 = 1 THEN 3 WHEN gs % 3 = 2 THEN 4 ELSE 13 END,
    10.00 + (gs % 8),
    72.00 + (gs % 12),
    CONCAT('Defectos observados lote ', gs),
    CASE
        WHEN gs IN (3, 6, 9, 12, 15, 18, 21, 24, 27, 30) THEN 82.00 + (gs % 4)
        ELSE 68.00 + (gs % 9)
    END,
    CASE
        WHEN gs IN (3, 6, 9, 12, 15, 18, 21, 24, 27, 30) THEN TRUE
        ELSE FALSE
    END,
    DATE '2025-12-01' + ((gs - 1) * 4),
    NOW(), NOW()
FROM generate_series(1, 30) AS gs;

INSERT INTO facturas_compra (
    id, numero, recibo_id, contador_id, fecha_factura, quintales_netos,
    precio_unitario, monto_total, anticipo, saldo_pagar, forma_pago,
    banco, num_cheque, fecha_cheque, estado, created_at, updated_at
)
SELECT
    r.id,
    CONCAT('FAC-', LPAD(r.id::TEXT, 3, '0')),
    r.id,
    5,
    r.fecha_recibo,
    COALESCE(r.peso_neto_qq, r.peso_bruto_qq),
    fn_precio_compra(r.productor_id, r.tipo_cafe_id, r.fecha_recibo),
    ROUND(COALESCE(r.peso_neto_qq, r.peso_bruto_qq) * fn_precio_compra(r.productor_id, r.tipo_cafe_id, r.fecha_recibo), 2),
    CASE WHEN r.id % 7 = 0 THEN 25.00 ELSE 0.00 END,
    ROUND(
        (COALESCE(r.peso_neto_qq, r.peso_bruto_qq) * fn_precio_compra(r.productor_id, r.tipo_cafe_id, r.fecha_recibo))
        - CASE WHEN r.id % 7 = 0 THEN 25.00 ELSE 0.00 END,
        2
    ),
    (CASE WHEN r.id % 3 = 0 THEN 'cheque' ELSE 'efectivo' END)::forma_pago_enum,
    CASE WHEN r.id % 3 = 0 THEN 'Banco del Cafe' ELSE NULL END,
    CASE WHEN r.id % 3 = 0 THEN CONCAT('CH-', LPAD(r.id::TEXT, 4, '0')) ELSE NULL END,
    CASE WHEN r.id % 3 = 0 THEN r.fecha_recibo + 2 ELSE NULL END,
    'pendiente', NOW(), NOW()
FROM recibos r;

-- Inventario adicional para que la vista de bodegas tenga varias clasificaciones.
INSERT INTO inventario_cafe (
    bodega_id, tipo_cafe_id, clasificacion_id, cantidad_qq,
    ultima_actualizacion, created_at, updated_at
) VALUES
(4, 1, 1, 120.00, NOW(), NOW(), NOW()),
(4, 2, 2, 95.00, NOW(), NOW(), NOW()),
(4, 3, 3, 80.00, NOW(), NOW(), NOW()),
(1, 1, 1, 40.00, NOW(), NOW(), NOW()),
(2, 2, 2, 30.00, NOW(), NOW(), NOW()),
(3, 3, 3, 20.00, NOW(), NOW(), NOW())
ON CONFLICT (bodega_id, tipo_cafe_id, clasificacion_id)
DO UPDATE SET
    cantidad_qq = EXCLUDED.cantidad_qq,
    ultima_actualizacion = NOW(),
    updated_at = NOW();

-- ============================================================================
-- PROCESAMIENTO Y CLASIFICACION
-- ============================================================================

INSERT INTO lotes_procesamiento (id, codigo, recibo_id, created_at, updated_at) VALUES
(1, 'LOT-001', 1, NOW(), NOW()),
(2, 'LOT-002', 2, NOW(), NOW()),
(3, 'LOT-003', 3, NOW(), NOW()),
(4, 'LOT-004', 4, NOW(), NOW()),
(5, 'LOT-005', 5, NOW(), NOW()),
(6, 'LOT-006', 6, NOW(), NOW()),
(7, 'LOT-007', 7, NOW(), NOW()),
(8, 'LOT-008', 8, NOW(), NOW()),
(9, 'LOT-009', 9, NOW(), NOW()),
(10,'LOT-010', 10, NOW(), NOW());

INSERT INTO beneficiado_humedo (
    id, lote_id, operador_id, fecha, volumen_entrada_qq, merma_kg,
    observaciones, created_at, updated_at
)
SELECT
    gs,
    gs,
    CASE WHEN gs % 3 = 1 THEN 3 WHEN gs % 3 = 2 THEN 4 ELSE 13 END,
    DATE '2026-01-10' + ((gs - 1) * 3),
    10.00 + (gs % 6),
    1.20 + ((gs % 3) * 0.15),
    CONCAT('Beneficiado humedo lote ', gs),
    NOW(), NOW()
FROM generate_series(1, 10) AS gs;

INSERT INTO secado (
    id, lote_id, operador_id, metodo, temperatura_c, dias_empleados,
    humedad_final_pct, fecha_inicio, fecha_fin, created_at, updated_at
)
SELECT
    gs,
    gs,
    CASE WHEN gs % 2 = 0 THEN 7 ELSE 11 END,
    (CASE WHEN gs % 2 = 0 THEN 'patio' ELSE 'maquina' END)::metodo_secado_enum,
    35.00 + (gs % 5),
    4 + (gs % 4),
    11.00 + (gs % 3),
    DATE '2026-01-15' + ((gs - 1) * 3),
    DATE '2026-01-18' + ((gs - 1) * 3),
    NOW(), NOW()
FROM generate_series(1, 10) AS gs;

INSERT INTO beneficiado_seco (
    id, lote_id, operador_id, fecha, qq_pergamino_entrada, qq_oro_resultado,
    porcentaje_rendimiento, observaciones, created_at, updated_at
)
SELECT
    gs,
    gs,
    CASE WHEN gs % 3 = 1 THEN 3 WHEN gs % 3 = 2 THEN 4 ELSE 13 END,
    DATE '2026-02-10' + ((gs - 1) * 3),
    8.50 + (gs % 5),
    6.50 + (gs % 4),
    74.00 + (gs % 10),
    CONCAT('Beneficiado seco lote ', gs),
    NOW(), NOW()
FROM generate_series(1, 10) AS gs;

INSERT INTO clasificaciones_lote (
    id, lote_id, clasificacion_id, cantidad_qq, fecha_clasificacion, created_at, updated_at
)
SELECT
    gs,
    gs,
    ((gs - 1) % 7) + 1,
    2.00 + (gs % 4),
    DATE '2026-02-20' + ((gs - 1) * 2),
    NOW(), NOW()
FROM generate_series(1, 10) AS gs;

-- ============================================================================
-- CONTRATOS, DETALLES, TRASLADOS Y EXPORTACIONES
-- ============================================================================

INSERT INTO contratos_exportacion (
    id, numero, empresa_id, fecha_firma, fecha_entrega_est, qq_totales_pactados,
    precio_usd_quintal, estado, observaciones, created_at, updated_at
) VALUES
(1, 'CON-001', 1, DATE '2026-03-15', DATE '2026-05-20', 100.00, 150.00, 'vigente', 'Contrato con entrega unica', NOW(), NOW()),
(2, 'CON-002', 2, DATE '2026-03-20', DATE '2026-05-25', 150.00, 152.00, 'vigente', 'Contrato con entregas parciales', NOW(), NOW());

INSERT INTO contrato_detalle (
    id, contrato_id, tipo_cafe_id, clasificacion_id, cantidad_qq, created_at, updated_at
) VALUES
(1, 1, 1, 1, 60.00, NOW(), NOW()),
(2, 1, 2, 2, 40.00, NOW(), NOW()),
(3, 2, 1, 1, 90.00, NOW(), NOW()),
(4, 2, 3, 3, 60.00, NOW(), NOW());

INSERT INTO traslados (
    id, numero, bodega_origen_id, bodega_destino_id, clasificacion_id, cantidad_qq,
    transportista_id, vehiculo_id, bodeguero_despacha_id, bodeguero_recibe_id,
    fecha_salida, fecha_llegada, nota_contable, estado, created_at, updated_at
) VALUES
(1, 'TRA-001', 1, 4, 1, 30.00, 7, 1, 6, 6, TIMESTAMP '2026-03-01 08:00:00', TIMESTAMP '2026-03-01 15:00:00', 'NC-001', 'recibido', NOW(), NOW()),
(2, 'TRA-002', 2, 4, 2, 25.00, 11, 2, 10, 6, TIMESTAMP '2026-03-10 09:00:00', TIMESTAMP '2026-03-10 16:00:00', 'NC-002', 'recibido', NOW(), NOW()),
(3, 'TRA-003', 3, 4, 3, 20.00, 11, 3, 14, 6, TIMESTAMP '2026-04-05 07:30:00', TIMESTAMP '2026-04-05 14:30:00', 'NC-003', 'recibido', NOW(), NOW());

INSERT INTO exportaciones (
    id, numero, contrato_id, bodega_origen_id, transportista_id, vehiculo_id,
    autorizador_id, fecha_despacho, quintales_exportados, num_contenedor,
    puerto_salida, created_at, updated_at
) VALUES
(1, 'EXP-001', 1, 4, 7, 1, 1, DATE '2026-04-15', 100.00, 'CONT-001', 'Puerto Quetzal', NOW(), NOW()),
(2, 'EXP-002', 2, 4, 11, 2, 1, DATE '2026-04-20', 30.00, 'CONT-002', 'Puerto Quetzal', NOW(), NOW()),
(3, 'EXP-003', 2, 4, 11, 2, 1, DATE '2026-05-01', 40.00, 'CONT-003', 'Puerto Santo Tomas', NOW(), NOW());

-- Ajustes manuales para compatibilidad de inventario con traslados/exportaciones de la semilla.
UPDATE inventario_cafe
   SET cantidad_qq = cantidad_qq - 30.00,
       ultima_actualizacion = NOW(),
       updated_at = NOW()
 WHERE bodega_id = 1 AND tipo_cafe_id = 1 AND clasificacion_id = 1;

UPDATE inventario_cafe
   SET cantidad_qq = cantidad_qq - 25.00,
       ultima_actualizacion = NOW(),
       updated_at = NOW()
 WHERE bodega_id = 2 AND tipo_cafe_id = 2 AND clasificacion_id = 2;

UPDATE inventario_cafe
   SET cantidad_qq = cantidad_qq - 20.00,
       ultima_actualizacion = NOW(),
       updated_at = NOW()
 WHERE bodega_id = 3 AND tipo_cafe_id = 3 AND clasificacion_id = 3;

UPDATE inventario_cafe
   SET cantidad_qq = cantidad_qq - 100.00,
       ultima_actualizacion = NOW(),
       updated_at = NOW()
 WHERE bodega_id = 4 AND tipo_cafe_id = 1 AND clasificacion_id = 1;

-- ============================================================================
-- FIN
-- ============================================================================



SELECT setval('municipios_id_seq', (SELECT MAX(id) FROM municipios));
SELECT setval('roles_id_seq', (SELECT MAX(id) FROM roles));
SELECT setval('tipos_cafe_id_seq', (SELECT MAX(id) FROM tipos_cafe));
SELECT setval('cooperativas_id_seq', (SELECT MAX(id) FROM cooperativas));
SELECT setval('empleados_id_seq', (SELECT MAX(id) FROM empleados));
SELECT setval('productores_id_seq', (SELECT MAX(id) FROM productores));
SELECT setval('socios_id_seq', (SELECT MAX(id) FROM socios));
SELECT setval('terrenos_id_seq', (SELECT MAX(id) FROM terrenos));
SELECT setval('recibos_id_seq', (SELECT MAX(id) FROM recibos));
SELECT setval('lotes_procesamiento_id_seq', (SELECT MAX(id) FROM lotes_procesamiento));







COMMIT;
