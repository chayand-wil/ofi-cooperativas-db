# Documentación Técnica - OFI Cooperativas

## 1. Información de la Base de Datos

### Versión de PostgreSQL

- **Motor**: PostgreSQL 16.11 (Homebrew)
- **Nombre de la BD**: `ofi_cooperativas_practica2`
- **Codificación**: UTF-8
- **Fecha de Referencia**: 2026-05-01

---

## 2. Arquitectura de la Base de Datos

### 2.1 Tipos ENUM

La base de datos utiliza tipos enumerados para mantener integridad de datos:

```sql
-- Tipos de café en el proceso
CREATE TYPE tipo_cafe_enum AS ENUM 
  ('cereza', 'pergamino_humedo', 'pergamino_seco', 'cafe_oro');

-- Clasificaciones de calidad
CREATE TYPE clasificacion_cafe_enum AS ENUM 
  ('Extra', 'Superior', 'Segunda', 'Tercera', 'Caracol', 'Peaberry', 'Descarte');

-- Estados y categorías
CREATE TYPE estado_membresia_enum AS ENUM ('activo', 'suspendido', 'inactivo');
CREATE TYPE tipo_asociacion_enum AS ENUM ('A', 'B', 'C');
CREATE TYPE estado_evaluacion_enum AS ENUM ('pendiente', 'aprobada', 'rechazada');
CREATE TYPE estado_visita_enum AS ENUM ('programada', 'en_curso', 'completada', 'cancelada');
CREATE TYPE forma_pago_enum AS ENUM ('efectivo', 'cheque');
CREATE TYPE metodo_secado_enum AS ENUM ('patio', 'maquina');
```

### 2.2 Estructura de Tablas

La base de datos se organiza en 4 bloques principales:

#### **Bloque 1: Catálogos y Configuración**
- `municipios`: Municipios del departamento
- `roles`: Roles de empleados
- `tipos_cafe`: Tipos de café (estado en proceso)
- `clasificaciones_cafe`: Niveles de calidad
- `tipos_insumo`: Insumos agrícolas
- `empresas_extranjeras`: Empresas compradoras internacionales
- `precios_cafe`: Tabla de precios vigentes por tipo

#### **Bloque 2: Personal y Estructura Organizacional**
- `cooperativas`: Organizaciones cooperativas
- `empleados`: Personal de la cooperativa (con auditoría)
- `empleados_historial_rol`: Historial de cambios de rol
- `productores`: Agricultores (socios y externos)
- `socios`: Membresía de productores

#### **Bloque 3: Operaciones de Cosecha y Beneficiado**
- `bodegas`: Centros de acopio y almacenamiento
- `terrenos`: Parcelas productivas
- `esquineros_terreno`: Coordenadas de terrenos (cálculo de área)
- `recibos`: Entrada de café crudo
- `evaluaciones_tecnicas`: Evaluación de calidad de terrenos
- `visitas_tecnicas`: Visitas de supervisión
- `visita_terrenos`: Relación N:N entre visitas y terrenos
- `control_calidad`: Control de calidad por recibo
- `bonos_especialidad`: Bonificación por calidad excepcional
- `lotes_procesamiento`: Agrupación de café para procesamiento
- `beneficiado_humedo`: Etapa de despulpado
- `beneficiado_seco`: Etapa de secado
- `clasificaciones_lote`: Clasificación por lote procesado
- `inventario_cafe`: Stock vigente en bodegas

#### **Bloque 4: Comercialización y Exportación**
- `traslados`: Movimiento de café entre bodegas
- `contratos_exportacion`: Contratos con compradores externos
- `contrato_detalle`: Detalle de café por contrato
- `exportaciones`: Envíos de café
- `facturas_compra`: Facturas a productores
- `auditoria_empleados`: Registro de cambios en empleados

---

## 3. Funciones Escalares

### 3.1 `fn_precio_compra(p_productor_id INT, p_tipo_cafe_id INT, p_fecha DATE)`

**Propósito**: Calcula el precio de compra con ajuste por membresía.

**Lógica**:
- Obtiene el precio base vigente para el tipo de café en la fecha
- Si el productor es socio activo, suma 10% de bonificación
- Si no hay precio vigente, lanza excepción

**Retorno**: DECIMAL(10,2)

**Ejemplo**:
```sql
SELECT fn_precio_compra(1, 1, '2026-03-20'); 
-- Resultado: precio_base * 1.10 si es socio activo
```

