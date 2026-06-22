# Ejemplos de consultas y referencia rápida

Este documento resume operadores y sentencias SQL agrupadas por uso, consideraciones prácticas, un apéndice compacto de tipos de datos y una colección de consultas importantes ordenadas por prioridad ("de cajón"). Para ejemplos ejecutables, véase [Sql/ejemplos_consultas.sql](Sql/ejemplos_consultas.sql).

**Índice rápido**
- **Comunes:** SELECT, JOIN (INNER/LEFT/RIGHT), WHERE, GROUP BY, HAVING, ORDER BY, LIMIT, agregaciones (COUNT, SUM, AVG), DISTINCT
- **Útiles/Avanzadas:** WITH (CTE), Window functions (ROW_NUMBER, RANK, LAG), EXISTS, Subconsultas correlacionadas, CASE, COALESCE, CAST, INSERT ... ON CONFLICT
- **Especiales/menos usadas:** CROSS JOIN, FULL OUTER JOIN, FILTER, LATERAL, generate_series, JSONB ops, ARRAY ops

---

## Operadores y sentencias (agrupadas)

### Comunes (usar a diario)
- SELECT — recuperar columnas/filas.
- JOIN (INNER): combinar filas compartiendo claves.
- LEFT JOIN: incluir filas de la izquierda aunque no haya coincidencia.
- WHERE: filtrar filas según condición booleana.
- GROUP BY: agrupar para agregaciones (usar con agregaciones y HAVING).
- HAVING: filtrar grupos después de agregación.
- ORDER BY / LIMIT / OFFSET: ordenar y paginar.
- DISTINCT: eliminar duplicados.
- COUNT / SUM / AVG / MIN / MAX: funciones agregadas.

### Muy útiles (mejoran legibilidad y potencia)
- WITH (CTE): dividir consultas complejas en partes legibles y reutilizables.
- Window functions: cálculos por partición sin colapsar filas (ej. ROW_NUMBER, LAG, LEAD).
- EXISTS / NOT EXISTS: chequear existencia (más eficiente que IN en subconsultas grandes).
- Subconsultas correlacionadas: poderosas pero costosas si no se indexa bien.
- CASE: lógica condicional en SELECT/ORDER.
- COALESCE / NULLIF: manejo explícito de NULLs.
- CAST / ::tipo: conversiones explícitas.

### Avanzadas / especializadas
- LATERAL JOIN: ejecutar subconsulta por cada fila del lado izquierdo.
- FILTER en agregaciones: condiciones dentro de agregados.
- JSONB operators: almacenar y consultar datos semiestructurados.
- ARRAY_AGG / unnest: agrupar valores en arrays y expandirlos.
- generate_series: generar series numéricas/temporales para pruebas.

---

## Consideraciones importantes
- Indexes: apoyar las condiciones en WHERE, JOIN y ORDER BY con índices apropiados.
- Evitar SELECT * en producción: seleccionar columnas explícitas reduce I/O y problemas de acoplamiento.
- NULLs: tener cuidado con comparaciones; usar COALESCE o IS NULL/IS NOT NULL.
- IN vs EXISTS: para subconsultas grandes, preferir EXISTS; IN puede materializar y ser lento.
- Agrupaciones: incluir en GROUP BY todas las columnas no agregadas; usar CTEs para simplificar.
- Transacciones: probar cambios dentro de BEGIN ... ROLLBACK para validar sin persistir (como en `Sql/pruebas_unitarias.sql`).
- Seguridad: filtrar datos según roles y evitar SQL dinámico sin parametrizar.
- Prepared statements / parámetros: usar cuando ejecutes la misma consulta repetidamente para ahorro de planificación.
- EXPLAIN / EXPLAIN ANALYZE: siempre usar para optimizar consultas problemáticas.

---

## Apéndice compacto: Tipos de datos frecuentes (ejemplos)
- Enteros: `INTEGER`, `BIGINT` (ej. id autoincrementales). Use `SERIAL`/`IDENTITY` con precaución.
- Numéricos: `NUMERIC(12,2)` o `DECIMAL` para montos monetarios.
- Texto: `VARCHAR(n)` para longitudes delimitadas, `TEXT` para contenido variable.
- Fechas y tiempos: `DATE`, `TIMESTAMP WITH TIME ZONE` (usar TZ para eventos globales).
- Booleano: `BOOLEAN` (true/false).
- UUID: `UUID` para identificadores distribuidos.
- JSONB: `JSONB` para datos semiestructurados y consultas indexables con GIN.
- Arrays: `text[]`, `integer[]` para colecciones simples.

---

## Consultas imprescindibles (ordenadas por prioridad)

1) Recuperar fila por PK (consulta de cajón)

```sql
SELECT *
FROM contratos
WHERE contrato_id = 123;
```

2) Lista paginada ordenada (para APIs)

```sql
SELECT contrato_id, cliente_nombre, fecha_inicio
FROM contratos
WHERE estado = 'activo'
ORDER BY fecha_inicio DESC
LIMIT 25 OFFSET 0;
```

3) Join básico (INNER) — combinar datos relacionados

```sql
SELECT s.socio_id, s.nombre, t.terreno_id, t.area
FROM socios s
JOIN terrenos t ON t.socio_id = s.socio_id
WHERE s.activo = true;
```

4) Left join (mostrar todo el principal aunque no haya hijos)

```sql
SELECT e.empleado_id, e.nombre, m.rol
FROM empleados e
LEFT JOIN empleados_roles m ON m.empleado_id = e.empleado_id;
```

5) Agregación por grupo (resumen de temporada)

