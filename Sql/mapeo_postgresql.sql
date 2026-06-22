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

-- ============================================================================
-- 3. TABLAS DE ESTRUCTURA ORGANIZACIONAL
-- ============================================================================

CREATE TABLE cooperativas (
    id SERIAL PRIMARY KEY,
    nombre VARCHAR(150) NOT NULL,
    municipio_id INT NOT NULL,
    direccion VARCHAR(255),
    telefono VARCHAR(20),
    correo VARCHAR(120),
    activa BOOLEAN NOT NULL DEFAULT TRUE,
    created_at TIMESTAMP NOT NULL DEFAULT NOW(),
    updated_at TIMESTAMP NOT NULL DEFAULT NOW(),
    FOREIGN KEY (municipio_id) REFERENCES municipios(id)
);

CREATE TABLE bodegas (
    id SERIAL PRIMARY KEY,
    codigo VARCHAR(20) NOT NULL UNIQUE,
    nombre VARCHAR(150) NOT NULL,
    cooperativa_id INT NOT NULL,
    es_central BOOLEAN NOT NULL DEFAULT FALSE,
    capacidad_qq DECIMAL(10,2) NOT NULL,
    bodeguero_id INT,
    created_at TIMESTAMP NOT NULL DEFAULT NOW(),
    updated_at TIMESTAMP NOT NULL DEFAULT NOW(),
    FOREIGN KEY (cooperativa_id) REFERENCES cooperativas(id)
);

-- ============================================================================
-- 4. TABLAS DE PERSONAS
-- ============================================================================

CREATE TABLE productores (
    id SERIAL PRIMARY KEY,
    nombre VARCHAR(100) NOT NULL,
    apellido VARCHAR(100) NOT NULL,
    dpi VARCHAR(20) NOT NULL UNIQUE,
    nit VARCHAR(20),
    telefono VARCHAR(20),
    municipio_id INT NOT NULL,
    aldea VARCHAR(100),
    fecha_registro DATE NOT NULL,
    es_socio BOOLEAN NOT NULL DEFAULT FALSE,
    created_at TIMESTAMP NOT NULL DEFAULT NOW(),
    updated_at TIMESTAMP NOT NULL DEFAULT NOW(),
    FOREIGN KEY (municipio_id) REFERENCES municipios(id)
);

CREATE TABLE empleados (
    id SERIAL PRIMARY KEY,
    codigo VARCHAR(20) NOT NULL UNIQUE,
    nombre VARCHAR(100) NOT NULL,
    apellido VARCHAR(100) NOT NULL,
    dpi VARCHAR(20) NOT NULL UNIQUE,
    nit VARCHAR(20),
    telefono VARCHAR(20),
    direccion VARCHAR(255),
    fecha_ingreso DATE NOT NULL,
    salario_base DECIMAL(10,2) NOT NULL,
    rol_id INT NOT NULL,
    cooperativa_id INT NOT NULL,
    num_colegiado VARCHAR(40),
    tipo_licencia VARCHAR(10),
    num_licencia VARCHAR(30),
    estado estado_empleado_enum NOT NULL DEFAULT 'activo',
    created_at TIMESTAMP NOT NULL DEFAULT NOW(),
    updated_at TIMESTAMP NOT NULL DEFAULT NOW(),
    FOREIGN KEY (rol_id) REFERENCES roles(id),
    FOREIGN KEY (cooperativa_id) REFERENCES cooperativas(id)
);

CREATE TABLE socios (
    id SERIAL PRIMARY KEY,
    productor_id INT NOT NULL,
    cooperativa_id INT NOT NULL,
    fecha_ingreso_socio DATE NOT NULL,
    tipo_asociacion tipo_asociacion_enum,
    estado_membresia estado_membresia_enum NOT NULL DEFAULT 'activo',
    created_at TIMESTAMP NOT NULL DEFAULT NOW(),
    updated_at TIMESTAMP NOT NULL DEFAULT NOW(),
    FOREIGN KEY (productor_id) REFERENCES productores(id),
    FOREIGN KEY (cooperativa_id) REFERENCES cooperativas(id),
    UNIQUE(productor_id, cooperativa_id)
);

