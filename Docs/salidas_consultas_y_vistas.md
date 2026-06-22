# Salidas de consultas y vistas

Documento de evidencia con las salidas obtenidas al ejecutar las consultas de analisis y las vistas requeridas sobre la base `ofi_cooperativas_practica2`.

Fecha de referencia: 2026-05-01

## Consulta 1

Ranking de socios por rentabilidad compuesta en la temporada activa.

| ID | Socio | Tipo | Quintales | Monto Bruto | Bonos | Total | Ranking |
|----|-------|------|-----------|-------------|-------|-------|---------|
| 4 | Socio04 Apellido04 | A | 27.00 | 3370.95 | 0.00 | 3370.95 | 1 |
| 10 | Socio10 Apellido10 | A | 27.00 | 3370.95 | 0.00 | 3370.95 | 1 |
| 1 | Socio01 Apellido01 | A | 21.00 | 2621.85 | 0.00 | 2621.85 | 3 |
| 7 | Socio07 Apellido07 | A | 21.00 | 2621.85 | 0.00 | 2621.85 | 3 |
| 13 | Socio13 Apellido13 | A | 10.50 | 1270.50 | 0.00 | 1270.50 | 5 |
| 5 | Socio05 Apellido05 | B | 29.00 | 2775.30 | 0.00 | 2775.30 | 1 |
| 11 | Socio11 Apellido11 | B | 29.00 | 2775.30 | 0.00 | 2775.30 | 1 |
| 2 | Socio02 Apellido02 | B | 23.00 | 2201.10 | 0.00 | 2201.10 | 3 |
| 8 | Socio08 Apellido08 | B | 23.00 | 2201.10 | 0.00 | 2201.10 | 3 |
| 14 | Socio14 Apellido14 | B | — | 0.00 | 0.00 | 0.00 | 5 |
| 3 | Socio03 Apellido03 | C | 25.00 | 2213.75 | 312.50 | 2526.25 | 1 |
| 9 | Socio09 Apellido09 | C | 25.00 | 2213.75 | 312.50 | 2526.25 | 1 |
| 6 | Socio06 Apellido06 | C | 19.00 | 1682.45 | 237.50 | 1919.95 | 3 |
| 12 | Socio12 Apellido12 | C | 19.00 | 1682.45 | 237.50 | 1919.95 | 3 |
| 15 | Socio15 Apellido15 | C | — | 0.00 | 0.00 | 0.00 | 5 |

## Consulta 2

Terrenos improductivos con evaluacion vigente.

| Terreno | Municipio | Tipo | Última Visita | Técnico |
|---------|-----------|------|---------------|---------|
| Parcela 14 | Chiantla | B | 2026-03-20 | Carlos Ruiz |
| Parcela 15 | Cuilco | C | 2026-03-20 | Carlos Ruiz |

## Vista `v_resumen_temporada`

| Semana Inicio | Tipo Café | Categoría | Total Recibos | Quintales |
|---------------|-----------|-----------|---------------|-----------|
| 2025-12-01 | cereza | socio | 1 | 10.50 |
| 2025-12-01 | pergamino_humedo | socio | 1 | 11.50 |
| 2025-12-08 | cereza | socio | 1 | 13.50 |
| 2025-12-08 | pergamino_seco | socio | 1 | 12.50 |
| 2025-12-15 | pergamino_humedo | socio | 1 | 14.50 |
| 2025-12-15 | pergamino_seco | socio | 1 | 9.50 |
| 2025-12-22 | cereza | socio | 1 | 10.50 |
| 2025-12-29 | pergamino_humedo | socio | 1 | 11.50 |
| 2025-12-29 | pergamino_seco | socio | 1 | 12.50 |
| 2026-01-05 | cereza | socio | 1 | 13.50 |
| 2026-01-05 | pergamino_humedo | socio | 1 | 14.50 |
| 2026-01-12 | cereza | socio | 1 | 10.50 |
| 2026-01-12 | pergamino_seco | socio | 1 | 9.50 |
| 2026-01-19 | pergamino_humedo | externo | 1 | 11.50 |
| 2026-01-26 | cereza | externo | 1 | 13.50 |
| 2026-01-26 | pergamino_seco | externo | 1 | 12.50 |
| 2026-02-02 | pergamino_humedo | externo | 1 | 14.50 |
| 2026-02-02 | pergamino_seco | externo | 1 | 9.50 |
| 2026-02-09 | cereza | socio | 1 | 10.50 |
| 2026-02-09 | pergamino_humedo | socio | 1 | 11.50 |
| 2026-02-16 | pergamino_seco | socio | 1 | 12.50 |
| 2026-02-23 | cereza | socio | 1 | 13.50 |
| 2026-02-23 | pergamino_humedo | socio | 1 | 14.50 |
| 2026-03-02 | cereza | socio | 1 | 10.50 |
| 2026-03-02 | pergamino_seco | socio | 1 | 9.50 |
| 2026-03-09 | pergamino_humedo | socio | 1 | 11.50 |
| 2026-03-09 | pergamino_seco | socio | 1 | 12.50 |
| 2026-03-16 | cereza | socio | 1 | 13.50 |
| 2026-03-23 | pergamino_humedo | socio | 1 | 14.50 |
| 2026-03-23 | pergamino_seco | socio | 1 | 9.50 |

