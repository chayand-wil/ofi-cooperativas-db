

# Práctica 2: OFI Cooperativas



---

## I. Contexto Empresarial

Olam Food Ingredients (OFI) es una empresa global que ofrece soluciones e ingredientes naturales de alta calidad, constituida como entidad independiente del Olam Group en el año 2020. Actualmente es un líder mundial en la provisión de ingredientes alimentarios tales como cacao, café, lácteos, frutos secos y especias.

OFI opera una red de cooperativas cafetaleras distribuidas en los municipios del departamento de Huehuetenango, Guatemala. Ante la necesidad de ampliar su sistema de información para la temporada de compra diciembre–mayo, se requiere diseñar e implementar un sistema de base de datos relacional que soporte la totalidad de los procesos operativos, contables y logísticos de la organización.

El sistema resultante debe ser robusto, trazable y auditado. Cada transacción relevante quedará registrada con el usuario responsable, la fecha de ejecución y el estado correspondiente. Toda tabla del modelo debe incluir columnas de auditoría: created_at TIMESTAMP DEFAULT NOW() y updated_at TIMESTAMP.


---

## II. Descripción de Módulos del Sistema


### 2.1 Gestión de Personal y Roles

La cooperativa administra una estructura jerárquica de empleados con los siguientes roles definidos: Gerente General, Supervisor, Técnico Agrónomo, Contador, Bodeguero, Transportista, Cargador y Administrador.

Cada empleado posee los atributos: código interno, nombre completo, número de DPI, NIT, fecha de ingreso, teléfono, dirección, salario base, estado (activo/inactivo) y rol asignado. Un empleado puede tener únicamente un rol activo a la vez; no obstante, el sistema deberá conservar el historial completo de cambios de rol, registrando la fecha de inicio y la fecha de fin de cada asignación.


**Restricciones específicas:**


- Todo transportista debe tener registrada su licencia de conducir, indicando tipo y número.
- Todo técnico agrónomo debe tener registrado su número de colegiado activo.
- El cargo de Gerente General es único; no puede haber más de un registro activo simultáneamente.


### 2.2 Socios y Productores

La cooperativa adquiere café de dos categorías de personas: socios formales y productores externos (denominados internamente "desconocidos" o “no socios”). Ambas categorías comparten los siguientes datos básicos: nombre completo, DPI, NIT, teléfono, municipio, aldea y fecha de registro en el sistema.

Los socios poseen adicionalmente: fecha de ingreso como socio, estado de membresía (activo, suspendido, inactivo), tipo de asociación (Tipo A, Tipo B o Tipo C, determinado por evaluación técnica) y elegibilidad para recibir beneficios de la cooperativa.


**Beneficios para socios:**

La cooperativa entrega insumos agrícolas a sus socios durante la época de invierno. Cada entrega de insumos deberá registrar los siguientes datos:


- Tipo de insumo: insecticida, fungicida, abono orgánico o almácigo (planta en crecimiento).
- Cantidad y unidad de medida.
- Fecha de entrega y empleado responsable de la misma.
- El terreno del socio al que están destinados los insumos.

El precio de compra de café a socios corresponde al precio base vigente incrementado en un 10%. El precio base se registra por fecha y tipo de café, y puede actualizarse durante el transcurso de la temporada.


### 2.3 Terrenos y Evaluaciones Técnicas

Previo a la aceptación de un productor como socio, los técnicos agrónomos de OFI realizan una evaluación formal de cada terreno postulado. Un socio puede ser propietario de uno o varios terrenos.


**Atributos del terreno:**


- Nombre o código identificador del terreno.
- Municipio y aldea donde se ubica.
- Altitud en metros sobre el nivel del mar.
- Área estimada expresada en cuerdas.
- Coordenadas de cada esquinero del terreno (mínimo tres esquineros): se almacenan el número de orden, la coordenada X y la coordenada Y en sistema UTM o GPS decimal. El área definitiva se calculará externamente mediante la fórmula de Gauss-Shoelace; el sistema únicamente almacenará el resultado obtenido.


**Atributos de la evaluación técnica:**


