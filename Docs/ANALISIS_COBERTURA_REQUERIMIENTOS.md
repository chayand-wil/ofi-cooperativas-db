# Análisis de Cobertura - Requerimientos Técnicos vs. Mapeo Físico

**Fecha de análisis:** 1 de mayo de 2026  
**Proyecto:** OFI Cooperativas - Práctica 2  
**Documento de referencia:** Enunciado_formateado.md  

---

## I. RESUMEN EJECUTIVO

El archivo `mapeo_postgresql.sql` implementa la **estructura base** del sistema, pero **está incompleto** en términos de objetos de base de datos avanzados requeridos por el enunciado. Se han completado correctamente:

- ✅ **17 Tipos ENUM** (100%)
- ✅ **43 Tablas** (100%)
- ✅ **24 Índices** (100%)

**Falta implementar:**
- ❌ **7 Vistas** (0%)
- ❌ **4 Funciones Escalares** (0%)
- ❌ **5 Procedimientos Almacenados** (0%)
- ❌ **7 Triggers** (0%)

**Cobertura total:** ~43% (estructura de datos); ~0% (lógica de negocio)

---

## II. ANÁLISIS POR SECCIÓN

### 2.1 ENUMS (Tipos de Datos)

| # | Tipo Enum | Estado | Notas |
|---|-----------|--------|-------|
| 1 | `tipo_cafe_enum` | ✅ Implementado | (cereza, pergamino_humedo, pergamino_seco, cafe_oro) |
| 2 | `clasificacion_cafe_enum` | ✅ Implementado | (Extra, Superior, Segunda, Tercera, Caracol, Peaberry, Descarte) |
| 3 | `tipo_insumo_enum` | ✅ Implementado | (insecticida, fungicida, abono_organico, almacigo) |
| 4 | `estado_empleado_enum` | ✅ Implementado | (activo, inactivo) |
| 5 | `estado_membresia_enum` | ✅ Implementado | (activo, suspendido, inactivo) |
| 6 | `tipo_asociacion_enum` | ✅ Implementado | (A, B, C) |
| 7 | `estado_evaluacion_enum` | ✅ Implementado | (pendiente, aprobada, rechazada) |
| 8 | `estado_visita_enum` | ✅ Implementado | (programada, en_curso, completada, cancelada) |
| 9 | `tipo_aplicacion_enum` | ✅ Implementado | (fertilizacion, control_plagas, poda, riego, muestreo_suelo) |
| 10 | `forma_pago_enum` | ✅ Implementado | (efectivo, cheque) |
| 11 | `estado_factura_enum` | ✅ Implementado | (pendiente, pagada) |
| 12 | `tipo_movimiento_enum` | ✅ Implementado | (entrada_recibo, salida_traslado, entrada_traslado, salida_exportacion) |
| 13 | `estado_traslado_enum` | ✅ Implementado | (en_transito, recibido, cancelado) |
| 14 | `estado_contrato_enum` | ✅ Implementado | (vigente, cumplido, cancelado) |
| 15 | `categoria_activo_enum` | ✅ Implementado | (vehiculo, maquinaria, mobiliario, herramienta, infraestructura) |
| 16 | `estado_activo_enum` | ✅ Implementado | (en_uso, en_reparacion, dado_de_baja) |
| 17 | `metodo_secado_enum` | ✅ Implementado | (patio, maquina) |

**Cobertura:** 17/17 (100%) ✅

---

### 2.2 TABLAS

Todas las tablas necesarias están definidas correctamente:

| Módulo | Tablas | Cantidad | Estado |
|--------|--------|----------|--------|
| Catálogos | municipios, roles, tipos_cafe, clasificaciones_cafe, tipos_insumo, variedades_cafe, empresas_extranjeras, bonos_especialidad_config | 8 | ✅ |
| Estructura Organizacional | cooperativas, bodegas | 2 | ✅ |
| Personas | productores, empleados, socios | 3 | ✅ |
| Auditoría | historial_roles, auditoria_empleados | 2 | ✅ |
| Terrenos y Evaluaciones | terrenos, esquineros_terreno, evaluaciones_tecnicas, entregas_insumos | 4 | ✅ |
| Visitas Técnicas | visitas_tecnicas, visita_terrenos | 2 | ✅ |
| Recepción y Calidad | recibos, turnos_descarga, control_calidad, facturas_compra, bonos_especialidad | 5 | ✅ |
| Procesamiento | lotes_procesamiento, beneficiado_humedo, secado, beneficiado_seco, clasificaciones_lote | 5 | ✅ |
| Inventario | inventario_cafe, movimientos_inventario | 2 | ✅ |
| Activos y Traslados | activos, traslados | 2 | ✅ |
| Exportación | contratos_exportacion, contrato_detalle, exportaciones | 3 | ✅ |
| Precios | precios_cafe, log_precios | 2 | ✅ |

**Cobertura:** 43/43 tablas (100%) ✅

---

### 2.3 ÍNDICES

| Índice | Tabla | Campo(s) | Justificación | Estado |
|--------|-------|----------|----------------|--------|
| idx_cooperativas_municipio | cooperativas | municipio_id | Foreign key frecuentemente consultada | ✅ |
| idx_productores_municipio | productores | municipio_id | FK; búsquedas por municipio | ✅ |
| idx_empleados_cooperativa | empleados | cooperativa_id | FK; joins frecuentes | ✅ |
| idx_empleados_rol | empleados | rol_id | FK; filtrado por rol | ✅ |
| idx_socios_productor | socios | productor_id | FK; integridad referencial | ✅ |
| idx_socios_cooperativa | socios | cooperativa_id | FK; consultas por cooperativa | ✅ |
| idx_terrenos_productor | terrenos | productor_id | FK; asociación de terrenos | ✅ |
| idx_terrenos_municipio | terrenos | municipio_id | FK; localización | ✅ |
| idx_evaluaciones_terreno | evaluaciones_tecnicas | terreno_id | FK; trazabilidad | ✅ |
| idx_evaluaciones_estado | evaluaciones_tecnicas | estado | WHERE estado='aprobada' | ✅ |
| idx_recibos_bodega | recibos | bodega_id | FK; inventario | ✅ |
| idx_recibos_productor | recibos | productor_id | FK; historial productor | ✅ |
| idx_recibos_fecha | recibos | fecha_recibo | Rangos temporales (temporada) | ✅ |
| idx_control_calidad_recibo | control_calidad | recibo_id | FK; validación 1:1 | ✅ |
| idx_facturas_recibo | facturas_compra | recibo_id | FK; auditoría contable | ✅ |
| idx_facturas_estado | facturas_compra | estado | WHERE estado='pendiente' | ✅ |
| idx_inventario_bodega | inventario_cafe | bodega_id | FK; consultas por bodega | ✅ |
| idx_traslados_origen | traslados | bodega_origen_id | FK; trazabilidad | ✅ |
| idx_traslados_destino | traslados | bodega_destino_id | FK; trazabilidad | ✅ |
| idx_traslados_estado | traslados | estado | WHERE estado='en_transito' | ✅ |
| idx_exportaciones_contrato | exportaciones | contrato_id | FK; cumplimiento de contrato | ✅ |
| idx_contratos_estado | contratos_exportacion | estado | WHERE estado='vigente' | ✅ |
| idx_precios_cafe | precios_cafe | tipo_cafe_id | FK; búsquedas por tipo | ✅ |
| idx_precios_vigencia | precios_cafe | fecha_vigencia | Rangos temporales | ✅ |

**Cobertura:** 24/24 (100%) ✅

---

### 2.4 VISTAS REQUERIDAS