### 3.2 `fn_area_terreno(p_terreno_id INT)`

**Propósito**: Calcula el área de un terreno usando la fórmula de Gauss-Shoelace.

**Lógica**:
- Valida mínimo 3 esquineros (coordenadas)
- Aplica fórmula poligonal: ½ × |Σ(x_i × y_{i+1} - x_{i+1} × y_i)|
- Actualiza columna `area_calculada_cuerdas` en tabla `terrenos`

**Retorno**: DECIMAL(12,4) en cuerdas

**Validaciones**:
- Terreno debe tener ≥ 3 esquineros

### 3.3 `fn_saldo_contrato(p_contrato_id INT)`

**Propósito**: Calcula quintales pendientes de entrega en un contrato.

**Lógica**:
- Obtiene total pactado del contrato
- Suma quintales exportados
- Diferencia = saldo pendiente

**Retorno**: DECIMAL(10,2)

### 3.4 `fn_clasificar_socio(p_socio_id INT)`

**Propósito**: Calcula índice de clasificación del socio (activo, moderado, inactivo).

**Lógica**:
- Suma entregas en temporada actual
- Suma pagos realizados
- Valida estado de membresía

**Retorno**: VARCHAR (categoría)

---

## 4. Procedimientos Almacenados

### 4.1 `sp_registrar_recibo(...)`

**Propósito**: Inserta un recibo de café crudo en bodega.

**Parámetros principales**:
- `p_productor_id`: ID del productor
- `p_bodega_id`: Bodega de recepción
- `p_tipo_cafe_id`: Tipo de café
- `p_peso_bruto_qq`, `p_peso_neto_qq`: Pesos en quintales
- `p_fecha_recibo`: Fecha del recibo

**Efectos**:
- Inserta en `recibos`
- Registra en `lotes_procesamiento` (agrupa automáticamente)
- Actualiza `inventario_cafe`
- Dispara triggers de auditoría

### 4.2 `sp_trasladar_cafe(...)`

**Propósito**: Traslada café entre bodegas.

**Parámetros principales**:
- `p_bodega_origen_id`, `p_bodega_destino_id`
- `p_clasificacion_id`: Clasificación del café
- `p_cantidad_qq`: Cantidad a trasladar
- `p_metodo_transporte`: Medio de transporte

**Efectos**:
- Crea registro en `traslados`
- Actualiza inventarios origen/destino
- Registra movimiento en `inventario_cafe`

### 4.3 `sp_registrar_exportacion(...)`

**Propósito**: Registra exportación de café al exterior.

**Parámetros principales**:
- `p_contrato_id`: Contrato asociado
- `p_cantidad_quintales`: Cantidad exportada
- `p_fecha_despacho`: Fecha de salida
- `p_destino_puerto`: Puerto de destino

**Efectos**:
- Crea registro en `exportaciones`
- Actualiza estado del contrato
- Registra en auditoría

### 4.4 `sp_agendar_visita(...)`

**Propósito**: Agenda una visita técnica a terrenos.

**Parámetros principales**:
- `p_tecnico_id`: ID del técnico responsable
- `p_terreno_id`: Terreno a visitar
- `p_fecha_programada`: Fecha de visita
- `p_motivo`: Razón de la visita

**Efectos**:
- Crea en `visitas_tecnicas`
- Asocia terrenos en `visita_terrenos`

### 4.5 `sp_aprobar_evaluacion(...)`

**Propósito**: Aprueba o rechaza evaluación técnica de terreno.

**Parámetros principales**:
- `p_evaluacion_id`: ID de evaluación
- `p_estado`: 'aprobada' o 'rechazada'
- `p_observaciones`: Notas de la decisión

**Efectos**:
- Actualiza `evaluaciones_tecnicas`
- Activa/desactiva terreno para cosecha
- Dispara trigger de auditoría

---

## 5. Triggers (Disparadores)

### 5.1 `trg_auditoria_empleados`

**Evento**: INSERT, UPDATE, DELETE en `empleados`

**Lógica**:
- Registra cambios en `auditoria_empleados`
- Captura: empleado_id, campo, valor_anterior, valor_nuevo, usuario, fecha

**Propósito**: Auditoría de cambios en personal

### 5.2 `trg_historial_rol`