- Técnico agrónomo asignado y fecha de realización.
- Número de plantas por cuerda de terreno.
- Edad promedio del cafetal expresada en años.
- Variedad de café predominante: Bourbon, Caturra, Catuaí, Geisha, Typica u otra.
- Observaciones sobre tipo de suelo y porcentaje de pendiente.
- Puntuación técnica en escala de 0 a 100.
- Registro fotográfico: ruta de archivo o URL de las imágenes.
- Estado de la evaluación: pendiente, aprobada o rechazada.


**Flujo de aprobación:**

El técnico agrónomo crea el registro de evaluación, el cual queda en estado pendiente. Un supervisor revisa la evaluación y tiene la facultad de aprobarla o rechazarla, debiendo registrar un comentario justificativo en ambos casos. Únicamente las evaluaciones con estado aprobada permiten asociar el terreno a un socio activo y determinar su tipo de asociación (A, B o C).


### 2.4 Visitas Técnicas

El Gerente General de OFI tiene la facultad de agendar visitas técnicas a los terrenos de los socios. Una sola visita puede abarcar uno o varios terrenos.


**Datos de la visita:**


- Técnico agrónomo asignado.
- Fecha programada y fecha real de ejecución.
- Lista de terrenos a visitar durante la diligencia.
- Guía de instrucciones por terreno: tipo de aplicación (fertilización, control de plagas, poda, riego o muestreo de suelo), producto a aplicar, dosis recomendada y observaciones específicas.
- Estado de la visita: programada, en curso, completada o cancelada.
- Al completar la visita, el técnico deberá registrar los hallazgos y las actividades realizadas en cada terreno visitado.


### 2.5 Recepción y Compra de Café

La recepción y compra de café constituye la operación central del sistema durante la temporada diciembre–mayo.


**Tipos de café recibido:**


- Cereza: café con pulpa, recién cortado en campo.
- Pergamino húmedo: café despulpado pero aún sin secar.
- Pergamino seco: café listo para ingresar al proceso de beneficiado.


**Flujo de una entrega:**


1. El bodeguero registra la entrega indicando: fecha, hora, productor (socio o externo), tipo de café y peso bruto en quintales.
2. El supervisor asigna cargadores al turno de descarga de esa entrega. Por cada cargador se registra la cantidad de sacos descargados y las horas de inicio y fin del turno.
3. El contador emite una factura de compra con: número correlativo, fecha, datos del productor, quintales netos, precio unitario vigente (con el incremento del 10% si aplica), total a pagar y forma de pago (efectivo o cheque).
4. Si la forma de pago es cheque, se registran adicionalmente: banco emisor, número de cheque y fecha de emisión.
5. Si se ha entregado un anticipo previo, se registra el monto anticipado y la fecha, descontándolo del saldo final a liquidar.


**Control de calidad:**

Para cada recibo de café se toma una muestra. El técnico o bodeguero responsable registra:


- Porcentaje de humedad de la muestra.
- Rendimiento estimado en la conversión de pergamino a café oro.
- Defectos físicos encontrados en la muestra.
- Calificación como café de especialidad cuando el puntaje de taza sea igual o superior a 80 puntos en escala SCA. Los lotes que califiquen como especialidad generarán un bono adicional, el cual deberá quedar registrado de forma independiente al valor de la compra base.


### 2.6 Procesamiento y Clasificación

Una vez recibido el café, este pasa por distintas etapas de procesamiento. Cada etapa debe conservar la trazabilidad completa hacia el lote de origen.


**Etapas del proceso:**


- Beneficiado húmedo: comprende el despulpado, fermentado y lavado del café. Se registra fecha, operador, volumen procesado y merma obtenida.
- Secado: puede realizarse en patio de secado o mediante máquina secadora. Se registra el método empleado, temperatura si corresponde, días empleados y porcentaje de humedad final alcanzado.
- Beneficiado seco: proceso de trillado para obtener café oro (café verde). Se registra fecha, operador, quintales de pergamino que ingresan y quintales de café oro resultantes, así como el porcentaje de rendimiento.
- Clasificación: el café oro se clasifica por tamaño de grano, peso y color. Las clasificaciones disponibles son: Extra, Superior, Segunda, Tercera, Caracol, Peaberry y Descarte. Un mismo lote puede generar registros en múltiples clasificaciones, cada una con su respectiva cantidad en quintales.