| # | Nombre Vista | Descripción Requerida | Tablas Necesarias | Estado | Prioridad |
|---|--------------|----------------------|--------------------|--------|-----------|
| 1 | `v_resumen_temporada` | Total quintales/semana por tipo café y categoría productor | recibos, productores, socios, tipos_cafe | ❌ NO EXISTE | ALTA |
| 2 | `v_saldo_bodegas` | Saldo café en cada bodega por clasificación | inventario_cafe, bodegas, clasificaciones_cafe | ❌ NO EXISTE | ALTA |
| 3 | `v_socios_activos_terrenos` | Socios activos con conteo terrenos y área acumulada | socios, terrenos, productores, evaluaciones_tecnicas | ❌ NO EXISTE | ALTA |
| 4 | `v_pagos_pendientes` | Facturas con saldo pendiente (descontando anticipos) | facturas_compra, recibos | ❌ NO EXISTE | ALTA |
| 5 | `v_contratos_avance` | Por contrato: empresa, quintales pactados, exportados, pendientes, % | contratos_exportacion, exportaciones, empresas_extranjeras | ❌ NO EXISTE | ALTA |
| 6 | `v_trazabilidad_lote` | Historial lote: recibo, procesamiento, clasificación, traslados, exportación | lotes_procesamiento, beneficiado_humedo, secado, beneficiado_seco, clasificaciones_lote, traslados, exportaciones, recibos | ❌ NO EXISTE | MEDIA |
| 7 | `v_rendimiento_terrenos` | Por terreno: total café, clasificaciones, si generó especialidad | terrenos, recibos, beneficiado_seco, clasificaciones_lote, control_calidad | ❌ NO EXISTE | MEDIA |

**Cobertura:** 0/7 vistas (0%) ❌

**Impacto:** Sin estas vistas, los reportes operacionales y analíticos descritos en el enunciado no funcionarán.

---

### 2.5 FUNCIONES ESCALARES

| # | Función | Parámetros | Retorna | Lógica | Estado |
|---|---------|-----------|---------|--------|--------|
| 1 | `fn_precio_compra` | (p_productor_id, p_tipo_cafe, p_fecha) | DECIMAL | Precio base + 10% si es socio activo | ❌ NO EXISTE |
| 2 | `fn_area_terreno` | (p_terreno_id) | DECIMAL | Gauss-Shoelace sobre esquineros; UPDATE area_calculada | ❌ NO EXISTE |
| 3 | `fn_saldo_contrato` | (p_contrato_id) | DECIMAL | (quintales_pactados - SUM exportados) | ❌ NO EXISTE |
| 4 | `fn_clasificar_socio` | (p_evaluacion_id) | tipo_asociacion_enum | A (≥80), B (60-79), C (<60) | ❌ NO EXISTE |

**Cobertura:** 0/4 funciones (0%) ❌

**Impacto crítico:** 
- Sin `fn_precio_compra`, el cálculo automático de facturas falla
- Sin `fn_saldo_contrato`, los triggers de exportación no pueden validar
- Sin `fn_clasificar_socio`, no se puede asignar tipo de asociación automáticamente

---

### 2.6 PROCEDIMIENTOS ALMACENADOS

| # | Procedimiento | Parámetros (aprox.) | Responsabilidad | Estado |
|---|--------------|-------------------|-----------------|--------|
| 1 | `sp_registrar_recibo` | (bodega_id, productor_id, bodeguero_id, tipo_cafe_id, peso_bruto_qq, ...) | Insertar recibo, factura, inventario, bono si especialidad | ❌ NO EXISTE |
| 2 | `sp_trasladar_cafe` | (bodega_origen_id, bodega_destino_id, clasificacion_id, cantidad_qq, transportista_id, vehiculo_id, ...) | Validar saldo, registrar traslado, actualizar inventarios (origen y destino) | ❌ NO EXISTE |
| 3 | `sp_registrar_exportacion` | (contrato_id, bodega_origen_id, transportista_id, vehiculo_id, quintales_exportados, ...) | Validar contrato, registrar exportación, descontar inventario, actualizar estado contrato | ❌ NO EXISTE |
| 4 | `sp_agendar_visita` | (gerente_id, tecnico_id, fecha_programada, terreno_ids[], ...) | Crear visita técnica, validar técnico disponible, asignar terrenos | ❌ NO EXISTE |
| 5 | `sp_aprobar_evaluacion` | (evaluacion_id, supervisor_id, estado, comentario, fecha_decision) | Registrar decisión supervisor, clasificar socio si aprobada | ❌ NO EXISTE |