-- Actualizar foreign key de bodegas después de crear empleados
ALTER TABLE bodegas ADD CONSTRAINT fk_bodegas_bodeguero 
    FOREIGN KEY (bodeguero_id) REFERENCES empleados(id);

-- ============================================================================
-- 5. TABLAS DE AUDITORÍA
-- ============================================================================

CREATE TABLE historial_roles (
    id SERIAL PRIMARY KEY,
    empleado_id INT NOT NULL,
    rol_id INT NOT NULL,
    fecha_inicio DATE NOT NULL,
    fecha_fin DATE,
    created_at TIMESTAMP NOT NULL DEFAULT NOW(),
    updated_at TIMESTAMP NOT NULL DEFAULT NOW(),
    FOREIGN KEY (empleado_id) REFERENCES empleados(id),
    FOREIGN KEY (rol_id) REFERENCES roles(id)
);

CREATE TABLE auditoria_empleados (
    id SERIAL PRIMARY KEY,
    empleado_id INT NOT NULL,
    campo_modificado VARCHAR(60) NOT NULL,
    valor_anterior TEXT,
    valor_nuevo TEXT,
    usuario_bd VARCHAR(100) NOT NULL,
    fecha_cambio TIMESTAMP NOT NULL DEFAULT NOW(),
    FOREIGN KEY (empleado_id) REFERENCES empleados(id),
    -- usuario_bd almacena el usuario de base de datos (current_user)
    CHECK (NULLIF(BTRIM(usuario_bd), '') IS NOT NULL)
);

-- ============================================================================
-- 6. TABLAS DE TERRENOS Y EVALUACIONES
-- ============================================================================

CREATE TABLE terrenos (
    id SERIAL PRIMARY KEY,
    codigo VARCHAR(30) NOT NULL UNIQUE,
    nombre VARCHAR(150) NOT NULL,
    productor_id INT NOT NULL,
    municipio_id INT NOT NULL,
    aldea VARCHAR(100),
    altitud_msnm DECIMAL(7,2),
    area_estimada_cuerdas DECIMAL(8,2),
    area_calculada_cuerdas DECIMAL(8,4),
    created_at TIMESTAMP NOT NULL DEFAULT NOW(),
    updated_at TIMESTAMP NOT NULL DEFAULT NOW(),
    FOREIGN KEY (productor_id) REFERENCES productores(id),
    FOREIGN KEY (municipio_id) REFERENCES municipios(id)
);

CREATE TABLE esquineros_terreno (
    id SERIAL PRIMARY KEY,
    terreno_id INT NOT NULL,
    numero_orden SMALLINT NOT NULL,
    coord_x DECIMAL(15,8) NOT NULL,
    coord_y DECIMAL(15,8) NOT NULL,
    created_at TIMESTAMP NOT NULL DEFAULT NOW(),
    updated_at TIMESTAMP NOT NULL DEFAULT NOW(),
    FOREIGN KEY (terreno_id) REFERENCES terrenos(id)
);

CREATE TABLE evaluaciones_tecnicas (
    id SERIAL PRIMARY KEY,
    terreno_id INT NOT NULL,
    tecnico_id INT NOT NULL,
    supervisor_id INT,
    fecha_evaluacion DATE NOT NULL,
    plantas_por_cuerda SMALLINT,
    edad_cafetal_anios SMALLINT,
    variedad_id INT,
    observaciones_suelo TEXT,
    porcentaje_pendiente DECIMAL(5,2),
    puntuacion_tecnica DECIMAL(5,2),
    estado estado_evaluacion_enum NOT NULL DEFAULT 'pendiente',
    comentario_supervisor TEXT,
    fecha_decision DATE,
    foto_url VARCHAR(500),
    created_at TIMESTAMP NOT NULL DEFAULT NOW(),
    updated_at TIMESTAMP NOT NULL DEFAULT NOW(),
    FOREIGN KEY (terreno_id) REFERENCES terrenos(id),
    FOREIGN KEY (tecnico_id) REFERENCES empleados(id),
    FOREIGN KEY (supervisor_id) REFERENCES empleados(id),
    FOREIGN KEY (variedad_id) REFERENCES variedades_cafe(id)
);