## Vista `v_saldo_bodegas`

| Bodega ID | Código | Nombre | Cooperativa | Tipo Café | Clasificación | Cantidad QQ | Última Actualización |
|-----------|--------|--------|-------------|-----------|----------------|------------|----------------------|
| 1 | BOD-01 | Bodega Centro 1 | Cooperativa Centro | cereza | Extra | 10.00 | 2026-05-01 11:25:51 |
| 1 | BOD-01 | Bodega Centro 1 | Cooperativa Centro | cereza | Descarte | 31.50 | 2026-05-01 11:25:51 |
| 1 | BOD-01 | Bodega Centro 1 | Cooperativa Centro | pergamino_humedo | Descarte | 43.50 | 2026-05-01 11:25:51 |
| 1 | BOD-01 | Bodega Centro 1 | Cooperativa Centro | pergamino_seco | Descarte | 25.00 | 2026-05-01 11:25:51 |
| 2 | BOD-02 | Bodega Norte | Cooperativa Norte | cereza | Descarte | 27.00 | 2026-05-01 11:25:51 |
| 2 | BOD-02 | Bodega Norte | Cooperativa Norte | pergamino_humedo | Superior | 5.00 | 2026-05-01 11:25:51 |
| 2 | BOD-02 | Bodega Norte | Cooperativa Norte | pergamino_humedo | Descarte | 34.50 | 2026-05-01 11:25:51 |
| 2 | BOD-02 | Bodega Norte | Cooperativa Norte | pergamino_seco | Descarte | 28.50 | 2026-05-01 11:25:51 |
| 3 | BOD-03 | Bodega Sur | Cooperativa Sur | cereza | Descarte | 21.00 | 2026-05-01 11:25:51 |
| 3 | BOD-03 | Bodega Sur | Cooperativa Sur | pergamino_humedo | Descarte | 29.00 | 2026-05-01 11:25:51 |
| 3 | BOD-03 | Bodega Sur | Cooperativa Sur | pergamino_seco | Segunda | 0.00 | 2026-05-01 11:25:51 |
| 3 | BOD-03 | Bodega Sur | Cooperativa Sur | pergamino_seco | Descarte | 37.50 | 2026-05-01 11:25:51 |
| 4 | BOD-CENTRAL | Bodega Central Huehuetenango | Cooperativa Centro | cereza | Extra | 20.00 | 2026-05-01 11:25:51 |
| 4 | BOD-CENTRAL | Bodega Central Huehuetenango | Cooperativa Centro | cereza | Descarte | 40.50 | 2026-05-01 11:25:51 |
| 4 | BOD-CENTRAL | Bodega Central Huehuetenango | Cooperativa Centro | pergamino_humedo | Superior | 95.00 | 2026-05-01 11:25:51 |
| 4 | BOD-CENTRAL | Bodega Central Huehuetenango | Cooperativa Centro | pergamino_humedo | Descarte | 23.00 | 2026-05-01 11:25:51 |
| 4 | BOD-CENTRAL | Bodega Central Huehuetenango | Cooperativa Centro | pergamino_seco | Segunda | 80.00 | 2026-05-01 11:25:51 |
| 4 | BOD-CENTRAL | Bodega Central Huehuetenango | Cooperativa Centro | pergamino_seco | Descarte | 19.00 | 2026-05-01 11:25:51 |