La trazabilidad de cada lote deberá conservarse en su totalidad: terreno de origen, socio que realizó la entrega, fecha de recibo, y evolución a través de cada etapa de procesamiento hasta la exportación final.


### 2.7 Inventario y Bodegas


**Bodegas:**

Cada cooperativa dispone de al menos una bodega propia. Adicionalmente existe una bodega central ubicada en un municipio determinado. Los datos de cada bodega comprenden: código, nombre, municipio, capacidad máxima expresada en quintales y bodeguero responsable asignado.


**Inventario de café:**

El sistema mantiene el saldo actualizado de café existente en cada bodega, desglosado por tipo y clasificación. Todo movimiento de inventario —sea entrada por recibo, salida por traslado o salida por exportación— deberá registrarse con: fecha, tipo de movimiento, cantidad en quintales y empleado responsable.


**Traslados entre bodegas:**

Cuando se traslada café desde la bodega de una cooperativa hacia la bodega central, el sistema debe registrar:


- Bodega de origen y bodega de destino.
- Cantidad en quintales y clasificación del café trasladado.
- Transportista asignado y vehículo utilizado.
- Fecha de despacho y fecha de recepción.
- Bodeguero que autoriza el despacho y bodeguero que recibe en destino.
- Nota contable de respaldo asociada al traslado.


**Inventario de activos:**

La cooperativa lleva un registro de sus bienes con los siguientes datos: código del activo, descripción, categoría (vehículo, maquinaria, mobiliario, herramienta o infraestructura), fecha de adquisición, valor de compra, estado actual (en uso, en reparación o dado de baja), ubicación dentro de la organización y empleado responsable del bien.


### 2.8 Exportaciones y Contratos


**Registro de empresas extranjeras:**

La cooperativa mantiene un catálogo de las empresas a las cuales exporta café, con los datos: nombre de la empresa, país, ciudad, nombre del contacto, correo electrónico y teléfono.


**Contratos de exportación:**

Cada contrato suscrito con una empresa extranjera especifica: número de contrato, fecha de firma, empresa contratante, tipo de café, clasificación, cantidad pactada en quintales, precio acordado por quintal expresado en dólares estadounidenses (USD), fecha estimada de entrega y estado del contrato (vigente, cumplido o cancelado). Un mismo contrato puede contemplar múltiples tipos y clasificaciones de café.


**Exportaciones realizadas:**

Cada operación de exportación ejecutada deberá registrar: número de exportación, contrato al que corresponde, fecha de despacho, quintales exportados, transportista, vehículo, número de contenedor, puerto de salida y empleado que autoriza la operación.

Un contrato podrá cumplirse mediante múltiples exportaciones parciales. El sistema debe controlar en todo momento que la suma acumulada de quintales exportados no exceda la cantidad pactada en el contrato respectivo.


---

## III. Requerimientos Técnicos de Diseño


### 3.1 Diseño Lógico y Físico

6. Elaborar el DDL completo (instrucciones CREATE TABLE) observando los siguientes lineamientos:

	? Tipos de datos apropiados según la naturaleza de cada atributo

	? Restricciones declarativas: NOT NULL, UNIQUE, CHECK y DEFAULT en todos los casos que corresponda.

	? Definición explícita de todas las claves foráneas (FOREIGN KEY)

	Los cuales están definidos en el diagrama de tabla que se le ha compartido.


### 3.2 Vistas Requeridas

| No. | Nombre de la vista            | Descripción funcional |
|-----|-------------------------------|----------------------|
| 1   | v_resumen_temporada           | Total de quintales comprados por semana, desglosado por tipo de café y por categoría de productor (socio o externo). |
| 2   | v_saldo_bodegas               | Saldo actual de café almacenado en cada bodega, organizado por clasificación de grano. |
| 3   | v_socios_activos_terrenos     | Listado de socios activos indicando el número de terrenos aprobados y el área total acumulada en cuerdas. |
| 4   | v_pagos_pendientes            | Facturas de compra emitidas que presentan saldo pendiente de liquidación, una vez descontados los anticipos entregados. |
| 5   | v_contratos_avance            | Por cada contrato vigente: empresa, quintales pactados, quintales ya exportados, quintales pendientes y porcentaje de cumplimiento. |
| 6   | v_trazabilidad_lote           | Historial completo de un lote identificado por número: recibo, procesamiento, clasificación, traslados y exportación. |
| 7   | v_rendimiento_terrenos        | Por terreno: total de café entregado en la temporada, clasificaciones obtenidas y registro de si generó café de especialidad. |



