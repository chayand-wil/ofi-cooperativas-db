
municipios
id INT
nombre VARCHAR(100)
departamento VARCHAR(100)
created_at DATETIME
updated_at DATETIME

roles
id INT
nombre VARCHAR(60)
descripcion VARCHAR(255)
created_at DATETIME
updated_at DATETIME

cooperativas
id INT
nombre VARCHAR(150)
municipio_id INT -- municipios
direccion VARCHAR(255)
telefono VARCHAR(20)
correo VARCHAR(120)
activa TINYINT(1)
created_at DATETIME
updated_at DATETIME


productores
id INT
nombre VARCHAR(100)
apellido VARCHAR(100)
dpi VARCHAR(20)
nit VARCHAR(20)
telefono VARCHAR(20)
municipio_id INT -- municipios
aldea VARCHAR(100)
fecha_registro DATE
es_socio TINYINT(1)
created_at DATETIME
updated_at DATETIME


socios
id INT
productor_id INT -- productores
cooperativa_id INT -- cooperativas
fecha_ingreso_socio DATE
tipo_asociacion tipo_asociacion_enum
estado_membresia estado_membresia_enum
created_at DATETIME
updated_at DATETIME


empleados
id INT
codigo VARCHAR(20)
nombre VARCHAR(100)
apellido VARCHAR(100)
dpi VARCHAR(20)
nit VARCHAR(20)
telefono VARCHAR(20)
direccion VARCHAR(255)
fecha_ingreso DATE
salario_base DECIMAL(10,2)
rol_id INT -- roles
cooperativa_id INT -- cooperativas
num_colegiado VARCHAR(40)
tipo_licencia VARCHAR(10)
num_licencia VARCHAR(30)
estado estado_empleado_enum
created_at DATETIME
updated_at DATETIME


historial_roles
id INT
empleado_id INT -- empleados
rol_id INT -- roles
fecha_inicio DATE
fecha_fin DATE
created_at DATETIME
updated_at DATETIME


auditoria_empleados
id INT
empleado_id INT -- empleados
campo_modificado VARCHAR(60)
valor_anterior TEXT
valor_nuevo TEXT
usuario_bd INT -- empleados
fecha_cambio DATETIME

 

tipos_insumo
id INT
nombre tipo_insumo_enum
descripcion VARCHAR(255)
created_at DATETIME
updated_at DATETIME


terrenos
id INT
codigo VARCHAR(30)
nombre VARCHAR(150)
productor_id INT -- productores
municipio_id INT -- municipios
aldea VARCHAR(100)
altitud_msnm DECIMAL(7,2)
area_estimada_cuerdas DECIMAL(8,2)
area_calculada_cuerdas DECIMAL(8,4)
created_at DATETIME
updated_at DATETIME


entregas_insumos
id INT
socio_id INT -- socios
terreno_id INT -- terrenos
tipo_insumo_id INT -- tipos_insumo
cantidad DECIMAL(10,2)
unidad_medida VARCHAR(30)
fecha_entrega DATE
responsable_id INT -- empleados
observaciones TEXT
created_at DATETIME
updated_at DATETIME


esquineros_terreno
id INT
terreno_id INT -- terrenos
numero_orden TINYINT
coord_x DECIMAL (15,8)
coord_y DECIMAL (15,8)
created_at DATETIME
updated__at DATETIME

variedades_cafe
id INT
nombre VARCHAR(60)
created_at DATETIME
updated_at DATETIME


evaluaciones_tecnicas
id INT
terreno_id INT -- terrenos
tecnico_id INT -- empleados
supervisor_id INT -- empleados
fecha_evaluacion DATE
plantas_por_cuerda SMALLINT
edad_cafetal_anios TINYINT
variedad_id INT -- variedades_cafe
observaciones_suelo TEXT
porcentaje_pendiente DECIMAL(5,2)
puntuacion_tecnica DECIMAL(5,2)
estado estado_evaluacion_enum
comentario_supervisor TEXT
fecha_decision DATE
foto_url VARCHAR(500)
created_at DATETIME
updated_at DATETIME



visitas_tecnicas
id INT
gerente_id INT -- empleados
tecnico_id INT -- empleados
fecha_programada DATE
fecha_real_ejecucion DATE
estado estado_visita_enum
observaciones_generales TEXT
created_at DATETIME
updated_at DATETIME