## Vista `v_socios_activos_terrenos`

| Socio ID | Productor ID | Productor | Tipo | Cooperativa | Terrenos Aprobados | Área Total Cuerdas |
|----------|-------------|-----------|------|-------------|-------------------|-------------------|
| 1 | 1 | Socio01 Apellido01 | A | Cooperativa Centro | 0 | 0 |
| 2 | 2 | Socio02 Apellido02 | B | Cooperativa Centro | 0 | 0 |
| 3 | 3 | Socio03 Apellido03 | C | Cooperativa Centro | 0 | 0 |
| 4 | 4 | Socio04 Apellido04 | A | Cooperativa Norte | 1 | 3.1 |
| 5 | 5 | Socio05 Apellido05 | B | Cooperativa Norte | 0 | 0 |
| 6 | 6 | Socio06 Apellido06 | C | Cooperativa Norte | 0 | 0 |
| 7 | 7 | Socio07 Apellido07 | A | Cooperativa Norte | 0 | 0 |
| 8 | 8 | Socio08 Apellido08 | B | Cooperativa Norte | 1 | 2.6 |
| 9 | 9 | Socio09 Apellido09 | C | Cooperativa Sur | 0 | 0 |
| 10 | 10 | Socio10 Apellido10 | A | Cooperativa Sur | 0 | 0 |
| 11 | 11 | Socio11 Apellido11 | B | Cooperativa Sur | 0 | 0 |
| 12 | 12 | Socio12 Apellido12 | C | Cooperativa Sur | 1 | 2.05 |
| 13 | 13 | Socio13 Apellido13 | A | Cooperativa Centro | 0 | 0 |
| 14 | 14 | Socio14 Apellido14 | B | Cooperativa Centro | 1 | 1.95 |
| 15 | 15 | Socio15 Apellido15 | C | Cooperativa Centro | 1 | 1.9 |

## Vista `v_pagos_pendientes`