### 3.3 Funciones Escalares
| Función | Descripción |
|--------|-------------|
| fn_precio_compra(p_productor_id, p_tipo_cafe, p_fecha) | Retorna el precio de compra aplicable: recupera el precio base vigente para el tipo de café en la fecha indicada y aplica el incremento del 10% si el productor es socio activo. |
| fn_area_terreno(p_terreno_id) | Calcula el área del terreno en cuerdas aplicando la fórmula de Gauss-Shoelace sobre las coordenadas de sus esquineros y actualiza el campo de área calculada en el registro correspondiente. |
| fn_saldo_contrato(p_contrato_id) | Retorna la cantidad de quintales pendientes de exportar en un contrato, calculada como la diferencia entre los quintales pactados y los ya exportados. |
| fn_clasificar_socio(p_evaluacion_id) | Determina el tipo de asociación según la puntuación técnica obtenida en la evaluación: Tipo A para puntajes >= 80, Tipo B para puntajes entre 60 y 79, y Tipo C para puntajes inferiores a 60. |
 


### 3.4 Procedimientos Almacenados

Se deberán implementar los siguientes cinco procedimientos en lenguaje PL/pgSQL:
| Procedimiento                 | Descripción |
|------------------------------|-------------|
| sp_registrar_recibo(...)     | Registra una nueva entrega de café: valida la existencia del productor, determina el precio de compra mediante fn_precio_compra, calcula el monto total, genera la factura y actualiza el inventario de la bodega receptora. Si el lote califica como café de especialidad, genera automáticamente el registro del bono correspondiente. |
| sp_trasladar_cafe(...)       | Valida la disponibilidad de saldo en la bodega de origen, registra el traslado inter-bodega, actualiza los inventarios de ambas bodegas involucradas y genera el asiento contable de respaldo. |
| sp_registrar_exportacion(...)| Verifica que los quintales a exportar no excedan el saldo disponible del contrato mediante fn_saldo_contrato, registra la exportación, descuenta el inventario de la bodega central y, si el saldo del contrato llega a cero, actualiza su estado a cumplido. |
| sp_agendar_visita(...)       | Crea el registro de la visita técnica y asigna los terrenos a visitar con sus respectivas instrucciones de aplicación. Valida que el técnico asignado no tenga otra visita programada en la misma fecha. |
| sp_aprobar_evaluacion(...)   | Registra la decisión del supervisor sobre una evaluación (aprobación o rechazo), incluyendo el comentario justificativo y la fecha. En caso de aprobación, invoca fn_clasificar_socio para determinar y actualizar el tipo de asociación del terreno evaluado. |



### 3.5 Triggers Requeridos

Se deberán implementar los siguientes siete triggers con la justificación de negocio que motiva cada uno:
| No. | Nombre                         | Evento / Tabla                          | Lógica de negocio |
|-----|--------------------------------|------------------------------------------|------------------|
| 1   | trg_auditoria_empleados        | AFTER UPDATE sobre empleados             | Registra en la tabla de auditoría: usuario de base de datos, fecha y hora de la modificación, nombre del campo modificado, valor anterior y valor nuevo. |
| 2   | trg_historial_rol              | BEFORE UPDATE sobre empleados            | Detecta cambios en el campo rol_id. Cuando se produce un cambio, cierra el registro activo en historial_roles asignándole fecha_fin = NOW() y crea un nuevo registro con la fecha de inicio del nuevo rol. |
| 3   | trg_validar_contrato           | BEFORE INSERT sobre exportaciones        | Invoca fn_saldo_contrato para el contrato referenciado. Si el saldo disponible es menor que la cantidad indicada en la nueva exportación, lanza una excepción descriptiva que impide la inserción. |
| 4   | trg_actualizar_inventario_recibo | AFTER INSERT sobre recibos             | Incrementa automáticamente el saldo de café en la bodega receptora, de acuerdo con el tipo de café y la cantidad en quintales del recibo recién insertado. |
| 5   | trg_bono_especialidad          | AFTER INSERT sobre control_calidad       | Evalúa si el puntaje de taza registrado es igual o superior a 80. En caso afirmativo, inserta de forma automática un registro en la tabla bonos_especialidad con el monto calculado según la tabla de bonos vigente para la temporada. |
| 6   | trg_prevent_delete_socio_activo| BEFORE DELETE sobre socios               | Verifica si el socio que se intenta eliminar tiene entregas de café registradas en la temporada activa. De ser así, lanza una excepción descriptiva que impide la eliminación. |
| 7   | trg_log_precios                | AFTER INSERT OR UPDATE sobre precios_cafe| Registra en la tabla log_precios el precio anterior, el precio nuevo, el usuario que realizó el cambio y la marca de tiempo, con el propósito de mantener un historial completo para auditoría contable. |