**Evento**: UPDATE en `empleados` (campo `rol_id`)

**Lógica**:
- Inserta registro anterior en `empleados_historial_rol`
- Calcula duración en rol anterior

**Propósito**: Mantener historial de cambios de puesto

### 5.3 `trg_validar_contrato`

**Evento**: INSERT en `exportaciones`

**Lógica**:
- Valida que no se exporte más que lo pactado
- Calcula nuevo saldo
- Marca contrato como 'cumplido' si saldo = 0

**Propósito**: Garantizar cumplimiento de contratos

### 5.4 `trg_actualizar_inventario_recibo`

**Evento**: INSERT en `recibos`

**Lógica**:
- Actualiza `inventario_cafe` en la bodega receptora
- Incrementa cantidad en peso neto

**Propósito**: Stock en tiempo real

### 5.5 `trg_bono_especialidad`

**Evento**: INSERT en `control_calidad` (cuando `puntaje_taza` ≥ 85)

**Lógica**:
- Busca configuración de bono vigente
- Calcula monto: (puntaje - 85) × factor
- Inserta en `bonos_especialidad`

**Propósito**: Incentivo automático por calidad excepcional

### 5.6 `trg_prevent_delete_socio_activo`

**Evento**: DELETE en `socios` (donde `estado_membresia` = 'activo')

**Lógica**:
- Lanza excepción si intenta eliminar socio activo
- Solo permite eliminar socios suspendidos/inactivos

**Propósito**: Protección de datos críticos

### 5.7 `trg_log_precios`

**Evento**: INSERT, UPDATE en `precios_cafe`

**Lógica**:
- Registra cambio de precio
- Captura fecha_vigencia, tipo_cafe, precio anterior/nuevo

**Propósito**: Historial de variación de precios

---

## 6. Vistas Materializadas

### 6.1 `v_resumen_temporada`

**Propósito**: Resumen semanal de entregas por tipo de café y categoría de productor.

**Columnas**:
- `semana_inicio`: Inicio de semana (DATE)
- `tipo_cafe`: Tipo de café
- `categoria_productor`: 'socio' o 'externo'
- `total_recibos`: Cantidad de entregas
- `quintales_totales`: Sum(peso_neto_qq)

**Cálculo de Temporada**:
```
Si mes >= diciembre: 01/12 - 31/05 del siguiente año
Si mes < diciembre: 01/12 del año anterior - 31/05 del año actual
```

**Muestra de Salida**:

| Semana Inicio | Tipo Café | Categoría | Total Recibos | Quintales |
|---------------|-----------|-----------|---------------|-----------|
| 2025-12-01 | cereza | socio | 1 | 10.50 |
| 2025-12-01 | pergamino_humedo | socio | 1 | 11.50 |
| 2026-01-19 | pergamino_humedo | externo | 1 | 11.50 |

---

### 6.2 `v_saldo_bodegas`

**Propósito**: Inventario vigente en cada bodega por tipo y clasificación.

**Columnas**:
- `bodega_id`, `codigo_bodega`, `nombre_bodega`
- `cooperativa`: Cooperativa asociada
- `tipo_cafe`, `clasificacion`
- `cantidad_qq`: Stock en quintales
- `ultima_actualizacion`: TIMESTAMP

**Muestra de Salida**:

| Bodega | Código | Nombre | Cooperativa | Tipo | Clasificación | Cantidad | Actualización |
|--------|--------|--------|-------------|------|---|----------|---|
| 1 | BOD-01 | Bodega Centro 1 | Cooperativa Centro | cereza | Extra | 10.00 | 2026-05-01 11:25:51 |
| 4 | BOD-CENTRAL | Bodega Central Huehuetenango | Cooperativa Centro | pergamino_humedo | Superior | 95.00 | 2026-05-01 11:25:51 |

---

### 6.3 `v_socios_activos_terrenos`

**Propósito**: Socios con terrenos aprobados y área total acumulada.

**Columnas**:
- `socio_id`, `productor_id`, `productor`
- `tipo_asociacion`: A, B o C
- `cooperativa`
- `terrenos_aprobados`: COUNT con evaluación aprobada
- `area_total_cuerdas`: SUM del área

**Muestra de Salida**:

| Socio | Productor | Tipo | Cooperativa | Terrenos Aprobados | Área Total |
|-------|-----------|------|-------------|-------------------|-----------|
| 4 | Socio04 Apellido04 | A | Cooperativa Norte | 1 | 3.1 |
| 8 | Socio08 Apellido08 | B | Cooperativa Norte | 1 | 2.6 |

---

### 6.4 `v_pagos_pendientes`

**Propósito**: Facturas con saldo sin pagar.

**Columnas**:
- `factura_id`, `numero_factura`, `fecha_factura`
- `productor_id`, `productor`
- `monto_total`, `anticipo`, `saldo_pagar`
- `estado_pago`: 'pendiente' o 'liquidada'

**Registros**: 30 facturas, total saldo pendiente: Q 33,885.35

**Muestra de Salida**:

| Factura | Número | Fecha | Productor | Monto | Anticipo | Saldo | Estado |
|---------|--------|-------|-----------|-------|----------|-------|--------|
| 1 | FAC-001 | 2025-12-01 | Socio01 Apellido01 | 1270.50 | 0.00 | 1270.50 | pendiente |
| 7 | FAC-007 | 2025-12-25 | Socio07 Apellido07 | 1270.50 | 25.00 | 1245.50 | pendiente |

---

### 6.5 `v_contratos_avance`

**Propósito**: Avance de cumplimiento de contratos de exportación.

**Columnas**:
- `contrato_id`, `numero_contrato`
- `empresa`, `estado`
- `quintales_pactados`, `quintales_exportados`, `quintales_pendientes`
- `porcentaje_cumplimiento`
- `fecha_entrega_est`

**Muestra de Salida**:

| Contrato | Número | Empresa | Estado | Pactados | Exportados | % Cumpl. | Fecha Entrega |
|----------|--------|---------|--------|----------|-----------|----------|--------------|
| 1 | CON-001 | NordCoffee LLC | vigente | 100.00 | 100.00 | 100.00 | 2026-05-20 |
| 2 | CON-002 | AromaTrade GmbH | vigente | 150.00 | 70.00 | 46.67 | 2026-05-25 |

---

### 6.6 `v_trazabilidad_lote`

**Propósito**: Seguimiento completo de lote desde recepción hasta exportación.

**Columnas principales**:
- `lote_id`, `lote_codigo`, `recibo_numero`
- `fecha_recibo`, `productor`, `bodega_recepcion`
- `tipo_cafe`, `clasificacion`
- Hitos de proceso: beneficiado_humedo, secado, beneficiado_seco
- `traslado_numero`, `traslado_fecha_salida`
- `exportacion_numero`, `fecha_despacho`
- `contrato_numero`, `empresa_destino`

**Registros**: 10 lotes rastreables

**Muestra de Salida (resumen)**:

| Lote | Código | Recibo | Fecha | Productor | Tipo | Clasificación | Contrato | Empresa |
|------|--------|--------|-------|-----------|------|---|----------|---------|
| 1 | LOT-001 | REC-001 | 2025-12-01 | Socio01 Apellido01 | cereza | Extra | CON-002 | AromaTrade GmbH |
| 2 | LOT-002 | REC-002 | 2025-12-05 | Socio02 Apellido02 | pergamino_humedo | Superior | CON-001 | NordCoffee LLC |

---

### 6.7 `v_rendimiento_terrenos`

**Propósito**: Productividad de cada terreno en la temporada actual.

**Columnas**:
- `terreno_id`, `terreno_codigo`, `terreno_nombre`
- `municipio`, `productor_id`, `productor`
- `total_cafe_temporada_qq`: Café entregado en temporada actual
- `clasificaciones_obtenidas`: Tipos de clasificación logrados
- `genero_cafe_especialidad`: ¿Produjo café con puntaje ≥ 85?

**Muestra de Salida**:

| Terreno | Código | Municipio | Productor | QQ Temporada | Clasificación | Especialidad |
|---------|--------|-----------|-----------|------------|---|-------------|
| 1 | TER-01 | Huehuetenango | Socio01 Apellido01 | 21.00 | Extra | No |
| 3 | TER-03 | Cuilco | Socio03 Apellido03 | 25.00 | Segunda | Sí |

---

## 7. Consultas de Análisis

### 7.1 Consulta 1: Ranking de Socios por Rentabilidad

**Propósito**: Identificar socios más rentables por tipo de asociación.

**Lógica**:
- Filtra socios activos
- Suma quintales entregados en temporada vigente
- Suma monto pagado (bruto) + bonos especialidad
- Calcula ranking PARTITION BY tipo_asociación
- Ordena por monto descendente