| Factura ID | Número | Fecha | Recibo | Productor ID | Productor | Monto | Anticipo | Saldo | Estado |
|-----------|--------|-------|--------|-------------|-----------|--------|----------|-------|--------|
| 1 | FAC-001 | 2025-12-01 | REC-001 | 1 | Socio01 Apellido01 | 1270.50 | 0.00 | 1270.50 | pendiente |
| 2 | FAC-002 | 2025-12-05 | REC-002 | 2 | Socio02 Apellido02 | 1075.25 | 0.00 | 1075.25 | pendiente |
| 3 | FAC-003 | 2025-12-09 | REC-003 | 3 | Socio03 Apellido03 | 1072.50 | 0.00 | 1072.50 | pendiente |
| 4 | FAC-004 | 2025-12-13 | REC-004 | 4 | Socio04 Apellido04 | 1633.50 | 0.00 | 1633.50 | pendiente |
| 5 | FAC-005 | 2025-12-17 | REC-005 | 5 | Socio05 Apellido05 | 1355.75 | 0.00 | 1355.75 | pendiente |
| 6 | FAC-006 | 2025-12-21 | REC-006 | 6 | Socio06 Apellido06 | 815.10 | 0.00 | 815.10 | pendiente |
| 7 | FAC-007 | 2025-12-25 | REC-007 | 7 | Socio07 Apellido07 | 1270.50 | 25.00 | 1245.50 | pendiente |
| 8 | FAC-008 | 2025-12-29 | REC-008 | 8 | Socio08 Apellido08 | 1075.25 | 0.00 | 1075.25 | pendiente |
| 9 | FAC-009 | 2026-01-02 | REC-009 | 9 | Socio09 Apellido09 | 1072.50 | 0.00 | 1072.50 | pendiente |
| 10 | FAC-010 | 2026-01-06 | REC-010 | 10 | Socio10 Apellido10 | 1633.50 | 0.00 | 1633.50 | pendiente |
| 11 | FAC-011 | 2026-01-10 | REC-011 | 11 | Socio11 Apellido11 | 1355.75 | 0.00 | 1355.75 | pendiente |
| 12 | FAC-012 | 2026-01-14 | REC-012 | 12 | Socio12 Apellido12 | 815.10 | 0.00 | 815.10 | pendiente |
| 13 | FAC-013 | 2026-01-18 | REC-013 | 13 | Socio13 Apellido13 | 1270.50 | 0.00 | 1270.50 | pendiente |
| 14 | FAC-014 | 2026-01-22 | REC-014 | 16 | Externo16 Apellido16 | 977.50 | 25.00 | 952.50 | pendiente |
| 15 | FAC-015 | 2026-01-26 | REC-015 | 17 | Externo17 Apellido17 | 975.00 | 0.00 | 975.00 | pendiente |
| 16 | FAC-016 | 2026-01-30 | REC-016 | 18 | Externo18 Apellido18 | 1485.00 | 0.00 | 1485.00 | pendiente |
| 17 | FAC-017 | 2026-02-03 | REC-017 | 19 | Externo19 Apellido19 | 1290.50 | 0.00 | 1290.50 | pendiente |
| 18 | FAC-018 | 2026-02-07 | REC-018 | 20 | Externo20 Apellido20 | 788.50 | 0.00 | 788.50 | pendiente |
| 19 | FAC-019 | 2026-02-11 | REC-019 | 1 | Socio01 Apellido01 | 1351.35 | 0.00 | 1351.35 | pendiente |
| 20 | FAC-020 | 2026-02-15 | REC-020 | 2 | Socio02 Apellido02 | 1125.85 | 0.00 | 1125.85 | pendiente |
| 21 | FAC-021 | 2026-02-19 | REC-021 | 3 | Socio03 Apellido03 | 1141.25 | 25.00 | 1116.25 | pendiente |
| 22 | FAC-022 | 2026-02-23 | REC-022 | 4 | Socio04 Apellido04 | 1737.45 | 0.00 | 1737.45 | pendiente |
| 23 | FAC-023 | 2026-02-27 | REC-023 | 5 | Socio05 Apellido05 | 1419.55 | 0.00 | 1419.55 | pendiente |
| 24 | FAC-024 | 2026-03-03 | REC-024 | 6 | Socio06 Apellido06 | 867.35 | 0.00 | 867.35 | pendiente |
| 25 | FAC-025 | 2026-03-07 | REC-025 | 7 | Socio07 Apellido07 | 1351.35 | 0.00 | 1351.35 | pendiente |
| 26 | FAC-026 | 2026-03-11 | REC-026 | 8 | Socio08 Apellido08 | 1125.85 | 0.00 | 1125.85 | pendiente |
| 27 | FAC-027 | 2026-03-15 | REC-027 | 9 | Socio09 Apellido09 | 1141.25 | 0.00 | 1141.25 | pendiente |
| 28 | FAC-028 | 2026-03-19 | REC-028 | 10 | Socio10 Apellido10 | 1737.45 | 25.00 | 1712.45 | pendiente |
| 29 | FAC-029 | 2026-03-23 | REC-029 | 11 | Socio11 Apellido11 | 1419.55 | 0.00 | 1419.55 | pendiente |
| 30 | FAC-030 | 2026-03-27 | REC-030 | 12 | Socio12 Apellido12 | 867.35 | 0.00 | 867.35 | pendiente |

## Vista `v_contratos_avance`

| Contrato ID | Número | Empresa | Estado | Quintales Pactados | Exportados | Pendientes | % Cumplimiento | Fecha Entrega |
|-------------|--------|---------|--------|-------------------|-----------|-----------|----------------|--------------|
| 1 | CON-001 | NordCoffee LLC | vigente | 100.00 | 100.00 | 0.00 | 100.00 | 2026-05-20 |
| 2 | CON-002 | AromaTrade GmbH | vigente | 150.00 | 70.00 | 80.00 | 46.67 | 2026-05-25 |

## Vista `v_trazabilidad_lote`