---

## IV. Casos de Prueba y Datos Semilla

El script de base de datos deberá incluir los siguientes conjuntos de datos de prueba, suficientes para verificar el correcto funcionamiento de todas las vistas, funciones, procedimientos y triggers implementados:

7. Un mínimo de tres cooperativas, cada una con su bodega propia, su bodeguero asignado y su supervisor responsable.

8. Un mínimo de diez empleados con roles distintos, incluyendo al menos dos técnicos agrónomos con número de colegiado y dos transportistas con licencia de conducir registrada.

9. Un mínimo de quince socios y cinco productores externos, con sus respectivos terrenos y evaluaciones en distintos estados de aprobación.

10. Registros de precios de café para los tipos cereza, pergamino húmedo y pergamino seco, correspondientes a la temporada diciembre–mayo.

11. Un mínimo de treinta recibos de compra distribuidos entre socios y productores externos, con sus controles de calidad asociados, incluyendo al menos cinco lotes calificados como café de especialidad.

12. Registros completos del proceso de beneficiado y clasificación para un mínimo de diez lotes.

13. Al menos dos contratos de exportación: uno que se cumpla en una única exportación y otro que se cumpla mediante dos exportaciones parciales.

14. Al menos tres traslados de café entre bodegas de cooperativa y la bodega central.

15. Volumen de datos suficiente para que las siete vistas definidas en la sección 3.3 retornen conjuntos de resultados no vacíos.


---

## V. Consultas SQL de Análisis

El estudiante deberá redactar y ejecutar las siguientes diez consultas de análisis. Cada consulta deberá funcionar correctamente sobre los datos semilla *creados/proporcionados* y demostrar el uso de al menos dos de los siguientes elementos: JOINs múltiples, subconsultas correlacionadas, funciones de agregación, expresiones CASE, CTEs (WITH) o HAVING con condiciones compuestas.

1. Ranking de socios por rentabilidad compuesta en la temporada activa: listar todos los socios activos mostrando el total de quintales entregados, el monto bruto pagado (precio base), el monto de bonos por especialidad, el monto total acumulado, y su posición de ranking dentro de su tipo de asociacion (Tipo A, B o C) utilizando RANK() particionada por tipo de asociacion y ordenada por monto total descendente.

2. Terrenos improductivos con evaluacion vigente: obtener el listado de terrenos con evaluacion aprobada en los ultimos dos anios, con al menos una visita tecnica completada, pero sin ningun recibo en la temporada activa. Incluir: nombre del terreno, municipio, tipo de asociacion del socio, fecha de la ultima visita completada y nombre del tecnico que la realizo.

3. Eficiencia del beneficiado por cooperativa y mes: para cada cooperativa y mes de la temporada, calcular el promedio del porcentaje de rendimiento pergamino a oro, total de quintales procesados, merma total acumulada, y una columna CASE que clasifique el rendimiento como Alto (>= 80%), Medio (70-79%) o Bajo (< 70%). Ordenar por cooperativa y mes.

4. Contratos en riesgo con proyeccion de deficit: listar contratos vigentes con fecha de entrega dentro de los proximos 30 dias y avance de exportacion inferior al 60% de los quintales pactados. Mostrar: numero de contrato, empresa, pais, quintales pactados, exportados, pendientes, porcentaje de cumplimiento y dias restantes. Incluir solo contratos con deficit mayor a 50 quintales.