visita_terrenos
id INT
visita_id INT -- visitas_tecnicas
terreno_id INT -- terrenos
tipo_aplicacion tipo_aplicacion_enum
producto VARCHAR(100)
dosis_recomendada VARCHAR(100)
instrucciones TEXT
hallazgos TEXT
actividades_realizadas TEXT
created_at DATETIME
updated_at DATETIME



bodegas
id INT
codigo VARCHAR(20)
nombre VARCHAR(150)
cooperativa_id INT -- cooperativas
es_central TINYINT(1)
capacidad_qq DECIMAL(10,2)
bodeguero_id INT -- empleados
created_at DATETIME
updated_at DATETIME




exportaciones
id INT
numero VARCHAR(30)
contrato_id INT
bodega_origen_id INT -- bodegas
transportista_id INT -- empleados
vehiculo_id INT --  activos
autorizador_id INT -- empleados
fecha_despacho DATE
quintales_exportados DECIMAL(10,2)
num_contenedor VARCHAR(50)
puerto_salida VARCHAR(100)
created_at DATETIME
updated_at DATETIME


activos
id INT
codigo VARCHAR(30)
descripcion VARCHAR(255)
categoria categoria_activo_enum
fecha_adquisicion DATE
valor_compra DECIMAL(12,2)
estado estado_activo_enum
cooperativa_id INT -- cooperativas
responsable_id INT -- empleados
observaciones TEXT
created_at DATETIME
updated_at DATETIME





lotes_procesamiento
id INT
codigo VARCHAR(30)
recibo_id INT -- recibos
created_at DATETIME
updated_at DATETIME


clasificaciones_lote
id INT
lote_id INT -- lotes_procesamiento
clasificacion_id INT -- clasificaciones_cafe
cantidad_qq DECIMAL(10,2)
fecha_clasificacion DATE
created_at DATETIME
updated_at DATETIME



empresas_extranjeras
id INT
nombre VARCHAR(150)
pais VARCHAR(100)
ciudad VARCHAR(100)
contacto VARCHAR(150)
correo VARCHAR(120)
telefono VARCHAR(30)
activa TINYINT(1)
created_at DATETIME
updated_at DATETIME


contratos_exportacion
id INT
numero VARCHAR(30)
empresa_id INT -- empresas_extranjeras
fecha_firma DATE
fecha_entrega_est DATE
qq_totales_pactados DECIMAL(10,2)
precio_usd_quintal DECIMAL(10,2)
estado estado_contrato_enum
observaciones TEXT
created_at DATETIME
updated_at DATETIME



clasificaciones_cafe
id INT
nombre clasificacion_cafe_enum
descripcion VARCHAR(255)
created_at DATETIME
updated_at DATETIME


inventario_cafe
id INT
bodega_id INT -- bodegas
tipo_cafe_id INT -- tipos_cafe
clasificacion_id INT -- clasificaciones_cafe
cantidad_qq DECIMAL(10,2)
ultima_actualizacion DATETIME
created_at DATETIME
updated_at DATETIME


turnos_descarga
id INT
recibo_id INT -- recibos
cargador_id INT -- empleados
sacos_descargados SMALLINT
hora_inicio TIME
hora_fin TIME
created_at DATETIME
updated_at DATETIME


secado
id INT
lote_id INT -- lotes_procesamiento
operador_id INT -- empleados
metodo metodo_secado_enum
temperatura_c DECIMAL(5,2)
dias_empleados TINYINT
humedad_final_pct DECIMAL(5,2)
fecha_inicio DATE
fecha_fin DATE
created_at DATETIME
updated_at DATETIME


clasificaciones_lote
id INT
lote_id INT -- lotes_procesamiento
clasificacion_id INT -- clasificaciones_cafe
cantidad_qq DECIMAL(10,2)
fecha_clasificacion DATE
created_at DATETIME
updated_at DATETIME

beneficiado_humedo
id INT
lote_id INT -- lotes_procesamiento
operador_id INT --  empleados
fecha DATE
volumen_entrada_qq DECIMAL(10,2)
merma_kg DECIMAL(10,2)
observaciones TEXT
created_at DATETIME
updated_at DATETIME