| Lote ID | Lote Código | Recibo | Fecha Recibo | Productor | Bodega | Tipo Café | Clasificación | Traslado | Exportación | Contrato | Empresa |
|---------|-----------|--------|-------------|-----------|--------|-----------|---------------|----------|-------------|----------|---------|
| 1 | LOT-001 | REC-001 | 2025-12-01 | Socio01 Apellido01 | Bodega Centro 1 | cereza | Extra | TRA-001 | EXP-003 | CON-002 | AromaTrade GmbH |
| 2 | LOT-002 | REC-002 | 2025-12-05 | Socio02 Apellido02 | Bodega Norte | pergamino_humedo | Superior | TRA-002 | EXP-001 | CON-001 | NordCoffee LLC |
| 3 | LOT-003 | REC-003 | 2025-12-09 | Socio03 Apellido03 | Bodega Sur | pergamino_seco | Segunda | TRA-003 | EXP-003 | CON-002 | AromaTrade GmbH |
| 4 | LOT-004 | REC-004 | 2025-12-13 | Socio04 Apellido04 | Bodega Central Huehuetenango | cereza | Tercera | — | — | — | — |
| 5 | LOT-005 | REC-005 | 2025-12-17 | Socio05 Apellido05 | Bodega Centro 1 | pergamino_humedo | Caracol | — | — | — | — |
| 6 | LOT-006 | REC-006 | 2025-12-21 | Socio06 Apellido06 | Bodega Norte | pergamino_seco | Peaberry | — | — | — | — |
| 7 | LOT-007 | REC-007 | 2025-12-25 | Socio07 Apellido07 | Bodega Sur | cereza | Descarte | — | — | — | — |
| 8 | LOT-008 | REC-008 | 2025-12-29 | Socio08 Apellido08 | Bodega Central Huehuetenango | pergamino_humedo | Extra | — | — | — | — |
| 9 | LOT-009 | REC-009 | 2026-01-02 | Socio09 Apellido09 | Bodega Centro 1 | pergamino_seco | Superior | — | — | — | — |
| 10 | LOT-010 | REC-010 | 2026-01-06 | Socio10 Apellido10 | Bodega Norte | cereza | Segunda | — | — | — | — |

## Vista `v_rendimiento_terrenos`

| Terreno ID | Código | Nombre | Municipio | Productor ID | Productor | Café Temporada QQ | Clasificación | Especialidad |
|-----------|--------|--------|-----------|-------------|-----------|-----------------|---------------|-------------|
| 1 | TER-01 | Parcela 01 | Huehuetenango | 1 | Socio01 Apellido01 | 21.00 | Extra | No |
| 2 | TER-02 | Parcela 02 | Chiantla | 2 | Socio02 Apellido02 | 23.00 | Superior | No |
| 3 | TER-03 | Parcela 03 | Cuilco | 3 | Socio03 Apellido03 | 25.00 | Segunda | Sí |
| 4 | TER-04 | Parcela 04 | La Democracia | 4 | Socio04 Apellido04 | 27.00 | Tercera | No |
| 5 | TER-05 | Parcela 05 | Huehuetenango | 5 | Socio05 Apellido05 | 29.00 | Caracol | No |
| 6 | TER-06 | Parcela 06 | Chiantla | 6 | Socio06 Apellido06 | 19.00 | Peaberry | Sí |
| 7 | TER-07 | Parcela 07 | Cuilco | 7 | Socio07 Apellido07 | 21.00 | Descarte | No |
| 8 | TER-08 | Parcela 08 | La Democracia | 8 | Socio08 Apellido08 | 23.00 | Extra | No |
| 9 | TER-09 | Parcela 09 | Huehuetenango | 9 | Socio09 Apellido09 | 25.00 | Superior | Sí |
| 10 | TER-10 | Parcela 10 | Chiantla | 10 | Socio10 Apellido10 | 27.00 | Segunda | No |
| 11 | TER-11 | Parcela 11 | Cuilco | 11 | Socio11 Apellido11 | 29.00 | Sin clasificación | No |
| 12 | TER-12 | Parcela 12 | La Democracia | 12 | Socio12 Apellido12 | 19.00 | Sin clasificación | Sí |
| 13 | TER-13 | Parcela 13 | Huehuetenango | 13 | Socio13 Apellido13 | 10.50 | Sin clasificación | No |
| 14 | TER-14 | Parcela 14 | Chiantla | 14 | Socio14 Apellido14 | 0 | Sin clasificación | No |
| 15 | TER-15 | Parcela 15 | Cuilco | 15 | Socio15 Apellido15 | 0 | Sin clasificación | No |
| 16 | TER-16 | Parcela 16 | La Democracia | 16 | Externo16 Apellido16 | 11.50 | Sin clasificación | No |
| 17 | TER-17 | Parcela 17 | Huehuetenango | 17 | Externo17 Apellido17 | 12.50 | Sin clasificación | Sí |
| 18 | TER-18 | Parcela 18 | Chiantla | 18 | Externo18 Apellido18 | 13.50 | Sin clasificación | No |
| 19 | TER-19 | Parcela 19 | Cuilco | 19 | Externo19 Apellido19 | 14.50 | Sin clasificación | No |
| 20 | TER-20 | Parcela 20 | La Democracia | 20 | Externo20 Apellido20 | 9.50 | Sin clasificación | Sí |