CREATE TABLE entregas_insumos (
    id SERIAL PRIMARY KEY,
    socio_id INT NOT NULL,
    terreno_id INT NOT NULL,
    tipo_insumo_id INT NOT NULL,
    cantidad DECIMAL(10,2) NOT NULL,
    unidad_medida VARCHAR(30),
    fecha_entrega DATE NOT NULL,
    responsable_id INT NOT NULL,
    observaciones TEXT,
    created_at TIMESTAMP NOT NULL DEFAULT NOW(),
    updated_at TIMESTAMP NOT NULL DEFAULT NOW(),
    FOREIGN KEY (socio_id) REFERENCES socios(id),
    FOREIGN KEY (terreno_id) REFERENCES terrenos(id),
    FOREIGN KEY (tipo_insumo_id) REFERENCES tipos_insumo(id),
    FOREIGN KEY (responsable_id) REFERENCES empleados(id)
);

-- ============================================================================
-- 7. TABLAS DE VISITAS TÉCNICAS
-- ============================================================================

CREATE TABLE visitas_tecnicas (
    id SERIAL PRIMARY KEY,
    gerente_id INT NOT NULL,
    tecnico_id INT NOT NULL,
    fecha_programada DATE NOT NULL,
    fecha_real_ejecucion DATE,
    estado estado_visita_enum NOT NULL DEFAULT 'programada',
    observaciones_generales TEXT,
    created_at TIMESTAMP NOT NULL DEFAULT NOW(),
    updated_at TIMESTAMP NOT NULL DEFAULT NOW(),
    FOREIGN KEY (gerente_id) REFERENCES empleados(id),
    FOREIGN KEY (tecnico_id) REFERENCES empleados(id)
);

CREATE TABLE visita_terrenos (
    id SERIAL PRIMARY KEY,
    visita_id INT NOT NULL,
    terreno_id INT NOT NULL,
    tipo_aplicacion tipo_aplicacion_enum,
    producto VARCHAR(100),
    dosis_recomendada VARCHAR(100),
    instrucciones TEXT,
    hallazgos TEXT,
    actividades_realizadas TEXT,
    created_at TIMESTAMP NOT NULL DEFAULT NOW(),
    updated_at TIMESTAMP NOT NULL DEFAULT NOW(),
    FOREIGN KEY (visita_id) REFERENCES visitas_tecnicas(id),
    FOREIGN KEY (terreno_id) REFERENCES terrenos(id)
);

-- ============================================================================
-- 8. TABLAS DE RECEPCIÓN Y CONTROL DE CALIDAD
-- ============================================================================

CREATE TABLE recibos (
    id SERIAL PRIMARY KEY,
    numero VARCHAR(20) NOT NULL UNIQUE,
    bodega_id INT NOT NULL,
    productor_id INT NOT NULL,
    bodeguero_id INT NOT NULL,
    supervisor_id INT,
    tipo_cafe_id INT NOT NULL,
    peso_bruto_qq DECIMAL(10,2) NOT NULL,
    peso_neto_qq DECIMAL(10,2),
    fecha_recibo DATE NOT NULL,
    hora_recibo TIME,
    created_at TIMESTAMP NOT NULL DEFAULT NOW(),
    updated_at TIMESTAMP NOT NULL DEFAULT NOW(),
    FOREIGN KEY (bodega_id) REFERENCES bodegas(id),
    FOREIGN KEY (productor_id) REFERENCES productores(id),
    FOREIGN KEY (bodeguero_id) REFERENCES empleados(id),
    FOREIGN KEY (supervisor_id) REFERENCES empleados(id),
    FOREIGN KEY (tipo_cafe_id) REFERENCES tipos_cafe(id)
);

CREATE TABLE turnos_descarga (
    id SERIAL PRIMARY KEY,
    recibo_id INT NOT NULL,
    cargador_id INT NOT NULL,
    sacos_descargados SMALLINT NOT NULL,
    hora_inicio TIME NOT NULL,
    hora_fin TIME NOT NULL,
    created_at TIMESTAMP NOT NULL DEFAULT NOW(),
    updated_at TIMESTAMP NOT NULL DEFAULT NOW(),
    FOREIGN KEY (recibo_id) REFERENCES recibos(id),
    FOREIGN KEY (cargador_id) REFERENCES empleados(id)
);