**Muestra de Salida**:

| ID | Socio | Tipo | Quintales | Monto Bruto | Bonos | Total | Ranking |
|----|-------|------|-----------|-------------|-------|-------|---------|
| 4 | Socio04 Apellido04 | A | 27.00 | 3370.95 | 0.00 | 3370.95 | 1 |
| 5 | Socio05 Apellido05 | B | 29.00 | 2775.30 | 0.00 | 2775.30 | 1 |
| 3 | Socio03 Apellido03 | C | 25.00 | 2213.75 | 312.50 | 2526.25 | 1 |

**Insights**:
- Tipo A lidera con Socio04 (Q3,370.95)
- Socios 14 y 15 sin actividad (saldo = 0, ranking 5)
- Tipo C con bonificaciones activas (especialidad)

---

### 7.2 Consulta 2: Terrenos Improductivos

**Propósito**: Identificar terrenos aprobados sin entregas en temporada vigente.

**Lógica**:
- Filtra terrenos de socios activos
- Valida evaluación técnica aprobada (≤ 2 años)
- Valida última visita completada
- Excluye terrenos con recibos en temporada actual
- Identifica responsable técnico

**Muestra de Salida**:

| Terreno | Municipio | Tipo | Última Visita | Técnico |
|---------|-----------|------|---------------|---------|
| Parcela 14 | Chiantla | B | 2026-03-20 | Carlos Ruiz |
| Parcela 15 | Cuilco | C | 2026-03-20 | Carlos Ruiz |

**Acción recomendada**: Seguimiento a ambos terrenos por técnico Carlos Ruiz para investigar inactividad.

---

## 8. Orden de Inserción de Datos

### Fase 1: Catálogos (Sin dependencias)

```sql
INSERT INTO municipios (id, nombre, ...)
INSERT INTO roles (id, nombre, ...)
INSERT INTO tipos_cafe (id, nombre, ...)
INSERT INTO clasificaciones_cafe (id, nombre, ...)
INSERT INTO tipos_insumo (id, nombre, ...)
INSERT INTO variedades_cafe (id, nombre, ...)
INSERT INTO empresas_extranjeras (id, nombre, ...)
INSERT INTO bonos_especialidad_config (id, ...)
```

**Justificación**: Tablas de referencia sin claves foráneas.

---

### Fase 2: Estructura Organizacional (Dependen de Fase 1)

```sql
INSERT INTO cooperativas (id, nombre, ...)
INSERT INTO empleados (id, nombre, rol_id, cooperativa_id, ...)
INSERT INTO productores (id, nombre, ...)
INSERT INTO socios (id, productor_id, cooperativa_id, ...)
INSERT INTO precios_cafe (id, tipo_cafe_id, ...)
```

**Justificación**: Empleados necesitan cooperativas; socios necesitan productores.

---

### Fase 3: Operaciones Agrícolas (Dependen de Fase 2)

```sql
INSERT INTO bodegas (id, cooperativa_id, bodeguero_id, ...)
INSERT INTO terrenos (id, productor_id, municipio_id, ...)
INSERT INTO esquineros_terreno (id, terreno_id, ...)
INSERT INTO evaluaciones_tecnicas (id, terreno_id, ...)
INSERT INTO visitas_tecnicas (id, tecnico_id, ...)
INSERT INTO visita_terrenos (id, visita_id, terreno_id, ...)
```

**Justificación**: Terrenos necesitan productores; bodeguero debe existir.

---

### Fase 4: Procesamiento de Cosecha (Dependen de Fase 3)

```sql
INSERT INTO recibos (id, productor_id, bodega_id, tipo_cafe_id, ...)
INSERT INTO control_calidad (id, recibo_id, ...)
INSERT INTO bonos_especialidad (id, recibo_id, ...)
INSERT INTO lotes_procesamiento (id, recibo_id, ...)
INSERT INTO beneficiado_humedo (id, lote_id, ...)
INSERT INTO beneficiado_seco (id, lote_id, ...)
INSERT INTO clasificaciones_lote (id, lote_id, clasificacion_id, ...)
INSERT INTO inventario_cafe (id, bodega_id, tipo_cafe_id, ...)
```

**Justificación**: Recibos necesitan bodega; lotes necesitan recibos.