```sql
SELECT temporada, COUNT(*) AS lotes, SUM(peso_kg) AS total_kg, AVG(puntuacion_cup) AS avg_score
FROM lotes
GROUP BY temporada
HAVING SUM(peso_kg) > 1000
ORDER BY temporada;
```

6) CTE para pasos intermedios (claridad y reutilización)

```sql
WITH pagos_recientes AS (
  SELECT contrato_id, SUM(monto) AS pagado
  FROM pagos
  WHERE fecha >= current_date - interval '30 days'
  GROUP BY contrato_id
)
SELECT c.contrato_id, c.monto_total, pr.pagado
FROM contratos c
LEFT JOIN pagos_recientes pr USING (contrato_id);
```

7) Window function: ranking y acumulados

```sql
SELECT socio_id, fecha, monto,
  SUM(monto) OVER (PARTITION BY socio_id ORDER BY fecha) AS acumulado,
  ROW_NUMBER() OVER (PARTITION BY socio_id ORDER BY fecha DESC) AS rn
FROM pagos
WHERE fecha >= date_trunc('year', current_date);
```

8) EXISTS para chequear relaciones (eficiente)

```sql
SELECT s.*
FROM socios s
WHERE EXISTS (
  SELECT 1 FROM contratos c WHERE c.socio_id = s.socio_id AND c.estado = 'activo'
);
```

9) Upsert (INSERT ... ON CONFLICT) — insertar o actualizar

```sql
INSERT INTO inventario(lote_id, peso_kg)
VALUES (42, 125.5)
ON CONFLICT (lote_id) DO UPDATE SET peso_kg = EXCLUDED.peso_kg;
```

10) Llamar a un procedure dentro de transacción (ejemplo de pruebas)

```sql
BEGIN;
CALL sp_registrar_recibo( p_contrato_id := 12, p_monto := 500.00 );
-- SELECTs de verificación aquí
ROLLBACK; -- en pruebas mantener DB limpia
```

11) Explicar plan de ejecución (perfilar)

```sql
EXPLAIN ANALYZE
SELECT s.socio_id, COUNT(*) FROM socios s JOIN contratos c USING (socio_id) GROUP BY s.socio_id;
```

---

Si quieres, puedo:
- Añadir enlaces directos desde cada ejemplo a la línea correspondiente en `Sql/ejemplos_consultas.sql`.
- Generar una versión reducida en español/inglés para impresión.

---

## Tablas comunes por dominio (patrón y propósito)
Estas tablas son habituales en sistemas de gestión como el de la práctica. Lista breve con propósito y columnas típicas.

- **Recursos Humanos (RRHH)**
  - Tablas: `empleados`, `roles`, `empleados_roles`, `nominas`, `asistencias`
  - Propósito: gestionar personal, roles, pago y control de asistencia.
  - Columnas comunes: `id`, `nombre`, `fecha_ingreso`, `estado`, `salario`, `created_at`, `updated_at`, `created_by`.

- **Facturación / Finanzas**
  - Tablas: `clientes`, `facturas`, `factura_lineas`, `pagos`, `impuestos`, `cuentas_por_cobrar`
  - Propósito: emitir facturas, registrar cobros y gestionar saldos.
  - Buenas prácticas: `monto_total NUMERIC`, `moneda`, `estado` (emitida/pagada/cancelada), índices por `cliente_id`, `fecha`.

- **Contratos / Comercial**
  - Tablas: `contratos`, `contrato_items`, `renovaciones`, `pagos` (vinculados)
  - Propósito: modelar acuerdos con clientes/proveedores y su cronograma de pagos.
  - Consideración: controlar saldo, fechas de vencimiento y FK hacia clientes/servicios.

- **Inventario / Logística**
  - Tablas: `productos`, `bodegas`, `stock`, `movimientos_inventario`, `proveedores`
  - Propósito: seguimiento de existencias, entradas/salidas y ubicaciones.
  - Columnas típicas: `producto_id`, `bodega_id`, `cantidad`, `tipo_movimiento`, `fecha`, `documento_ref`.

- **Calidad / Lotes (específico del dominio café)**
  - Tablas: `lotes`, `muestras_calidad`, `control_calidad`, `trazabilidad`
  - Propósito: trazabilidad, registros de cata y decisiones (venta/exportación).

- **Auditoría y logs**
  - Tablas: `audit_log`, `event_logs`
  - Propósito: registrar cambios importantes (usuario, operación, tabla, old/new, timestamp).
  - Recomendación: usar `JSONB` para almacenar `old_values`/`new_values` y `created_by` como `VARCHAR` con `current_user`.

- **Seguridad / Usuarios**
  - Tablas: `users`, `user_roles`, `permissions`, `api_keys`
  - Propósito: control de acceso y autenticación.
  - Notas: evitar almacenar contraseñas en texto; usar hashing y salting fuera de la DB o con extensiones seguras.

- **Catálogos y referencias**
  - Tablas: `paises`, `monedas`, `estados`, `tipos_documento`
  - Propósito: valores estáticos o infrecuentes que facilitan integridad referencial.

### Recomendaciones de diseño comunes
- Prefija claves PK con `_id` y usa `BIGINT` si esperas crecimiento masivo.
- Agrega `created_at`/`updated_at` y `created_by` para auditoría; usa triggers si quieres automatizar timestamps.
- Normaliza hasta un punto práctico; evita joins excesivos en consultas críticas de rendimiento.
- Define FKs y constraints para mantener integridad; añade índices en columnas usadas por JOIN/WHERE/ORDER.
- Usa tablas de historial (audit) o `temporal tables` para cambios críticos en lugar de UPDATE destructivo.