CREATE TABLE control_calidad (
    id SERIAL PRIMARY KEY,
    recibo_id INT NOT NULL,
    responsable_id INT NOT NULL,
    porcentaje_humedad DECIMAL(5,2),
    rendimiento_estimado DECIMAL(5,2),
    defectos TEXT,
    puntaje_taza DECIMAL(5,2),
    es_especialidad BOOLEAN NOT NULL DEFAULT FALSE,
    fecha_evaluacion DATE NOT NULL,
    created_at TIMESTAMP NOT NULL DEFAULT NOW(),
    updated_at TIMESTAMP NOT NULL DEFAULT NOW(),
    FOREIGN KEY (recibo_id) REFERENCES recibos(id),
    FOREIGN KEY (responsable_id) REFERENCES empleados(id)
);

CREATE TABLE facturas_compra (
    id SERIAL PRIMARY KEY,
    numero VARCHAR(20) NOT NULL UNIQUE,
    recibo_id INT NOT NULL,
    contador_id INT NOT NULL,
    fecha_factura DATE NOT NULL,
    quintales_netos DECIMAL(10,2) NOT NULL,
    precio_unitario DECIMAL(10,2) NOT NULL,
    monto_total DECIMAL(12,2) NOT NULL,
    anticipo DECIMAL(12,2) DEFAULT 0,
    saldo_pagar DECIMAL(12,2) NOT NULL,
    forma_pago forma_pago_enum NOT NULL,
    banco VARCHAR(100),
    num_cheque VARCHAR(50),
    fecha_cheque DATE,
    estado estado_factura_enum NOT NULL DEFAULT 'pendiente',
    created_at TIMESTAMP NOT NULL DEFAULT NOW(),
    updated_at TIMESTAMP NOT NULL DEFAULT NOW(),
    FOREIGN KEY (recibo_id) REFERENCES recibos(id),
    FOREIGN KEY (contador_id) REFERENCES empleados(id)
);

CREATE TABLE bonos_especialidad (
    id SERIAL PRIMARY KEY,
    recibo_id INT NOT NULL,
    config_bono_id INT NOT NULL,
    quintales DECIMAL(10,2) NOT NULL,
    bono_por_quintal DECIMAL(10,2) NOT NULL,
    monto_total_bono DECIMAL(12,2) NOT NULL,
    pagado BOOLEAN NOT NULL DEFAULT FALSE,
    created_at TIMESTAMP NOT NULL DEFAULT NOW(),
    updated_at TIMESTAMP NOT NULL DEFAULT NOW(),
    FOREIGN KEY (recibo_id) REFERENCES recibos(id),
    FOREIGN KEY (config_bono_id) REFERENCES bonos_especialidad_config(id)
);

-- ============================================================================
-- 9. TABLAS DE PROCESAMIENTO
-- ============================================================================

CREATE TABLE lotes_procesamiento (
    id SERIAL PRIMARY KEY,
    codigo VARCHAR(30) NOT NULL UNIQUE,
    recibo_id INT NOT NULL,
    created_at TIMESTAMP NOT NULL DEFAULT NOW(),
    updated_at TIMESTAMP NOT NULL DEFAULT NOW(),
    FOREIGN KEY (recibo_id) REFERENCES recibos(id)
);

CREATE TABLE beneficiado_humedo (
    id SERIAL PRIMARY KEY,
    lote_id INT NOT NULL,
    operador_id INT NOT NULL,
    fecha DATE NOT NULL,
    volumen_entrada_qq DECIMAL(10,2) NOT NULL,
    merma_kg DECIMAL(10,2),
    observaciones TEXT,
    created_at TIMESTAMP NOT NULL DEFAULT NOW(),
    updated_at TIMESTAMP NOT NULL DEFAULT NOW(),
    FOREIGN KEY (lote_id) REFERENCES lotes_procesamiento(id),
    FOREIGN KEY (operador_id) REFERENCES empleados(id)
);