---

### Fase 5: Comercialización (Dependen de Fase 4)

```sql
INSERT INTO traslados (id, bodega_origen_id, bodega_destino_id, ...)
INSERT INTO contratos_exportacion (id, empresa_id, ...)
INSERT INTO contrato_detalle (id, contrato_id, tipo_cafe_id, ...)
INSERT INTO exportaciones (id, contrato_id, ...)
INSERT INTO facturas_compra (id, recibo_id, ...)
```

**Justificación**: Traslados y exportaciones necesitan inventario vigente.

---

### Estadísticas de Carga de Datos

| Tabla | Registros | Descripción |
|-------|-----------|-------------|
| municipios | 4 | Huehuetenango, Chiantla, Cuilco, La Democracia |
| cooperativas | 3 | Centro, Norte, Sur |
| empleados | 15 | Gerentes, técnicos, bodegueros |
| productores | 20 | Socios (15) + externos (5) |
| socios | 15 | Miembros activos |
| terrenos | 20 | Parcelas |
| evaluaciones_tecnicas | 20 | 1 por terreno |
| recibos | 30 | Entregas de café |
| control_calidad | 30 | Análisis de puntaje taza |
| lotes_procesamiento | 10 | Agrupaciones para procesamiento |
| beneficiado_humedo | 10 | Despulpado |
| beneficiado_seco | 10 | Secado |
| clasificaciones_lote | 10 | Clasificación final |
| contratos_exportacion | 2 | CON-001, CON-002 |
| exportaciones | 3 | Envíos realizados |
| traslados | 3 | Movimientos entre bodegas |
| facturas_compra | 30 | Pagos a productores |
| visitas_tecnicas | 20 | Supervisiones |

**Total de registros**: ~240 registros base

---

## 9. Validaciones y Restricciones

### Validaciones en Funciones
- Precio vigente obligatorio para calcular compra
- Mínimo 3 esquineros para cálculo de área
- No overcommit en exportación (no exportar > pactado)

### Restricciones en Triggers
- No eliminar socios activos (solo suspendidos/inactivos)
- No exportar más que lo pactado en contrato
- Bonificación automática solo si puntaje ≥ 85

### Índices Clave
- `idx_recibos_productor_fecha` (búsquedas por productor y rango)
- `idx_evaluaciones_terreno_estado` (filtrado por estado)
- `idx_exportaciones_contrato` (auditoría de contratos)

---

## 10. Integridad de Datos

### Relaciones Clave
- FK productores → socios (1:1 para membresía)
- FK terrenos → productores (N:1, varios terrenos por productor)
- FK recibos → bodega + tipo_cafe (N:N combinado)
- FK exportaciones → contratos (N:1)

### Ciclo de Vida de Café
```
Recibo (raw) → Beneficiado Húmedo → Secado → 
Beneficiado Seco → Clasificación → Traslado → Exportación
```

### Auditoría Completa
- Tabla `auditoria_empleados`: Todos los cambios en personal
- Tabla `empleados_historial_rol`: Cambios de puesto con timestamps
- Triggers en `precios_cafe`: Historial de variaciones

---

## 11. Consideraciones de Performance

### Queries Críticas Optimizadas

**Consulta 1 (Ranking)**:
- Usa CTE para temporada: evita recálculo
- PARTITION BY para evitar subconsultas anidadas
- Índice en `socios(estado_membresia)` recomendado

**Consulta 2 (Improductivos)**:
- Usa NOT EXISTS en lugar de LEFT JOIN (mejor con muchos recibos)
- Índice en `recibos(productor_id, fecha_recibo)` crítico

### Vistas Optimizadas

**`v_saldo_bodegas`**: O(n) con índices en FK
**`v_trazabilidad_lote`**: Usa LEFT JOINs en cascada (considerar materialización si lotes > 10K)

---

## 12. Próximos Pasos y Mejoras

1. **Materialización de Vistas**: Crear índices en `v_trazabilidad_lote` si hay >50K lotes
2. **Reporte de Desempeño**: Dashboard diario de vistas 1-7
3. **Alertas Automáticas**: Triggers para terrenos improductivos
4. **Integración de Exportación**: API para sincronizar con empresas compradoras

---

**Documento generado**: 2026-05-01  
**Base de datos**: ofi_cooperativas_practica2  
**PostgreSQL**: 16.11 (Homebrew)