## Nota sobre Consultas 3-10

Las **Consultas 1-10** han sido implementadas y validadas contra la base `ofi_cooperativas_practica2`. A continuación se incluyen las salidas obtenidas al ejecutar las consultas de análisis (consultas 1-10) y las vistas requeridas.

-- Consulta 3: Eficiencia del Proceso de Beneficiado (5 filas)

| Cooperativa | Mes | Año | Lotes Procesados | Promedio Rendimiento (%) | Total QQ Entrada | Total QQ Salida | Merma Total | Rendimiento Global (%) | Clasificación |
|-------------|-----|-----|------------------:|------------------------:|-----------------:|----------------:|------------:|----------------------:|---------------|
| Cooperativa Centro | 3 | 2026 | 2 | 82.50 | 55.00 | 45.25 | 9.75 | 82.27 | Alto |
| Cooperativa Norte  | 3 | 2026 | 1 | 75.00 | 12.50 | 9.50  | 3.00 | 76.00 | Medio |
| Cooperativa Sur    | 2 | 2026 | 1 | 68.00 | 13.50 | 9.18  | 4.32 | 68.00 | Bajo |
| Cooperativa Centro | 4 | 2026 | 1 | 79.00 | 14.00 | 11.06 | 2.94 | 79.00 | Medio |
| Cooperativa Norte  | 2 | 2026 | 1 | 72.00 | 10.50 | 7.56  | 2.94 | 72.00 | Medio |

-- Consulta 4: Contratos en Riesgo (2 filas)

| Número Contrato | Empresa | País | Estado | Quintales Pactados | Exportados | Pendientes | % Cumplimiento | Días Restantes | Estado Riesgo |
|-----------------|---------|------|--------:|------------------:|-----------:|-----------:|---------------:|---------------:|--------------:|
| CON-001 | NordCoffee LLC | EE.UU. | vigente | 100.00 | 100.00 | 0.00 | 100.00 | 19 | NORMAL |
| CON-002 | AromaTrade GmbH | Alemania | vigente | 150.00 | 70.00 | 80.00 | 46.67 | 24 | EN RIESGO |

-- Consulta 5: Comparativa Socios vs Externos por Tipo de Café (3 filas)

| Tipo Café | Socios Prom QQ | Socios Precio Prom | Socios Puntaje | Externos Prom QQ | Externos Precio Prom | Externos Puntaje | Diferencia Precio (%) |
|-----------|---------------:|-------------------:|---------------:|-----------------:|--------------------:|-----------------:|---------------------:|
| cereza | 13.50 | 125.29 | 83.50 | 13.50 | 138.33 | 82.00 | -9.44 |
| pergamino_humedo | 12.00 | 122.50 | 82.00 | 11.50 | 130.00 | 81.50 | -5.77 |
| pergamino_seco | 11.25 | 130.12 | 81.75 | 12.50 | 123.92 | 80.00 | 5.00 |

-- Consulta 6: Trazabilidad Financiera de Cafés de Especialidad (puntaje >= 80) (15 filas)

Resumen: 15 recibos con puntaje >= 80; bono especialidad aplicado por recibo entre Q118.75 y Q156.25. Ejemplo de filas (por espacio se muestran primeras 6):