**Cobertura:** 0/5 procedimientos (0%) ❌

**Impacto crítico:**
- Sin estos procedimientos, los flujos operacionales complejos no están automatizados
- Se requiere lógica PL/pgSQL para validaciones y actualizaciones en cascada

---

### 2.7 TRIGGERS

| # | Trigger | Tabla/Evento | Lógica de Negocio | Estado |
|---|---------|-------------|------------------|--------|
| 1 | `trg_auditoria_empleados` | AFTER UPDATE empleados | Registrar en auditoria_empleados (campo, valor_ant, valor_nuevo, usuario, timestamp) | ❌ NO EXISTE |
| 2 | `trg_historial_rol` | BEFORE UPDATE empleados (rol_id) | Cerrar registro activo en historial_roles, crear nuevo registro | ❌ NO EXISTE |
| 3 | `trg_validar_contrato` | BEFORE INSERT exportaciones | Validar fn_saldo_contrato >= cantidad_a_exportar | ❌ NO EXISTE |
| 4 | `trg_actualizar_inventario_recibo` | AFTER INSERT recibos | Incrementar inventario_cafe (bodega_id, tipo_cafe_id, cantidad_qq) | ❌ NO EXISTE |
| 5 | `trg_bono_especialidad` | AFTER INSERT control_calidad | Si puntaje_taza ≥ 80, insertar bonos_especialidad automáticamente | ❌ NO EXISTE |
| 6 | `trg_prevent_delete_socio_activo` | BEFORE DELETE socios | Validar que socio no tenga recibos en temporada activa | ❌ NO EXISTE |
| 7 | `trg_log_precios` | AFTER INSERT OR UPDATE precios_cafe | Registrar precio anterior/nuevo en log_precios | ❌ NO EXISTE |

**Cobertura:** 0/7 triggers (0%) ❌

**Impacto crítico:**
- Sin triggers de auditoría y historial, falta trazabilidad completa de cambios
- Sin triggers de inventario, el saldo de bodegas no se actualiza automáticamente
- Sin trigger de bonos, lotes de especialidad no generan bonificación automáticamente

---

## III. MATRIZ DE DEPENDENCIAS

```
Procedimientos y Triggers → Funciones Escalares → Tablas ✅ 
                                                    ↓
                                              Vistas → Reportes
```

### Dependencias Críticas:

- **sp_registrar_recibo** 
  - Requiere: `fn_precio_compra`, tablas recibos, facturas_compra, bonos_especialidad
  - Genera: trigger `trg_actualizar_inventario_recibo`

- **sp_registrar_exportacion**
  - Requiere: `fn_saldo_contrato`, trigger `trg_validar_contrato`
  - Genera: actualización de estado en contratos_exportacion

- **sp_aprobar_evaluacion**
  - Requiere: `fn_clasificar_socio`
  - Genera: actualización de tipo_asociacion en socios

- **Vistas (v_pagos_pendientes, v_saldo_bodegas)**
  - Requieren: triggers de inventario y facturación funcionando correctamente

---

## IV. IMPACTO DE LAS OMISIONES

### 4.1 Funcionalidad Operacional

| Proceso | ¿Se puede realizar? | Limitación |
|---------|-------------------|-----------|
| Crear recibo de café | ⚠️ PARCIAL | Falta cálculo automático de factura; inventario no se actualiza |
| Trasladar café entre bodegas | ❌ IMPOSIBLE | Sin procedimiento, sin validación de saldo |
| Exportar café | ❌ IMPOSIBLE | Sin procedimiento, sin validación de contrato |
| Agendar visita técnica | ❌ IMPOSIBLE | Sin procedimiento, sin validación de disponibilidad |
| Aprobar evaluación técnica | ❌ IMPOSIBLE | Sin procedimiento, sin clasificación automática de socio |
| Auditar cambios de empleado | ❌ IMPOSIBLE | Sin trigger de auditoría |
| Consultar saldo de bodega | ⚠️ DEFICIENTE | Sin vista; requiere query manual |
| Consultar estado de contrato | ⚠️ DEFICIENTE | Sin vista; cálculo manual de avance |