CREATE TABLE secado (
    id SERIAL PRIMARY KEY,
    lote_id INT NOT NULL,
    operador_id INT NOT NULL,
    metodo metodo_secado_enum NOT NULL,
    temperatura_c DECIMAL(5,2),
    dias_empleados SMALLINT,
    humedad_final_pct DECIMAL(5,2),
    fecha_inicio DATE NOT NULL,
    fecha_fin DATE,
    created_at TIMESTAMP NOT NULL DEFAULT NOW(),
    updated_at TIMESTAMP NOT NULL DEFAULT NOW(),
    FOREIGN KEY (lote_id) REFERENCES lotes_procesamiento(id),
    FOREIGN KEY (operador_id) REFERENCES empleados(id)
);

CREATE TABLE beneficiado_seco (
    id SERIAL PRIMARY KEY,
    lote_id INT NOT NULL,
    operador_id INT NOT NULL,
    fecha DATE NOT NULL,
    qq_pergamino_entrada DECIMAL(10,2) NOT NULL,
    qq_oro_resultado DECIMAL(10,2) NOT NULL,
    porcentaje_rendimiento DECIMAL(5,2) NOT NULL,
    observaciones TEXT,
    created_at TIMESTAMP NOT NULL DEFAULT NOW(),
    updated_at TIMESTAMP NOT NULL DEFAULT NOW(),
    FOREIGN KEY (lote_id) REFERENCES lotes_procesamiento(id),
    FOREIGN KEY (operador_id) REFERENCES empleados(id)
);

CREATE TABLE clasificaciones_lote (
    id SERIAL PRIMARY KEY,
    lote_id INT NOT NULL,
    clasificacion_id INT NOT NULL,
    cantidad_qq DECIMAL(10,2) NOT NULL,
    fecha_clasificacion DATE NOT NULL,
    created_at TIMESTAMP NOT NULL DEFAULT NOW(),
    updated_at TIMESTAMP NOT NULL DEFAULT NOW(),
    FOREIGN KEY (lote_id) REFERENCES lotes_procesamiento(id),
    FOREIGN KEY (clasificacion_id) REFERENCES clasificaciones_cafe(id)
);

-- ============================================================================
-- 10. TABLAS DE INVENTARIO
-- ============================================================================

CREATE TABLE inventario_cafe (
    id SERIAL PRIMARY KEY,
    bodega_id INT NOT NULL,
    tipo_cafe_id INT NOT NULL,
    clasificacion_id INT NOT NULL,
    cantidad_qq DECIMAL(10,2) NOT NULL DEFAULT 0,
    ultima_actualizacion TIMESTAMP NOT NULL DEFAULT NOW(),
    created_at TIMESTAMP NOT NULL DEFAULT NOW(),
    updated_at TIMESTAMP NOT NULL DEFAULT NOW(),
    FOREIGN KEY (bodega_id) REFERENCES bodegas(id),
    FOREIGN KEY (tipo_cafe_id) REFERENCES tipos_cafe(id),
    FOREIGN KEY (clasificacion_id) REFERENCES clasificaciones_cafe(id),
    UNIQUE(bodega_id, tipo_cafe_id, clasificacion_id)
);

CREATE TABLE movimientos_inventario (
    id SERIAL PRIMARY KEY,
    bodega_id INT NOT NULL,
    tipo_cafe_id INT NOT NULL,
    clasificacion_id INT NOT NULL,
    tipo_movimiento tipo_movimiento_enum NOT NULL,
    cantidad_qq DECIMAL(10,2) NOT NULL,
    referencia_id INT,
    responsable_id INT NOT NULL,
    fecha TIMESTAMP NOT NULL DEFAULT NOW(),
    created_at TIMESTAMP NOT NULL DEFAULT NOW(),
    updated_at TIMESTAMP NOT NULL DEFAULT NOW(),
    FOREIGN KEY (bodega_id) REFERENCES bodegas(id),
    FOREIGN KEY (tipo_cafe_id) REFERENCES tipos_cafe(id),
    FOREIGN KEY (clasificacion_id) REFERENCES clasificaciones_cafe(id),
    FOREIGN KEY (responsable_id) REFERENCES empleados(id)
);

-- ============================================================================
-- 11. TABLAS DE TRASLADOS
-- ============================================================================