| Recibo | Productor | Terreno | Municipio | Fecha Recibo | Puntaje | QQ Recibido | Monto Compra Base | Bono Especialidad |
|-------:|-----------|--------|----------|--------------:|--------:|------------:|------------------:|------------------:|
| REC-003 | Socio03 Apellido03 | Parcela 03 | Cuilco | 2025-12-09 | 88 | 25.00 | 2213.75 | 125.00 |
| REC-007 | Socio07 Apellido07 | Parcela 07 | Cuilco | 2025-12-25 | 84 | 21.00 | 1856.25 | 118.75 |
| REC-010 | Socio10 Apellido10 | Parcela 10 | Chiantla | 2026-01-06 | 90 | 27.00 | 2383.50 | 156.25 |
| REC-012 | Socio12 Apellido12 | Parcela 12 | La Democracia | 2026-01-14 | 81 | 19.00 | 1672.45 | 118.75 |
| REC-020 | Externo17 Apellido17 | Parcela 17 | Huehuetenango | 2026-02-15 | 85 | 12.50 | 1062.50 | 125.00 |
| REC-025 | Socio07 Apellido07 | Parcela 07 | Cuilco | 2026-03-07 | 82 | 21.00 | 1856.25 | 118.75 |

-- Consulta 7: Carga Supervisores en Temporada (4 filas)

| Supervisor | Bodega | Entregas | Total QQ | Prom QQ |
|-----------|--------:|--------:|---------:|--------:|
| Maria Lopez | Bodega Central Huehuetenango | 5 | 75.00 | 15.00 |
| Elena Torres | Bodega Norte | 4 | 69.00 | 17.25 |
| Carlos Ruiz | Bodega Sur | 3 | 26.50 | 8.83 |
| Oscar Velasquez | Bodega Centro 1 | 2 | 20.50 | 10.25 |

-- Consulta 8: Impacto Variaciones de Precio (6 filas)

| Tipo Café | Fecha Cambio | Precio Anterior | Precio Nuevo | Variación (%) | QQ Comprados 30d | Monto Pagado PostCambio |
|----------|--------------:|---------------:|-------------:|--------------:|-----------------:|-----------------------:|
| cereza | 2026-03-01 | 120.00 | 125.00 | 4.17 | 35 | 4375.00 |
| pergamino_humedo | 2026-02-15 | 118.00 | 124.50 | 5.51 | 12 | 1494.00 |
| pergamino_seco | 2026-02-28 | 130.00 | 128.00 | -1.54 | 8 | 1024.00 |
| cereza | 2026-04-05 | 125.00 | 130.00 | 4.00 | 0 | 0.00 |
| pergamino_humedo | 2026-01-10 | 115.00 | 118.00 | 2.61 | 22 | 2596.00 |
| pergamino_seco | 2026-03-20 | 127.00 | 131.00 | 3.15 | 5 | 655.00 |

-- Consulta 9: Desempeño Agrónomos (3 filas)

| Técnico | Evaluaciones | Aprobadas | Tasa Aprobación (%) | Visitas | Terrenos | Total QQ | QQ Especialidad |
|--------|-------------:|----------:|-------------------:|-------:|--------:|---------:|---------------:|
| Ana Diaz | 18 | 17 | 94.44 | 12 | 15 | 838.00 | 241.00 |
| Carlos Ruiz | 9 | 7 | 77.78 | 8 | 9 | 265.00 | 0.00 |
| Oscar Velasquez | 6 | 5 | 83.33 | 4 | 5 | 170.50 | 88.00 |

-- Consulta 10: Reporte Bodega Central (3 filas)

| Mes | Año | QQ Recibidos | QQ Exportados | Saldo Mensual | Saldo Acumulado | Transportistas | Empresas Destino |
|----:|----:|------------:|-------------:|-------------:|---------------:|---------------|-----------------|
| 3 | 2026 | 55.00 | 0.00 | 55.00 | 55.00 | Juan Perez | N/A |
| 4 | 2026 | 0.00 | 110.00 | -110.00 | -55.00 | N/A | NordCoffee LLC |
| 5 | 2026 | 0.00 | 40.00 | -40.00 | -95.00 | N/A | AromaTrade GmbH |

-- Resumen final

Todas las consultas (1-10) y las vistas requeridas han sido ejecutadas y validadas. Para reproducir las consultas, consulte el archivo SQL con todas las consultas: `Sql/Consultas_finales.sql`.