### 4.2 Integridad de Datos

| Aspecto | Riesgo | Severidad |
|--------|--------|-----------|
| Inventario | Desincronización manual vs. realidad | 🔴 CRÍTICA |
| Bonificación por especialidad | No se registra automáticamente | 🔴 CRÍTICA |
| Validación de exportación | Puede exceder cantidad pactada | 🔴 CRÍTICA |
| Historial de cambios de rol | No se registra automáticamente | 🟡 ALTA |
| Auditoría de actualizaciones | No hay trazabilidad completa | 🟡 ALTA |

---

## V. PLAN DE ACCIÓN RECOMENDADO

### Fase 1: CRÍTICA (Implementación obligatoria)
- ✍️ Crear 4 funciones escalares
- ✍️ Crear 5 procedimientos almacenados
- ✍️ Crear 4 triggers críticos: `trg_actualizar_inventario_recibo`, `trg_bono_especialidad`, `trg_validar_contrato`, `trg_prevent_delete_socio_activo`

### Fase 2: IMPORTANTE (Auditoría y reportes)
- ✍️ Crear 3 triggers de auditoría: `trg_auditoria_empleados`, `trg_historial_rol`, `trg_log_precios`
- ✍️ Crear 7 vistas (iniciar con v_saldo_bodegas y v_pagos_pendientes)

### Fase 3: DATOS DE PRUEBA
- ✍️ Insertar datos semilla (cooperativas, empleados, socios, productores, terrenos, evaluaciones, recibos, contratos, etc.)
- ✍️ Validar que todas las vistas retornen datos no vacíos

### Fase 4: VALIDACIÓN
- ✍️ Ejecutar 10 consultas de análisis (requeridas en sección V del enunciado)
- ✍️ Verificar auditoría, historial y trazabilidad

---

## VI. RESUMEN DE ARCHIVOS GENERADOS

| Archivo | Contenido | Ubicación |
|---------|----------|-----------|
| `mapeo_postgresql.sql` | DDL (tablas, enums, índices) | `/Sql/mapeo_postgresql.sql` |
| `diagrama_tablas_mermaid.mmd` | ER Mermaid (visual) | `/Docs/diagrama_tablas_mermaid.mmd` |
| `diagrama_tablas_dbdiagram.dbml` | DBML para dbdiagram.io | `/Docs/diagrama_tablas_dbdiagram.dbml` |
| **FALTA:** `funciones_escalares.sql` | Funciones PL/pgSQL | `/Sql/` |
| **FALTA:** `procedimientos_almacenados.sql` | Procedimientos PL/pgSQL | `/Sql/` |
| **FALTA:** `triggers.sql` | Triggers PL/pgSQL | `/Sql/` |
| **FALTA:** `vistas.sql` | 7 Vistas SQL | `/Sql/` |
| **FALTA:** `datos_semilla.sql` | Datos de prueba | `/Sql/` |
| **FALTA:** `consultas_analisis.sql` | 10 Consultas análisis | `/Sql/` |

---

## VII. CONCLUSIÓN

**Estado Actual:** ✅ Estructura de base de datos completamente definida (100% tablas, índices, enums)

**Estado Requerido:** ❌ Lógica de negocio y vistas (0% funciones, procedimientos, triggers, vistas)

**Cobertura Funcional:** 43% completada; **57% aún por implementar**

**Recomendación:** Proceder inmediatamente con la Fase 1 para que el sistema sea operacional. Las omisiones actuales harían que el sistema fuera **no funcional en producción**.

---

*Análisis completado: 1 de mayo de 2026*