CREATE TABLE activos (
    id SERIAL PRIMARY KEY,
    codigo VARCHAR(30) NOT NULL UNIQUE,
    descripcion VARCHAR(255) NOT NULL,
    categoria categoria_activo_enum NOT NULL,
    fecha_adquisicion DATE NOT NULL,
    valor_compra DECIMAL(12,2) NOT NULL,
    estado estado_activo_enum NOT NULL DEFAULT 'en_uso',
    cooperativa_id INT NOT NULL,
    responsable_id INT,
    observaciones TEXT,
    created_at TIMESTAMP NOT NULL DEFAULT NOW(),
    updated_at TIMESTAMP NOT NULL DEFAULT NOW(),
    FOREIGN KEY (cooperativa_id) REFERENCES cooperativas(id),
    FOREIGN KEY (responsable_id) REFERENCES empleados(id)
);

CREATE TABLE traslados (
    id SERIAL PRIMARY KEY,
    numero VARCHAR(20) NOT NULL UNIQUE,
    bodega_origen_id INT NOT NULL,
    bodega_destino_id INT NOT NULL,
    clasificacion_id INT NOT NULL,
    cantidad_qq DECIMAL(10,2) NOT NULL,
    transportista_id INT NOT NULL,
    vehiculo_id INT NOT NULL,
    bodeguero_despacha_id INT NOT NULL,
    bodeguero_recibe_id INT NOT NULL,
    fecha_salida TIMESTAMP NOT NULL,
    fecha_llegada TIMESTAMP,
    nota_contable VARCHAR(255),
    estado estado_traslado_enum NOT NULL DEFAULT 'en_transito',
    created_at TIMESTAMP NOT NULL DEFAULT NOW(),
    updated_at TIMESTAMP NOT NULL DEFAULT NOW(),
    FOREIGN KEY (bodega_origen_id) REFERENCES bodegas(id),
    FOREIGN KEY (bodega_destino_id) REFERENCES bodegas(id),
    FOREIGN KEY (clasificacion_id) REFERENCES clasificaciones_cafe(id),
    FOREIGN KEY (transportista_id) REFERENCES empleados(id),
    FOREIGN KEY (vehiculo_id) REFERENCES activos(id),
    FOREIGN KEY (bodeguero_despacha_id) REFERENCES empleados(id),
    FOREIGN KEY (bodeguero_recibe_id) REFERENCES empleados(id)
);

-- ============================================================================
-- 12. TABLAS DE EXPORTACIÓN
-- ============================================================================

CREATE TABLE contratos_exportacion (
    id SERIAL PRIMARY KEY,
    numero VARCHAR(30) NOT NULL UNIQUE,
    empresa_id INT NOT NULL,
    fecha_firma DATE NOT NULL,
    fecha_entrega_est DATE NOT NULL,
    qq_totales_pactados DECIMAL(10,2) NOT NULL,
    precio_usd_quintal DECIMAL(10,2) NOT NULL,
    estado estado_contrato_enum NOT NULL DEFAULT 'vigente',
    observaciones TEXT,
    created_at TIMESTAMP NOT NULL DEFAULT NOW(),
    updated_at TIMESTAMP NOT NULL DEFAULT NOW(),
    FOREIGN KEY (empresa_id) REFERENCES empresas_extranjeras(id)
);

CREATE TABLE contrato_detalle (
    id SERIAL PRIMARY KEY,
    contrato_id INT NOT NULL,
    tipo_cafe_id INT NOT NULL,
    clasificacion_id INT NOT NULL,
    cantidad_qq DECIMAL(10,2) NOT NULL,
    created_at TIMESTAMP NOT NULL DEFAULT NOW(),
    updated_at TIMESTAMP NOT NULL DEFAULT NOW(),
    FOREIGN KEY (contrato_id) REFERENCES contratos_exportacion(id),
    FOREIGN KEY (tipo_cafe_id) REFERENCES tipos_cafe(id),
    FOREIGN KEY (clasificacion_id) REFERENCES clasificaciones_cafe(id)
);