5. Comparativa de productividad socios vs externos por tipo de cafe: usando una CTE, calcular por separado el promedio de quintales por recibo, precio promedio pagado y puntaje de taza promedio para socios y para externos, agrupado por tipo de cafe. En la consulta principal presentar ambos grupos lado a lado con un JOIN sobre la CTE e incluir la diferencia porcentual en precio promedio entre ambas categorias.

6. Trazabilidad financiera de lotes de especialidad: para cada lote con puntaje de taza >= 80 en la temporada activa, mostrar: numero de recibo, nombre del productor, terreno de origen, municipio, fecha de recibo, puntaje de taza, monto de compra base, monto del bono, clasificacion final obtenida en beneficiado, y si fue exportado: numero de exportacion, empresa de destino y pais. Para lotes no exportados mostrar NULL en las columnas de exportacion.

7. Carga laboral de cargadores por bodega: para cada cargador, listar numero de turnos en la temporada activa, total de sacos descargados, promedio de sacos por turno y promedio de horas trabajadas por turno (diferencia hora_fin - hora_inicio). Filtrar cargadores con mas de cinco turnos. Ordenar por total de sacos descendente e incluir la bodega donde opera con mayor frecuencia.

8. Impacto de variaciones de precio en pagos realizados: usando log_precios, identificar todos los cambios de precio en la temporada activa por tipo de cafe. Para cada cambio calcular precio anterior, precio nuevo, variacion absoluta y variacion porcentual. Cruzar con recibos realizados en el periodo posterior a cada cambio para determinar quintales comprados y monto total pagado bajo esa tarifa. Incluir solo tipos de cafe con al menos dos cambios de precio en la temporada.

9. Desempeno tecnico de agronomos con impacto en produccion: para cada tecnico activo calcular: numero de evaluaciones realizadas y aprobadas, tasa de aprobacion, visitas completadas, terrenos distintos visitados, total de quintales entregados por terrenos que el tecnico evaluo con aprobacion, y de esos quintales cuantos correspondieron a especialidad. Ordenar por total de quintales en terrenos evaluados de mayor a menor.

10. Reporte consolidado mensual de la bodega central: para la bodega central construir un reporte mensual con: total de quintales recibidos por traslados (desglosado por clasificacion), total de quintales despachados en exportaciones (desglosado por empresa de destino), saldo teorico acumulado al cierre de cada mes, y el transportista que movio mayor volumen ese mes en traslados y en exportaciones. Incluir solo meses con volumen total movilizado superior a 100 quintales.



---

## VI. Criterios

· Deberá entregar el Archivo DDL.sql, creando las tablas, vistas, funciones, procedimientos y triggers en el mismo archivo.

· Archivo Inserts.sql con sus datos semilla.

· Archivo Pruebas.sql (el archivo donde prueba sus vistas, funciones, métodos, triggers, etc.)

· PDF con análisis de su solución, preferentemente describa la construcción de sus vistas, funciones, métodos y triggers.

 
· Debe usar el Motor de base de datos PostgreSQL

· IMPORTANTE Los ENUMS en las tablas son los siguientes:  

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

· Ejemplo de uso:  
CREATE TABLE tipos_cafe (
	id SERIAL PRIMARY KEY,
	nombre tipo_cafe_enum NOT NULL UNIQUE,
	descripcion VARCHAR(255),
	created_at TIMESTAMP NOT NULL DEFAULT NOW(),
	updated_at TIMESTAMP NOT NULL DEFAULT NOW()
);
 
  
*guiarse en el diagrama de tablas por el dominio de las columnas de tipo ENUM, y asociarla con los bloques creados.*
 
**tipos_cafe**

- id INT
- nombre ENUM(...)
- descripcion VARCHAR(255)
- created_at DATETIME
- updated_at DATETIME


· En la tabla Municipio el Departamento es VARCHAR(100) ya que solo presiden en el departamento de Huehuetenango por lo tanto debe quedar como DEFAULT 'Huehuetenango'

· Los IDs en PostgreSQL van como SERIAL indicando que son incrementables, todos aquellos que no sean ids deben ser respetados en el diagrama de tablas.

· Las fechas con hora son guardadas como TIMESTAMP que en MYSQL es el DATETIME

· Las fechas sin hora se guardan como DATE

· *Tomar las demás consideraciones del diagrama de tablas al lenguaje POSTGRESQL.*


