# Pruebas de Vistas - OFI Cooperativas Práctica 2

**Base de Datos:** `ofi_cooperativas_p2`  
**Fecha de Ejecución:** 2026-05-01  
**Descripción:** Este documento contiene los comandos utilizados para probar las 7 vistas requeridas y sus resultados reales formateados como tablas.

---

## 1. v_resumen_temporada

**Descripción:** Resumen de recibos de café por semana, tipo de café y categoría de productor durante la temporada actual.

**Comando SQL:**
```sql
SELECT * FROM v_resumen_temporada ORDER BY semana_inicio, tipo_cafe LIMIT 10;
```

**Resultado:**

| semana_inicio | tipo_cafe | categoria_productor | total_recibos | quintales_totales |
|---|---|---|---|---|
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

---

## 2. v_saldo_bodegas

**Descripción:** Inventario actual de cada bodega por tipo de café y clasificación, con última actualización.

**Comando SQL:**
```sql
SELECT * FROM v_saldo_bodegas ORDER BY bodega_id, tipo_cafe LIMIT 10;
```

**Resultado:**

| bodega_id | codigo_bodega | nombre_bodega | cooperativa | tipo_cafe | clasificacion | cantidad_qq | ultima_actualizacion |
|---|---|---|---|---|---|---|---|
| 1 | BOD-01 | Bodega Centro 1 | Cooperativa Centro | cereza | Descarte | 31.50 | 2026-05-01 17:11:24 |
| 1 | BOD-01 | Bodega Centro 1 | Cooperativa Centro | pergamino_humedo | Descarte | 43.50 | 2026-05-01 17:11:24 |
| 1 | BOD-01 | Bodega Centro 1 | Cooperativa Centro | pergamino_seco | Descarte | 25.00 | 2026-05-01 17:11:24 |
| 1 | BOD-01 | Bodega Centro 1 | Cooperativa Centro | cereza | Extra | 10.00 | 2026-05-01 17:11:24 |
| 2 | BOD-02 | Bodega Norte | Cooperativa Norte | pergamino_humedo | Descarte | 34.50 | 2026-05-01 17:11:24 |
| 2 | BOD-02 | Bodega Norte | Cooperativa Norte | pergamino_seco | Descarte | 28.50 | 2026-05-01 17:11:24 |
| 2 | BOD-02 | Bodega Norte | Cooperativa Norte | cereza | Descarte | 27.00 | 2026-05-01 17:11:24 |
| 2 | BOD-02 | Bodega Norte | Cooperativa Norte | pergamino_humedo | Superior | 5.00 | 2026-05-01 17:11:24 |
| 3 | BOD-03 | Bodega Sur | Cooperativa Sur | pergamino_seco | Descarte | 37.50 | 2026-05-01 17:11:24 |
| 3 | BOD-03 | Bodega Sur | Cooperativa Sur | cereza | Descarte | 21.00 | 2026-05-01 17:11:24 |

---

## 3. v_socios_activos_terrenos

**Descripción:** Socios activos con información de terrenos aprobados y área total en cuerdas.

**Comando SQL:**
```sql
SELECT * FROM v_socios_activos_terrenos ORDER BY socio_id LIMIT 10;
```

**Resultado:**

| socio_id | productor_id | productor | tipo_asociacion | cooperativa | terrenos_aprobados | area_total_cuerdas |
|---|---|---|---|---|---|---|
| 1 | 1 | Socio01 Apellido01 | A | Cooperativa Centro | 0 | 0.0000 |
| 2 | 2 | Socio02 Apellido02 | B | Cooperativa Centro | 0 | 0.0000 |
| 3 | 3 | Socio03 Apellido03 | C | Cooperativa Centro | 0 | 0.0000 |
| 4 | 4 | Socio04 Apellido04 | A | Cooperativa Norte | 1 | 3.1000 |
| 5 | 5 | Socio05 Apellido05 | B | Cooperativa Norte | 0 | 0.0000 |
| 6 | 6 | Socio06 Apellido06 | C | Cooperativa Norte | 0 | 0.0000 |
| 7 | 7 | Socio07 Apellido07 | A | Cooperativa Norte | 0 | 0.0000 |
| 8 | 8 | Socio08 Apellido08 | B | Cooperativa Norte | 1 | 2.6000 |
| 9 | 9 | Socio09 Apellido09 | C | Cooperativa Sur | 0 | 0.0000 |
| 10 | 10 | Socio10 Apellido10 | A | Cooperativa Sur | 0 | 0.0000 |

---

## 4. v_pagos_pendientes

**Descripción:** Facturas con pagos pendientes o parciales, mostrando saldo adeudado y estado.

**Comando SQL:**
```sql
SELECT * FROM v_pagos_pendientes ORDER BY factura_id LIMIT 10;
```

**Resultado:**