beneficiado_seco
id INT
lote_id INT -- lotes_procesamiento
operador_id INT -- empleados
fecha DATE
qq_pergamino_entrada DECIMAL(10,2)
qq_oro_resultado DECIMAL(10,2)
porcentaje_rendimiento DECIMAL(5,2)
observaciones TEXT
created_at DATETIME
updated_at DATETIME


tipos_cafe
id INT
nombre tipo_cafe_enum
descripcion VARCHAR(255)
created_at DATETIME
updated_at DATETIME


contrato_detalle
id INT
contrato_id INT -- contratos_exportacion
tipo_cafe_id INT -- tipos_cafe
clasificacion_id INT -- clasificaciones_cafe
cantidad_qq DECIMAL(10,2)
created_at DATETIME
updated_at DATETIME






movimientos_inventario
id INT
bodega_id INT
tipo_cafe_id INT
clasificacion_id INT
tipo_movimiento ENUM(...)
cantidad_qq DECIMAL(10,2)
referencia_id INT
responsable_id INT
fecha DATETIME
created_at DATETIME
updated_at DATETIME



precios_cafe
id INT
tipo_cafe_id INT -- tipos_cafe
precio_quintal DECIMAL(10,2)
fecha_vigencia DATE
fecha_fin DATE
created_at DATETIME
updated_at DATETIME


log_precios
id INT
precio_id INT -- precios_cafe
tipo_cafe_id INT -- tipos_cafe
precio_anterior DECIMAL(10,2)
precio_nuevo DECIMAL(10,2)
variacion_abs DECIMAL(10,2)
variacion_pct DECIMAL(6,2)
usuario_bd INT -- empleados
fecha_cambio DATETIME





bonos_especialidad_config
id INT
puntaje_min DECIMAL(5,2)
puntaje_max DECIMAL(5,2)
bono_quintal DECIMAL(10,2)
temporada_inicio DATE
temporada_fin DATE
created_at DATETIME
updated_at DATETIME



bonos_especialidad
id INT
recibo_id INT -- recibos
config_bono_id INT -- bonos_especialidad_config
quintales DECIMAL(10,2)
bono_por_quintal DECIMAL(10,2)
monto_total_bono DECIMAL(12,2)
pagado TINYINT(1)
created_at DATETIME
updated_at DATETIME


recibos
id INT
numero VARCHAR(20)
bodega_id INT -- bodegas
productor_id INT -- productores
bodeguero_id INT -- empleados
supervisor_id INT   -- empleados
tipo_cafe_id INT -- tipos_cafe
peso_bruto_qq DECIMAL(10,2)
peso_neto_qq DECIMAL(10,2)
fecha_recibo DATE
hora_recibo TIME
created_at DATETIME
updated_at DATETIME



control_calidad
id INT 
recibo_id INT -- recibos
responsable_id INT -- empleados
porcentaje_humedad DECIMAL(5,2)
rendimiento_estimado DECIMAL(5,2)
defectos TEXT
puntaje_taza DECIMAL(5,2)
es_especialidad TINYINT(1)
fecha_evaluacion DATE
created_at DATETIME
updated_at DATETIME


facturas_compra
id INT
numero VARCHAR(20)
recibo_id INT -- recibos
contador_id INT -- empleados
fecha_factura DATE
quintales_netos DECIMAL(10,2)
precio_unitario DECIMAL(10,2)
monto_total DECIMAL(12,2)
anticipo DECIMAL(12,2)
saldo_pagar DECIMAL(12,2)
forma_pago forma_pago_enum
banco VARCHAR(100)
num_cheque VARCHAR(50)
fecha_cheque DATE
estado estado_factura_enum
created_at DATETIME
updated_at DATETIME


traslados
id INT
numero VARCHAR(20) 
bodega_origen_id INT -- bodegas
bodega_destino_id INT -- bodegas
clasificacion_id INT -- clasificaciones_cafe
cantidad_qq DECIMAL(10,2)
transportista_id INT -- empleados
vehiculo_id INT -- activos
bodeguero_despacha_id INT -- empleados
bodeguero_recibe_id INT -- empleados
fecha_salida DATETIME
fecha_llegada DATETIME
nota_contable VARCHAR(255)
estado estado_traslado_enum
created_at DATETIME
updated_at DATETIME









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