CREATE TABLE exportaciones (
    id SERIAL PRIMARY KEY,
    numero VARCHAR(30) NOT NULL UNIQUE,
    contrato_id INT NOT NULL,
    bodega_origen_id INT NOT NULL,
    transportista_id INT NOT NULL,
    vehiculo_id INT NOT NULL,
    autorizador_id INT NOT NULL,
    fecha_despacho DATE NOT NULL,
    quintales_exportados DECIMAL(10,2) NOT NULL,
    num_contenedor VARCHAR(50),
    puerto_salida VARCHAR(100),
    created_at TIMESTAMP NOT NULL DEFAULT NOW(),
    updated_at TIMESTAMP NOT NULL DEFAULT NOW(),
    FOREIGN KEY (contrato_id) REFERENCES contratos_exportacion(id),
    FOREIGN KEY (bodega_origen_id) REFERENCES bodegas(id),
    FOREIGN KEY (transportista_id) REFERENCES empleados(id),
    FOREIGN KEY (vehiculo_id) REFERENCES activos(id),
    FOREIGN KEY (autorizador_id) REFERENCES empleados(id)
);

-- ============================================================================
-- 13. TABLAS DE PRECIOS
-- ============================================================================

CREATE TABLE precios_cafe (
    id SERIAL PRIMARY KEY,
    tipo_cafe_id INT NOT NULL,
    precio_quintal DECIMAL(10,2) NOT NULL,
    fecha_vigencia DATE NOT NULL,
    fecha_fin DATE,
    created_at TIMESTAMP NOT NULL DEFAULT NOW(),
    updated_at TIMESTAMP NOT NULL DEFAULT NOW(),
    FOREIGN KEY (tipo_cafe_id) REFERENCES tipos_cafe(id)
);

CREATE TABLE log_precios (
    id SERIAL PRIMARY KEY,
    precio_id INT,
    tipo_cafe_id INT NOT NULL,
    precio_anterior DECIMAL(10,2),
    precio_nuevo DECIMAL(10,2) NOT NULL,
    variacion_abs DECIMAL(10,2),
    variacion_pct DECIMAL(6,2),
    usuario_bd VARCHAR(100) NOT NULL,
    fecha_cambio TIMESTAMP NOT NULL DEFAULT NOW(),
    FOREIGN KEY (precio_id) REFERENCES precios_cafe(id),
    FOREIGN KEY (tipo_cafe_id) REFERENCES tipos_cafe(id),
    -- usuario_bd almacena el usuario de base de datos (current_user)
    CHECK (NULLIF(BTRIM(usuario_bd), '') IS NOT NULL)
);

-- ============================================================================
-- ÍNDICES
-- ============================================================================

CREATE INDEX idx_cooperativas_municipio ON cooperativas(municipio_id);
CREATE INDEX idx_productores_municipio ON productores(municipio_id);
CREATE INDEX idx_empleados_cooperativa ON empleados(cooperativa_id);
CREATE INDEX idx_empleados_rol ON empleados(rol_id);
CREATE INDEX idx_socios_productor ON socios(productor_id);
CREATE INDEX idx_socios_cooperativa ON socios(cooperativa_id);
CREATE INDEX idx_terrenos_productor ON terrenos(productor_id);
CREATE INDEX idx_terrenos_municipio ON terrenos(municipio_id);
CREATE INDEX idx_evaluaciones_terreno ON evaluaciones_tecnicas(terreno_id);
CREATE INDEX idx_evaluaciones_estado ON evaluaciones_tecnicas(estado);
CREATE INDEX idx_recibos_bodega ON recibos(bodega_id);
CREATE INDEX idx_recibos_productor ON recibos(productor_id);
CREATE INDEX idx_recibos_fecha ON recibos(fecha_recibo);
CREATE INDEX idx_control_calidad_recibo ON control_calidad(recibo_id);
CREATE INDEX idx_facturas_recibo ON facturas_compra(recibo_id);
CREATE INDEX idx_facturas_estado ON facturas_compra(estado);
CREATE INDEX idx_inventario_bodega ON inventario_cafe(bodega_id);
CREATE INDEX idx_traslados_origen ON traslados(bodega_origen_id);
CREATE INDEX idx_traslados_destino ON traslados(bodega_destino_id);
CREATE INDEX idx_traslados_estado ON traslados(estado);
CREATE INDEX idx_exportaciones_contrato ON exportaciones(contrato_id);
CREATE INDEX idx_contratos_estado ON contratos_exportacion(estado);
CREATE INDEX idx_precios_cafe ON precios_cafe(tipo_cafe_id);
CREATE INDEX idx_precios_vigencia ON precios_cafe(fecha_vigencia);
