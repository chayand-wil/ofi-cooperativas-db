# Mapeo DDL — ofi_cooperativas_p2 (PostgreSQL)

Resumen legible del archivo `Sql/mapeo_postgresql.sql` — estructura, tipos, tablas importantes, índices y recomendaciones prácticas.

**Propósito:** definir tipos enumerados, catálogos, tablas del dominio (personas, terrenos, recepción, procesamiento, inventario, exportación), auditoría e índices.

## Puntos clave (rápido)
- Tipos ENUM: varias definiciones para clasificar tipos de café, estados, tipos de movimientos, etc.
- Catálogos: municipios, roles, tipos de café, clasificaciones, variedades, empresas.
- Organización: cooperativas, bodegas, empleados y roles.
- Dominio principal: productores, socios, terrenos, visitas, evaluaciones, recibos, control de calidad, facturas.
- Procesamiento: lotes, beneficiado húmedo/seco, secado, clasificaciones.
- Inventario y movimientos: inventario_cafe, movimientos_inventario.
- Exportación y contratos: contratos_exportacion, contrato_detalle, exportaciones.
- Auditoría: auditoria_empleados, historial_roles, log_precios.
- Índices: creados para columnas usadas frecuentemente en JOIN/WHERE/ORDER.

## Enum y tipos usados (muestra)
- `tipo_cafe_enum`: 'cereza', 'pergamino_humedo', 'pergamino_seco', 'cafe_oro'
- `clasificacion_cafe_enum`: 'Extra', 'Superior', 'Segunda', 'Tercera', 'Caracol', 'Peaberry', 'Descarte'
- `tipo_insumo_enum`, `estado_empleado_enum`, `estado_membresia_enum`, `tipo_asociacion_enum`, etc.

## Tablas importantes (por dominio)
- Catálogos: `municipios`, `roles`, `tipos_cafe`, `clasificaciones_cafe`, `variedades_cafe`, `empresas_extranjeras`.
- Organización: `cooperativas`, `bodegas`, `empleados`.
- Personas y socios: `productores`, `socios`.
- Terrenos y evaluaciones: `terrenos`, `esquineros_terreno`, `evaluaciones_tecnicas`.
- Recepción y control: `recibos`, `control_calidad`, `facturas_compra`, `bonos_especialidad`.
- Procesamiento: `lotes_procesamiento`, `beneficiado_humedo`, `secado`, `beneficiado_seco`, `clasificaciones_lote`.
- Inventario/Movimientos: `inventario_cafe`, `movimientos_inventario`.
- Exportación: `contratos_exportacion`, `contrato_detalle`, `exportaciones`.
- Auditoría/logs: `historial_roles`, `auditoria_empleados`, `log_precios`.

## Consideraciones y recomendaciones
- Auditoría: los campos `usuario_bd` están pensados para guardar `current_user` (tipo `VARCHAR(100)`).
- Secuencias: si se insertan datos manualmente (scripts), ejecutar `SELECT setval(pg_get_serial_sequence('table','id'), MAX(id))` para sincronizar secuencias.
- Índices: revisar índices existentes y añadir según consultas reales (EXPLAIN ANALYZE para optimizar).
- Tipos numéricos: usar `NUMERIC/DECIMAL` para montos y `DECIMAL` para pesos con la precisión necesaria.
- Timestamps: `created_at`/`updated_at` por defecto con `NOW()`; considerar triggers para `updated_at` automáticos.
- Constraints: las FK y UNIQUE ya establecidas ayudan a mantener integridad; validar reglas de negocio adicionales con triggers.
- JSONB: usar en auditoría para `old_values`/`new_values` si se necesita más flexibilidad (en este DDL se usa TEXT para valores antiguos/nuevos).

## DDL completo
El bloque siguiente contiene el DDL completo tal como está en `Sql/mapeo_postgresql.sql`. Puedes ejecutarlo en psql o cargarlo desde el archivo original.