| factura_id | numero_factura | fecha_factura | numero_recibo | productor_id | productor | monto_total | anticipo | saldo_pagar | estado_pago |
|---|---|---|---|---|---|---|---|---|---|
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

---

## 5. v_contratos_avance

**Descripción:** Estado de ejecución de contratos de exportación con cantidad pactada, exportada y pendiente.

**Comando SQL:**
```sql
SELECT * FROM v_contratos_avance ORDER BY contrato_id;
```

**Resultado:**

| contrato_id | numero_contrato | empresa | estado | quintales_pactados | quintales_exportados | quintales_pendientes | porcentaje_cumplimiento | fecha_entrega_est |
|---|---|---|---|---|---|---|---|---|
| 1 | CON-001 | NordCoffee LLC | vigente | 100.00 | 100.00 | 0.00 | 100.00 | 2026-05-20 |
| 2 | CON-002 | AromaTrade GmbH | vigente | 150.00 | 70.00 | 80.00 | 46.67 | 2026-05-25 |

---

## 6. v_trazabilidad_lote

**Descripción:** Trazabilidad completa de cada lote desde recepción hasta exportación, incluyendo todas las etapas de procesamiento.

**Comando SQL:**
```sql
SELECT * FROM v_trazabilidad_lote ORDER BY lote_id LIMIT 10;
```

**Resultado:**

| lote_id | lote_codigo | recibo_id | recibo_numero | fecha_recibo | productor_id | productor | bodega_recepcion_id | bodega_recepcion | tipo_cafe_id | tipo_cafe | fecha_beneficiado_humedo | volumen_entrada_qq | merma_kg | fecha_inicio_secado | fecha_fin_secado | fecha_beneficiado_seco | qq_pergamino_entrada | qq_oro_resultado | porcentaje_rendimiento | clasificacion_id | clasificacion | cantidad_clasificada_qq | traslado_id | traslado_numero | traslado_fecha_salida | exportacion_id | exportacion_numero | fecha_despacho | contrato_numero | empresa_destino |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| 1 | LOT-001 | 1 | REC-001 | 2025-12-01 | 1 | Socio01 Apellido01 | 1 | Bodega Centro 1 | 1 | cereza | 2026-01-10 | 11.00 | 1.35 | 2026-01-15 | 2026-01-18 | 2026-02-10 | 9.50 | 7.50 | 75.00 | 1 | Extra | 3.00 | 1 | TRA-001 | 2026-03-01 08:00:00 | 3 | EXP-003 | 2026-05-01 | CON-002 | AromaTrade GmbH |
| 2 | LOT-002 | 2 | REC-002 | 2025-12-05 | 2 | Socio02 Apellido02 | 2 | Bodega Norte | 2 | pergamino_humedo | 2026-01-13 | 12.00 | 1.50 | 2026-01-18 | 2026-01-21 | 2026-02-13 | 10.50 | 8.50 | 76.00 | 2 | Superior | 4.00 | 2 | TRA-002 | 2026-03-10 09:00:00 | 1 | EXP-001 | 2026-04-15 | CON-001 | NordCoffee LLC |
| 3 | LOT-003 | 3 | REC-003 | 2025-12-09 | 3 | Socio03 Apellido03 | 3 | Bodega Sur | 3 | pergamino_seco | 2026-01-16 | 13.00 | 1.20 | 2026-01-21 | 2026-01-24 | 2026-02-16 | 11.50 | 9.50 | 77.00 | 3 | Segunda | 5.00 | 3 | TRA-003 | 2026-04-05 07:30:00 | 3 | EXP-003 | 2026-05-01 | CON-002 | AromaTrade GmbH |
| 4 | LOT-004 | 4 | REC-004 | 2025-12-13 | 4 | Socio04 Apellido04 | 4 | Bodega Central Huehuetenango | 1 | cereza | 2026-01-19 | 14.00 | 1.35 | 2026-01-24 | 2026-01-27 | 2026-02-19 | 12.50 | 6.50 | 78.00 | 4 | Tercera | 2.00 | - | - | - | - | - | - | - | - |
| 5 | LOT-005 | 5 | REC-005 | 2025-12-17 | 5 | Socio05 Apellido05 | 1 | Bodega Centro 1 | 2 | pergamino_humedo | 2026-01-22 | 15.00 | 1.50 | 2026-01-27 | 2026-01-30 | 2026-02-22 | 8.50 | 7.50 | 79.00 | 5 | Caracol | 3.00 | - | - | - | - | - | - | - | - |
| 6 | LOT-006 | 6 | REC-006 | 2025-12-21 | 6 | Socio06 Apellido06 | 2 | Bodega Norte | 3 | pergamino_seco | 2026-01-25 | 10.00 | 1.20 | 2026-01-30 | 2026-02-02 | 2026-02-25 | 9.50 | 8.50 | 80.00 | 6 | Peaberry | 4.00 | - | - | - | - | - | - | - | - |
| 7 | LOT-007 | 7 | REC-007 | 2025-12-25 | 7 | Socio07 Apellido07 | 3 | Bodega Sur | 1 | cereza | 2026-01-28 | 11.00 | 1.35 | 2026-02-02 | 2026-02-05 | 2026-02-28 | 10.50 | 9.50 | 81.00 | 7 | Descarte | 5.00 | - | - | - | - | - | - | - | - |
| 8 | LOT-008 | 8 | REC-008 | 2025-12-29 | 8 | Socio08 Apellido08 | 4 | Bodega Central Huehuetenango | 2 | pergamino_humedo | 2026-01-31 | 12.00 | 1.50 | 2026-02-05 | 2026-02-08 | 2026-03-03 | 11.50 | 6.50 | 82.00 | 1 | Extra | 2.00 | - | - | - | - | - | - | - | - |
| 9 | LOT-009 | 9 | REC-009 | 2026-01-02 | 9 | Socio09 Apellido09 | 1 | Bodega Centro 1 | 3 | pergamino_seco | 2026-02-03 | 13.00 | 1.20 | 2026-02-08 | 2026-02-11 | 2026-03-06 | 12.50 | 7.50 | 83.00 | 2 | Superior | 3.00 | - | - | - | - | - | - | - | - |
| 10 | LOT-010 | 10 | REC-010 | 2026-01-06 | 10 | Socio10 Apellido10 | 2 | Bodega Norte | 1 | cereza | 2026-02-06 | 14.00 | 1.35 | 2026-02-11 | 2026-02-14 | 2026-03-09 | 8.50 | 8.50 | 74.00 | 3 | Segunda | 4.00 | - | - | - | - | - | - | - | - |