```sql
-- ============================================================================
-- DDL - OFI Cooperativas Database (PostgreSQL)
-- Mapeo de MySQL a PostgreSQL
-- ============================================================================

-- ============================================================================
-- 1. TIPOS ENUM
-- ============================================================================

CREATE TYPE tipo_cafe_enum AS ENUM ('cereza', 'pergamino_humedo', 'pergamino_seco', 'cafe_oro');
CREATE TYPE clasificacion_cafe_enum AS ENUM ('Extra', 'Superior', 'Segunda', 'Tercera', 'Caracol', 'Peaberry', 'Descarte');
CREATE TYPE tipo_insumo_enum AS ENUM ('insecticida', 'fungicida', 'abono_organico', 'almacigo');
CREATE TYPE estado_empleado_enum AS ENUM ('activo', 'inactivo');
CREATE TYPE estado_membresia_enum AS ENUM ('activo', 'suspendido', 'inactivo');
CREATE TYPE tipo_asociacion_enum AS ENUM ('A', 'B', 'C');
CREATE TYPE estado_evaluacion_enum AS ENUM ('pendiente', 'aprobada', 'rechazada');
CREATE TYPE estado_visita_enum AS ENUM ('programada', 'en_curso', 'completada', 'cancelada');
CREATE TYPE tipo_aplicacion_enum AS ENUM ('fertilizacion', 'control_plagas', 'poda', 'riego', 'muestreo_suelo');
CREATE TYPE forma_pago_enum AS ENUM ('efectivo', 'cheque');
CREATE TYPE estado_factura_enum AS ENUM ('pendiente', 'pagada');
CREATE TYPE tipo_movimiento_enum AS ENUM ('entrada_recibo', 'salida_traslado', 'entrada_traslado', 'salida_exportacion');
CREATE TYPE estado_traslado_enum AS ENUM ('en_transito', 'recibido', 'cancelado');
CREATE TYPE estado_contrato_enum AS ENUM ('vigente', 'cumplido', 'cancelado');
CREATE TYPE categoria_activo_enum AS ENUM ('vehiculo', 'maquinaria', 'mobiliario', 'herramienta', 'infraestructura');
CREATE TYPE estado_activo_enum AS ENUM ('en_uso', 'en_reparacion', 'dado_de_baja');
CREATE TYPE metodo_secado_enum AS ENUM ('patio', 'maquina');

-- ============================================================================
-- 2. TABLAS DE CATÁLOGOS Y CONFIGURACIÓN
-- ============================================================================

CREATE TABLE municipios (
    id SERIAL PRIMARY KEY,
    nombre VARCHAR(100) NOT NULL,
    departamento VARCHAR(100) NOT NULL DEFAULT 'Huehuetenango',
    created_at TIMESTAMP NOT NULL DEFAULT NOW(),
    updated_at TIMESTAMP NOT NULL DEFAULT NOW()
);

CREATE TABLE roles (
    id SERIAL PRIMARY KEY,
    nombre VARCHAR(60) NOT NULL UNIQUE,
    descripcion VARCHAR(255),
    created_at TIMESTAMP NOT NULL DEFAULT NOW(),
    updated_at TIMESTAMP NOT NULL DEFAULT NOW()
);

CREATE TABLE tipos_cafe (
    id SERIAL PRIMARY KEY,
    nombre tipo_cafe_enum NOT NULL UNIQUE,
    descripcion VARCHAR(255),
    created_at TIMESTAMP NOT NULL DEFAULT NOW(),
    updated_at TIMESTAMP NOT NULL DEFAULT NOW()
);

CREATE TABLE clasificaciones_cafe (
    id SERIAL PRIMARY KEY,
    nombre clasificacion_cafe_enum NOT NULL UNIQUE,
    descripcion VARCHAR(255),
    created_at TIMESTAMP NOT NULL DEFAULT NOW(),
    updated_at TIMESTAMP NOT NULL DEFAULT NOW()
);

CREATE TABLE tipos_insumo (
    id SERIAL PRIMARY KEY,
    nombre tipo_insumo_enum NOT NULL UNIQUE,
    descripcion VARCHAR(255),
    created_at TIMESTAMP NOT NULL DEFAULT NOW(),
    updated_at TIMESTAMP NOT NULL DEFAULT NOW()
);

CREATE TABLE variedades_cafe (
    id SERIAL PRIMARY KEY,
    nombre VARCHAR(60) NOT NULL UNIQUE,
    created_at TIMESTAMP NOT NULL DEFAULT NOW(),
    updated_at TIMESTAMP NOT NULL DEFAULT NOW()
);

CREATE TABLE empresas_extranjeras (
    id SERIAL PRIMARY KEY,
    nombre VARCHAR(150) NOT NULL,
    pais VARCHAR(100) NOT NULL,
    ciudad VARCHAR(100),
    contacto VARCHAR(150),
    correo VARCHAR(120),
    telefono VARCHAR(30),
    activa BOOLEAN NOT NULL DEFAULT TRUE,
    created_at TIMESTAMP NOT NULL DEFAULT NOW(),
    updated_at TIMESTAMP NOT NULL DEFAULT NOW()
);

CREATE TABLE bonos_especialidad_config (
    id SERIAL PRIMARY KEY,
    puntaje_min DECIMAL(5,2) NOT NULL,
    puntaje_max DECIMAL(5,2) NOT NULL,
    bono_quintal DECIMAL(10,2) NOT NULL,
    temporada_inicio DATE NOT NULL,
    temporada_fin DATE NOT NULL,
    created_at TIMESTAMP NOT NULL DEFAULT NOW(),
    updated_at TIMESTAMP NOT NULL DEFAULT NOW()
);

-- (El resto del DDL continúa tal cual en el archivo fuente)

```

---

Archivo fuente: [Sql/mapeo_postgresql.sql](Sql/mapeo_postgresql.sql)