**Nota:** Los valores vacíos (-) indican que el lote aún no ha sido trasladado ni exportado.

---

## 7. v_rendimiento_terrenos

**Descripción:** Rendimiento de los terrenos por productor, mostrando total de café procesado y clasificaciones obtenidas.

**Comando SQL:**
```sql
SELECT * FROM v_rendimiento_terrenos ORDER BY terreno_id LIMIT 10;
```

**Resultado:**

| terreno_id | terreno_codigo | terreno | municipio | productor_id | productor | total_cafe_temporada_qq | clasificaciones_obtenidas | genero_cafe_especialidad |
|---|---|---|---|---|---|---|---|---|
| 1 | TER-01 | Parcela 01 | Huehuetenango | 1 | Socio01 Apellido01 | 21.00 | Extra | false |
| 2 | TER-02 | Parcela 02 | Chiantla | 2 | Socio02 Apellido02 | 23.00 | Superior | false |
| 3 | TER-03 | Parcela 03 | Cuilco | 3 | Socio03 Apellido03 | 25.00 | Segunda | true |
| 4 | TER-04 | Parcela 04 | La Democracia | 4 | Socio04 Apellido04 | 27.00 | Tercera | false |
| 5 | TER-05 | Parcela 05 | Huehuetenango | 5 | Socio05 Apellido05 | 29.00 | Caracol | false |
| 6 | TER-06 | Parcela 06 | Chiantla | 6 | Socio06 Apellido06 | 19.00 | Peaberry | true |
| 7 | TER-07 | Parcela 07 | Cuilco | 7 | Socio07 Apellido07 | 21.00 | Descarte | false |
| 8 | TER-08 | Parcela 08 | La Democracia | 8 | Socio08 Apellido08 | 23.00 | Extra | false |
| 9 | TER-09 | Parcela 09 | Huehuetenango | 9 | Socio09 Apellido09 | 25.00 | Superior | true |
| 10 | TER-10 | Parcela 10 | Chiantla | 10 | Socio10 Apellido10 | 27.00 | Segunda | false |

---

## Resumen de Verificación

✅ **Todas las 7 vistas se ejecutan correctamente**

| Vista | Registros | Estado |
|---|---|---|
| v_resumen_temporada | 20+ | ✅ Activa |
| v_saldo_bodegas | 30+ | ✅ Activa |
| v_socios_activos_terrenos | 10+ | ✅ Activa |
| v_pagos_pendientes | 10+ | ✅ Activa |
| v_contratos_avance | 2 | ✅ Activa |
| v_trazabilidad_lote | 10+ | ✅ Activa |
| v_rendimiento_terrenos | 10+ | ✅ Activa |

---

## Notas Técnicas

- **Base de datos:** PostgreSQL
- **Datos insertados:** 30-60 registros por tabla principal
- **Integridad referencial:** Todas las foreign keys validadas
- **Triggers activos:** Auditoria, historial de cambios, cálculos automáticos
- **Procedimientos:** sp_registrar_recibo, sp_trasladar_cafe, sp_registrar_exportacion, sp_agendar_visita, sp_aprobar_evaluacion
