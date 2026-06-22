-- ============================================================================
-- OFI Cooperativas - Fase 1 Lógica de Negocio (PostgreSQL)
-- Incluye:

-- 3.0 Restricciones por rol: gerente unico, licencia transportista y colegiado tecnico.
CREATE OR REPLACE FUNCTION trg_fn_validar_rol_empleado()
RETURNS TRIGGER
LANGUAGE plpgsql
AS $$
DECLARE
    v_rol_nombre VARCHAR(60);
BEGIN
    SELECT r.nombre
      INTO v_rol_nombre
      FROM roles r
     WHERE r.id = NEW.rol_id;

    IF v_rol_nombre IS NULL THEN
        RAISE EXCEPTION 'Rol % no existe', NEW.rol_id;
    END IF;

    IF v_rol_nombre = 'gerente_general' AND NEW.estado = 'activo' THEN
        IF EXISTS (
            SELECT 1
              FROM empleados e
              JOIN roles r ON r.id = e.rol_id
             WHERE r.nombre = 'gerente_general'
               AND e.estado = 'activo'
               AND e.id <> COALESCE(NEW.id, 0)
        ) THEN
            RAISE EXCEPTION 'Solo puede existir un gerente_general activo';
        END IF;
    END IF;

    IF v_rol_nombre = 'transportista' THEN
        IF NULLIF(BTRIM(NEW.tipo_licencia), '') IS NULL
           OR NULLIF(BTRIM(NEW.num_licencia), '') IS NULL THEN
            RAISE EXCEPTION 'Transportista debe tener tipo_licencia y num_licencia';
        END IF;
    END IF;

    IF v_rol_nombre = 'tecnico_agronomo' THEN
        IF NULLIF(BTRIM(NEW.num_colegiado), '') IS NULL THEN
            RAISE EXCEPTION 'Tecnico agronomo debe tener num_colegiado';
        END IF;
    END IF;

    RETURN NEW;
END;
$$;

DROP TRIGGER IF EXISTS trg_validar_rol_empleado ON empleados;
CREATE TRIGGER trg_validar_rol_empleado
BEFORE INSERT OR UPDATE ON empleados
FOR EACH ROW
EXECUTE FUNCTION trg_fn_validar_rol_empleado();
--   1) Funciones escalares
--   2) Procedimientos almacenados
--   3) Triggers requeridos
--
-- Requisito: ejecutar primero Sql/mapeo_postgresql.sql
-- ============================================================================

-- ============================================================================
-- 1. FUNCIONES ESCALARES
-- ============================================================================

-- fn_precio_compra: precio vigente por tipo + 10% si productor es socio activo.
CREATE OR REPLACE FUNCTION fn_precio_compra(
    p_productor_id INT,
    p_tipo_cafe_id INT,
    p_fecha DATE
)
RETURNS DECIMAL(10,2)
LANGUAGE plpgsql
AS $$
DECLARE
    v_precio_base DECIMAL(10,2);
    v_es_socio_activo BOOLEAN;
BEGIN
    SELECT pc.precio_quintal
      INTO v_precio_base
      FROM precios_cafe pc
     WHERE pc.tipo_cafe_id = p_tipo_cafe_id
       AND pc.fecha_vigencia <= p_fecha
       AND (pc.fecha_fin IS NULL OR pc.fecha_fin >= p_fecha)
     ORDER BY pc.fecha_vigencia DESC, pc.id DESC
     LIMIT 1;

    IF v_precio_base IS NULL THEN
        RAISE EXCEPTION
            'No existe precio vigente para tipo_cafe_id=% en fecha=%',
            p_tipo_cafe_id, p_fecha;
    END IF;

    SELECT EXISTS(
        SELECT 1
          FROM socios s
         WHERE s.productor_id = p_productor_id
           AND s.estado_membresia = 'activo'
    )
      INTO v_es_socio_activo;

    IF v_es_socio_activo THEN
        RETURN ROUND(v_precio_base * 1.10, 2);
    END IF;

    RETURN ROUND(v_precio_base, 2);
END;
$$;


-- fn_area_terreno: aplica Gauss-Shoelace y actualiza area_calculada_cuerdas.
CREATE OR REPLACE FUNCTION fn_area_terreno(
    p_terreno_id INT
)
RETURNS DECIMAL(12,4)
LANGUAGE plpgsql
AS $$
DECLARE
    v_total_puntos INT;
    v_area DECIMAL(12,4);
BEGIN
    SELECT COUNT(*)
      INTO v_total_puntos
      FROM esquineros_terreno et
     WHERE et.terreno_id = p_terreno_id;

    IF v_total_puntos < 3 THEN
        RAISE EXCEPTION
            'El terreno % debe tener al menos 3 esquineros para calcular el área',
            p_terreno_id;
    END IF;

    WITH p AS (
        SELECT
            et.numero_orden,
            et.coord_x,
            et.coord_y,
            LEAD(et.coord_x) OVER (ORDER BY et.numero_orden) AS next_x,
            LEAD(et.coord_y) OVER (ORDER BY et.numero_orden) AS next_y,
            FIRST_VALUE(et.coord_x) OVER (ORDER BY et.numero_orden) AS first_x,
            FIRST_VALUE(et.coord_y) OVER (ORDER BY et.numero_orden) AS first_y
        FROM esquineros_terreno et
        WHERE et.terreno_id = p_terreno_id
    ), p_cerrado AS (
        SELECT
            coord_x,
            coord_y,
            COALESCE(next_x, first_x) AS nx,
            COALESCE(next_y, first_y) AS ny
        FROM p
    )
    SELECT ROUND(ABS(SUM((coord_x * ny) - (coord_y * nx))) / 2.0, 4)
      INTO v_area
      FROM p_cerrado;

    UPDATE terrenos
       SET area_calculada_cuerdas = v_area,
           updated_at = NOW()
     WHERE id = p_terreno_id;

    RETURN v_area;
END;
$$;


-- fn_saldo_contrato: pactado - exportado.
CREATE OR REPLACE FUNCTION fn_saldo_contrato(
    p_contrato_id INT
)
RETURNS DECIMAL(10,2)
LANGUAGE plpgsql
AS $$
DECLARE
    v_pactado DECIMAL(10,2);
    v_exportado DECIMAL(10,2);
    v_saldo DECIMAL(10,2);
BEGIN
    SELECT ce.qq_totales_pactados
      INTO v_pactado
      FROM contratos_exportacion ce
     WHERE ce.id = p_contrato_id;

    IF v_pactado IS NULL THEN
        RAISE EXCEPTION 'Contrato % no existe', p_contrato_id;
    END IF;

    SELECT COALESCE(SUM(e.quintales_exportados), 0)
      INTO v_exportado
      FROM exportaciones e
     WHERE e.contrato_id = p_contrato_id;

    v_saldo := ROUND(v_pactado - v_exportado, 2);

    IF v_saldo < 0 THEN
        RETURN 0;
    END IF;

    RETURN v_saldo;
END;
$$;


-- fn_clasificar_socio: A >=80, B 60-79, C <60.
CREATE OR REPLACE FUNCTION fn_clasificar_socio(
    p_evaluacion_id INT
)
RETURNS tipo_asociacion_enum
LANGUAGE plpgsql
AS $$
DECLARE
    v_puntaje DECIMAL(5,2);
BEGIN
    SELECT et.puntuacion_tecnica
      INTO v_puntaje
      FROM evaluaciones_tecnicas et
     WHERE et.id = p_evaluacion_id;

    IF v_puntaje IS NULL THEN
        RAISE EXCEPTION
            'Evaluación % no existe o no tiene puntuación técnica',
            p_evaluacion_id;
    END IF;

    IF v_puntaje >= 80 THEN
        RETURN 'A';
    ELSIF v_puntaje >= 60 THEN
        RETURN 'B';
    ELSE
        RETURN 'C';
    END IF;
END;
$$;


-- ============================================================================
-- 2. PROCEDIMIENTOS ALMACENADOS
-- ============================================================================

-- sp_registrar_recibo:
-- registra recibo, calcula factura y crea control de calidad opcional.
CREATE OR REPLACE PROCEDURE sp_registrar_recibo(
    p_numero_recibo VARCHAR(20),
    p_bodega_id INT,
    p_productor_id INT,
    p_bodeguero_id INT,
    p_supervisor_id INT,
    p_tipo_cafe_id INT,
    p_peso_bruto_qq DECIMAL(10,2),
    p_peso_neto_qq DECIMAL(10,2),
    p_fecha_recibo DATE,
    p_hora_recibo TIME,
    p_contador_id INT,
    p_forma_pago forma_pago_enum,
    p_anticipo DECIMAL(12,2) DEFAULT 0,
    p_banco VARCHAR(100) DEFAULT NULL,
    p_num_cheque VARCHAR(50) DEFAULT NULL,
    p_fecha_cheque DATE DEFAULT NULL,
    p_puntaje_taza DECIMAL(5,2) DEFAULT NULL,
    p_porcentaje_humedad DECIMAL(5,2) DEFAULT NULL,
    p_rendimiento_estimado DECIMAL(5,2) DEFAULT NULL,
    p_defectos TEXT DEFAULT NULL
)
LANGUAGE plpgsql
AS $$
DECLARE
    v_recibo_id INT;
    v_precio_unitario DECIMAL(10,2);
    v_monto_total DECIMAL(12,2);
    v_saldo_pagar DECIMAL(12,2);
    v_numero_factura VARCHAR(20);
BEGIN
    IF p_forma_pago = 'cheque' AND (p_banco IS NULL OR p_num_cheque IS NULL OR p_fecha_cheque IS NULL) THEN
        RAISE EXCEPTION 'Para forma de pago cheque debe indicar banco, num_cheque y fecha_cheque';
    END IF;

    INSERT INTO recibos (
        numero, bodega_id, productor_id, bodeguero_id, supervisor_id, tipo_cafe_id,
        peso_bruto_qq, peso_neto_qq, fecha_recibo, hora_recibo, created_at, updated_at
    ) VALUES (
        p_numero_recibo, p_bodega_id, p_productor_id, p_bodeguero_id, p_supervisor_id, p_tipo_cafe_id,
        p_peso_bruto_qq, p_peso_neto_qq, p_fecha_recibo, p_hora_recibo, NOW(), NOW()
    )
    RETURNING id INTO v_recibo_id;

    v_precio_unitario := fn_precio_compra(p_productor_id, p_tipo_cafe_id, p_fecha_recibo);
    v_monto_total := ROUND(COALESCE(p_peso_neto_qq, p_peso_bruto_qq) * v_precio_unitario, 2);
    v_saldo_pagar := ROUND(v_monto_total - COALESCE(p_anticipo, 0), 2);
    v_numero_factura := 'F-' || p_numero_recibo;

    INSERT INTO facturas_compra (
        numero, recibo_id, contador_id, fecha_factura,
        quintales_netos, precio_unitario, monto_total,
        anticipo, saldo_pagar, forma_pago,
        banco, num_cheque, fecha_cheque,
        estado, created_at, updated_at
    ) VALUES (
        v_numero_factura, v_recibo_id, p_contador_id, p_fecha_recibo,
        COALESCE(p_peso_neto_qq, p_peso_bruto_qq), v_precio_unitario, v_monto_total,
        COALESCE(p_anticipo, 0), v_saldo_pagar, p_forma_pago,
        p_banco, p_num_cheque, p_fecha_cheque,
        'pendiente', NOW(), NOW()
    );

    IF p_puntaje_taza IS NOT NULL
       OR p_porcentaje_humedad IS NOT NULL
       OR p_rendimiento_estimado IS NOT NULL
       OR p_defectos IS NOT NULL THEN
        INSERT INTO control_calidad (
            recibo_id, responsable_id, porcentaje_humedad, rendimiento_estimado,
            defectos, puntaje_taza, es_especialidad, fecha_evaluacion,
            created_at, updated_at
        ) VALUES (
            v_recibo_id, p_bodeguero_id, p_porcentaje_humedad, p_rendimiento_estimado,
            p_defectos, p_puntaje_taza,
            CASE WHEN COALESCE(p_puntaje_taza, 0) >= 80 THEN TRUE ELSE FALSE END,
            p_fecha_recibo, NOW(), NOW()
        );
    END IF;
END;
$$;


-- sp_trasladar_cafe:
-- valida saldo origen, registra traslado y actualiza inventario + movimientos.
CREATE OR REPLACE PROCEDURE sp_trasladar_cafe(
    p_numero VARCHAR(20),
    p_bodega_origen_id INT,
    p_bodega_destino_id INT,
    p_tipo_cafe_id INT,
    p_clasificacion_id INT,
    p_cantidad_qq DECIMAL(10,2),
    p_transportista_id INT,
    p_vehiculo_id INT,
    p_bodeguero_despacha_id INT,
    p_bodeguero_recibe_id INT,
    p_fecha_salida TIMESTAMP,
    p_nota_contable VARCHAR(255) DEFAULT NULL
)
LANGUAGE plpgsql
AS $$
DECLARE
    v_saldo_origen DECIMAL(10,2);
    v_traslado_id INT;
BEGIN
    SELECT ic.cantidad_qq
      INTO v_saldo_origen
      FROM inventario_cafe ic
     WHERE ic.bodega_id = p_bodega_origen_id
       AND ic.tipo_cafe_id = p_tipo_cafe_id
       AND ic.clasificacion_id = p_clasificacion_id;

    IF COALESCE(v_saldo_origen, 0) < p_cantidad_qq THEN
        RAISE EXCEPTION
            'Saldo insuficiente en bodega origen. Disponible=%, solicitado=%',
            COALESCE(v_saldo_origen, 0), p_cantidad_qq;
    END IF;

    INSERT INTO traslados (
        numero, bodega_origen_id, bodega_destino_id, clasificacion_id, cantidad_qq,
        transportista_id, vehiculo_id, bodeguero_despacha_id, bodeguero_recibe_id,
        fecha_salida, fecha_llegada, nota_contable, estado, created_at, updated_at
    ) VALUES (
        p_numero, p_bodega_origen_id, p_bodega_destino_id, p_clasificacion_id, p_cantidad_qq,
        p_transportista_id, p_vehiculo_id, p_bodeguero_despacha_id, p_bodeguero_recibe_id,
        p_fecha_salida, NULL, p_nota_contable, 'en_transito', NOW(), NOW()
    )
    RETURNING id INTO v_traslado_id;

    UPDATE inventario_cafe
       SET cantidad_qq = cantidad_qq - p_cantidad_qq,
           ultima_actualizacion = NOW(),
           updated_at = NOW()
     WHERE bodega_id = p_bodega_origen_id
       AND tipo_cafe_id = p_tipo_cafe_id
       AND clasificacion_id = p_clasificacion_id;

    INSERT INTO inventario_cafe (
        bodega_id, tipo_cafe_id, clasificacion_id, cantidad_qq,
        ultima_actualizacion, created_at, updated_at
    ) VALUES (
        p_bodega_destino_id, p_tipo_cafe_id, p_clasificacion_id, p_cantidad_qq,
        NOW(), NOW(), NOW()
    )
    ON CONFLICT (bodega_id, tipo_cafe_id, clasificacion_id)
    DO UPDATE SET
        cantidad_qq = inventario_cafe.cantidad_qq + EXCLUDED.cantidad_qq,
        ultima_actualizacion = NOW(),
        updated_at = NOW();

    INSERT INTO movimientos_inventario (
        bodega_id, tipo_cafe_id, clasificacion_id, tipo_movimiento,
        cantidad_qq, referencia_id, responsable_id, fecha, created_at, updated_at
    ) VALUES
    (
        p_bodega_origen_id, p_tipo_cafe_id, p_clasificacion_id, 'salida_traslado',
        p_cantidad_qq, v_traslado_id, p_bodeguero_despacha_id, NOW(), NOW(), NOW()
    ),
    (
        p_bodega_destino_id, p_tipo_cafe_id, p_clasificacion_id, 'entrada_traslado',
        p_cantidad_qq, v_traslado_id, p_bodeguero_recibe_id, NOW(), NOW(), NOW()
    );
END;
$$;


-- sp_registrar_exportacion:
-- valida contrato, descuenta inventario y cierra contrato al completar saldo.
CREATE OR REPLACE PROCEDURE sp_registrar_exportacion(
    p_numero VARCHAR(30),
    p_contrato_id INT,
    p_bodega_origen_id INT,
    p_transportista_id INT,
    p_vehiculo_id INT,
    p_autorizador_id INT,
    p_fecha_despacho DATE,
    p_quintales_exportados DECIMAL(10,2),
    p_tipo_cafe_id INT,
    p_clasificacion_id INT,
    p_num_contenedor VARCHAR(50) DEFAULT NULL,
    p_puerto_salida VARCHAR(100) DEFAULT NULL
)
LANGUAGE plpgsql
AS $$
DECLARE
    v_saldo_contrato DECIMAL(10,2);
    v_saldo_inventario DECIMAL(10,2);
    v_exportacion_id INT;
BEGIN
    v_saldo_contrato := fn_saldo_contrato(p_contrato_id);

    IF p_quintales_exportados > v_saldo_contrato THEN
        RAISE EXCEPTION
            'La exportación excede el saldo del contrato. Saldo=%, solicitado=%',
            v_saldo_contrato, p_quintales_exportados;
    END IF;

    SELECT ic.cantidad_qq
      INTO v_saldo_inventario
      FROM inventario_cafe ic
     WHERE ic.bodega_id = p_bodega_origen_id
       AND ic.tipo_cafe_id = p_tipo_cafe_id
       AND ic.clasificacion_id = p_clasificacion_id;

    IF COALESCE(v_saldo_inventario, 0) < p_quintales_exportados THEN
        RAISE EXCEPTION
            'Inventario insuficiente en bodega origen. Disponible=%, solicitado=%',
            COALESCE(v_saldo_inventario, 0), p_quintales_exportados;
    END IF;

    INSERT INTO exportaciones (
        numero, contrato_id, bodega_origen_id, transportista_id, vehiculo_id,
        autorizador_id, fecha_despacho, quintales_exportados,
        num_contenedor, puerto_salida, created_at, updated_at
    ) VALUES (
        p_numero, p_contrato_id, p_bodega_origen_id, p_transportista_id, p_vehiculo_id,
        p_autorizador_id, p_fecha_despacho, p_quintales_exportados,
        p_num_contenedor, p_puerto_salida, NOW(), NOW()
    )
    RETURNING id INTO v_exportacion_id;

    UPDATE inventario_cafe
       SET cantidad_qq = cantidad_qq - p_quintales_exportados,
           ultima_actualizacion = NOW(),
           updated_at = NOW()
     WHERE bodega_id = p_bodega_origen_id
       AND tipo_cafe_id = p_tipo_cafe_id
       AND clasificacion_id = p_clasificacion_id;

    INSERT INTO movimientos_inventario (
        bodega_id, tipo_cafe_id, clasificacion_id, tipo_movimiento,
        cantidad_qq, referencia_id, responsable_id, fecha, created_at, updated_at
    ) VALUES (
        p_bodega_origen_id, p_tipo_cafe_id, p_clasificacion_id, 'salida_exportacion',
        p_quintales_exportados, v_exportacion_id, p_autorizador_id, NOW(), NOW(), NOW()
    );

    IF fn_saldo_contrato(p_contrato_id) <= 0 THEN
        UPDATE contratos_exportacion
           SET estado = 'cumplido',
               updated_at = NOW()
         WHERE id = p_contrato_id;
    END IF;
END;
$$;


-- sp_agendar_visita:
-- crea visita y asigna terrenos, validando que no haya visita programada del técnico ese día.
CREATE OR REPLACE PROCEDURE sp_agendar_visita(
    p_gerente_id INT,
    p_tecnico_id INT,
    p_fecha_programada DATE,
    p_terrenos INT[],
    p_tipo_aplicacion tipo_aplicacion_enum DEFAULT NULL,
    p_producto VARCHAR(100) DEFAULT NULL,
    p_dosis_recomendada VARCHAR(100) DEFAULT NULL,
    p_instrucciones TEXT DEFAULT NULL
)
LANGUAGE plpgsql
AS $$
DECLARE
    v_visita_id INT;
    v_terreno_id INT;
BEGIN
    IF EXISTS (
        SELECT 1
          FROM visitas_tecnicas vt
         WHERE vt.tecnico_id = p_tecnico_id
           AND vt.fecha_programada = p_fecha_programada
           AND vt.estado = 'programada'
    ) THEN
        RAISE EXCEPTION
            'El técnico % ya tiene visita programada en la fecha %',
            p_tecnico_id, p_fecha_programada;
    END IF;

    INSERT INTO visitas_tecnicas (
        gerente_id, tecnico_id, fecha_programada, fecha_real_ejecucion,
        estado, observaciones_generales, created_at, updated_at
    ) VALUES (
        p_gerente_id, p_tecnico_id, p_fecha_programada, NULL,
        'programada', NULL, NOW(), NOW()
    )
    RETURNING id INTO v_visita_id;

    FOREACH v_terreno_id IN ARRAY p_terrenos
    LOOP
        INSERT INTO visita_terrenos (
            visita_id, terreno_id, tipo_aplicacion,
            producto, dosis_recomendada, instrucciones,
            hallazgos, actividades_realizadas, created_at, updated_at
        ) VALUES (
            v_visita_id, v_terreno_id, p_tipo_aplicacion,
            p_producto, p_dosis_recomendada, p_instrucciones,
            NULL, NULL, NOW(), NOW()
        );
    END LOOP;
END;
$$;


-- sp_aprobar_evaluacion:
-- registra decisión del supervisor y actualiza tipo de asociación si procede.
CREATE OR REPLACE PROCEDURE sp_aprobar_evaluacion(
    p_evaluacion_id INT,
    p_supervisor_id INT,
    p_estado estado_evaluacion_enum,
    p_comentario TEXT,
    p_fecha_decision DATE DEFAULT CURRENT_DATE
)
LANGUAGE plpgsql
AS $$
DECLARE
    v_terreno_id INT;
    v_productor_id INT;
    v_tipo_asociacion tipo_asociacion_enum;
BEGIN
    IF p_estado NOT IN ('aprobada', 'rechazada') THEN
        RAISE EXCEPTION 'El estado debe ser aprobada o rechazada';
    END IF;

    UPDATE evaluaciones_tecnicas
       SET supervisor_id = p_supervisor_id,
           estado = p_estado,
           comentario_supervisor = p_comentario,
           fecha_decision = p_fecha_decision,
           updated_at = NOW()
     WHERE id = p_evaluacion_id
     RETURNING terreno_id INTO v_terreno_id;

    IF v_terreno_id IS NULL THEN
        RAISE EXCEPTION 'No existe evaluación con id=%', p_evaluacion_id;
    END IF;

    IF p_estado = 'aprobada' THEN
        v_tipo_asociacion := fn_clasificar_socio(p_evaluacion_id);

        SELECT t.productor_id
          INTO v_productor_id
          FROM terrenos t
         WHERE t.id = v_terreno_id;

        UPDATE socios s
           SET tipo_asociacion = v_tipo_asociacion,
               updated_at = NOW()
         WHERE s.productor_id = v_productor_id
           AND s.estado_membresia = 'activo';
    END IF;
END;
$$;


-- ============================================================================
-- 3. TRIGGERS
-- ============================================================================

-- 3.1 Auditoría de cambios en empleados.
CREATE OR REPLACE FUNCTION trg_fn_auditoria_empleados()
RETURNS TRIGGER
LANGUAGE plpgsql
AS $$
BEGIN
    IF NEW.nombre IS DISTINCT FROM OLD.nombre THEN
        INSERT INTO auditoria_empleados(empleado_id, campo_modificado, valor_anterior, valor_nuevo, usuario_bd, fecha_cambio)
        VALUES (NEW.id, 'nombre', OLD.nombre::TEXT, NEW.nombre::TEXT, NEW.id, NOW());
    END IF;

    IF NEW.apellido IS DISTINCT FROM OLD.apellido THEN
        INSERT INTO auditoria_empleados(empleado_id, campo_modificado, valor_anterior, valor_nuevo, usuario_bd, fecha_cambio)
        VALUES (NEW.id, 'apellido', OLD.apellido::TEXT, NEW.apellido::TEXT, NEW.id, NOW());
    END IF;

    IF NEW.rol_id IS DISTINCT FROM OLD.rol_id THEN
        INSERT INTO auditoria_empleados(empleado_id, campo_modificado, valor_anterior, valor_nuevo, usuario_bd, fecha_cambio)
        VALUES (NEW.id, 'rol_id', OLD.rol_id::TEXT, NEW.rol_id::TEXT, NEW.id, NOW());
    END IF;

    IF NEW.cooperativa_id IS DISTINCT FROM OLD.cooperativa_id THEN
        INSERT INTO auditoria_empleados(empleado_id, campo_modificado, valor_anterior, valor_nuevo, usuario_bd, fecha_cambio)
        VALUES (NEW.id, 'cooperativa_id', OLD.cooperativa_id::TEXT, NEW.cooperativa_id::TEXT, NEW.id, NOW());
    END IF;

    IF NEW.estado IS DISTINCT FROM OLD.estado THEN
        INSERT INTO auditoria_empleados(empleado_id, campo_modificado, valor_anterior, valor_nuevo, usuario_bd, fecha_cambio)
        VALUES (NEW.id, 'estado', OLD.estado::TEXT, NEW.estado::TEXT, NEW.id, NOW());
    END IF;

    IF NEW.salario_base IS DISTINCT FROM OLD.salario_base THEN
        INSERT INTO auditoria_empleados(empleado_id, campo_modificado, valor_anterior, valor_nuevo, usuario_bd, fecha_cambio)
        VALUES (NEW.id, 'salario_base', OLD.salario_base::TEXT, NEW.salario_base::TEXT, NEW.id, NOW());
    END IF;

    IF NEW.telefono IS DISTINCT FROM OLD.telefono THEN
        INSERT INTO auditoria_empleados(empleado_id, campo_modificado, valor_anterior, valor_nuevo, usuario_bd, fecha_cambio)
        VALUES (NEW.id, 'telefono', OLD.telefono::TEXT, NEW.telefono::TEXT, NEW.id, NOW());
    END IF;

    IF NEW.direccion IS DISTINCT FROM OLD.direccion THEN
        INSERT INTO auditoria_empleados(empleado_id, campo_modificado, valor_anterior, valor_nuevo, usuario_bd, fecha_cambio)
        VALUES (NEW.id, 'direccion', OLD.direccion::TEXT, NEW.direccion::TEXT, NEW.id, NOW());
    END IF;

    IF NEW.updated_at IS DISTINCT FROM OLD.updated_at THEN
        INSERT INTO auditoria_empleados(empleado_id, campo_modificado, valor_anterior, valor_nuevo, usuario_bd, fecha_cambio)
        VALUES (NEW.id, 'updated_at', OLD.updated_at::TEXT, NEW.updated_at::TEXT, NEW.id, NOW());
    END IF;

    RETURN NEW;
END;
$$;

DROP TRIGGER IF EXISTS trg_auditoria_empleados ON empleados;
CREATE TRIGGER trg_auditoria_empleados
AFTER UPDATE ON empleados
FOR EACH ROW
EXECUTE FUNCTION trg_fn_auditoria_empleados();


-- 3.2 Historial de cambios de rol.
CREATE OR REPLACE FUNCTION trg_fn_historial_rol()
RETURNS TRIGGER
LANGUAGE plpgsql
AS $$
BEGIN
    IF NEW.rol_id IS DISTINCT FROM OLD.rol_id THEN
        UPDATE historial_roles
           SET fecha_fin = CURRENT_DATE,
               updated_at = NOW()
         WHERE empleado_id = OLD.id
           AND fecha_fin IS NULL;

        INSERT INTO historial_roles (
            empleado_id, rol_id, fecha_inicio, fecha_fin, created_at, updated_at
        ) VALUES (
            OLD.id, NEW.rol_id, CURRENT_DATE, NULL, NOW(), NOW()
        );
    END IF;

    RETURN NEW;
END;
$$;

DROP TRIGGER IF EXISTS trg_historial_rol ON empleados;
CREATE TRIGGER trg_historial_rol
BEFORE UPDATE ON empleados
FOR EACH ROW
EXECUTE FUNCTION trg_fn_historial_rol();


-- 3.3 Validar saldo de contrato antes de exportar.
CREATE OR REPLACE FUNCTION trg_fn_validar_contrato()
RETURNS TRIGGER
LANGUAGE plpgsql
AS $$
DECLARE
    v_saldo DECIMAL(10,2);
BEGIN
    v_saldo := fn_saldo_contrato(NEW.contrato_id);

    IF NEW.quintales_exportados > v_saldo THEN
        RAISE EXCEPTION
            'No se puede exportar %. Saldo contrato % es %',
            NEW.quintales_exportados, NEW.contrato_id, v_saldo;
    END IF;

    RETURN NEW;
END;
$$;

DROP TRIGGER IF EXISTS trg_validar_contrato ON exportaciones;
CREATE TRIGGER trg_validar_contrato
BEFORE INSERT ON exportaciones
FOR EACH ROW
EXECUTE FUNCTION trg_fn_validar_contrato();


-- 3.4 Actualizar inventario al registrar un recibo.
CREATE OR REPLACE FUNCTION trg_fn_actualizar_inventario_recibo()
RETURNS TRIGGER
LANGUAGE plpgsql
AS $$
DECLARE
    v_clasificacion_id INT;
    v_cantidad DECIMAL(10,2);
BEGIN
    SELECT cc.id
      INTO v_clasificacion_id
      FROM clasificaciones_cafe cc
     WHERE cc.nombre = 'Descarte'
     LIMIT 1;

    IF v_clasificacion_id IS NULL THEN
        SELECT cc.id
          INTO v_clasificacion_id
          FROM clasificaciones_cafe cc
         ORDER BY cc.id
         LIMIT 1;
    END IF;

    v_cantidad := COALESCE(NEW.peso_neto_qq, NEW.peso_bruto_qq);

    INSERT INTO inventario_cafe (
        bodega_id, tipo_cafe_id, clasificacion_id, cantidad_qq,
        ultima_actualizacion, created_at, updated_at
    ) VALUES (
        NEW.bodega_id, NEW.tipo_cafe_id, v_clasificacion_id, v_cantidad,
        NOW(), NOW(), NOW()
    )
    ON CONFLICT (bodega_id, tipo_cafe_id, clasificacion_id)
    DO UPDATE SET
        cantidad_qq = inventario_cafe.cantidad_qq + EXCLUDED.cantidad_qq,
        ultima_actualizacion = NOW(),
        updated_at = NOW();

    INSERT INTO movimientos_inventario (
        bodega_id, tipo_cafe_id, clasificacion_id, tipo_movimiento,
        cantidad_qq, referencia_id, responsable_id, fecha, created_at, updated_at
    ) VALUES (
        NEW.bodega_id, NEW.tipo_cafe_id, v_clasificacion_id, 'entrada_recibo',
        v_cantidad, NEW.id, NEW.bodeguero_id, NOW(), NOW(), NOW()
    );

    RETURN NEW;
END;
$$;

DROP TRIGGER IF EXISTS trg_actualizar_inventario_recibo ON recibos;
CREATE TRIGGER trg_actualizar_inventario_recibo
AFTER INSERT ON recibos
FOR EACH ROW
EXECUTE FUNCTION trg_fn_actualizar_inventario_recibo();


-- 3.5 Generar bono automático para café de especialidad.
CREATE OR REPLACE FUNCTION trg_fn_bono_especialidad()
RETURNS TRIGGER
LANGUAGE plpgsql
AS $$
DECLARE
    v_config_id INT;
    v_bono_quintal DECIMAL(10,2);
    v_quintales DECIMAL(10,2);
    v_existe BOOLEAN;
BEGIN
    IF COALESCE(NEW.puntaje_taza, 0) < 80 THEN
        RETURN NEW;
    END IF;

    SELECT bec.id, bec.bono_quintal
      INTO v_config_id, v_bono_quintal
      FROM bonos_especialidad_config bec
     WHERE NEW.fecha_evaluacion BETWEEN bec.temporada_inicio AND bec.temporada_fin
       AND NEW.puntaje_taza BETWEEN bec.puntaje_min AND bec.puntaje_max
     ORDER BY bec.temporada_inicio DESC, bec.id DESC
     LIMIT 1;

    IF v_config_id IS NULL THEN
        RETURN NEW;
    END IF;

    SELECT COALESCE(r.peso_neto_qq, r.peso_bruto_qq)
      INTO v_quintales
      FROM recibos r
     WHERE r.id = NEW.recibo_id;

    SELECT EXISTS(
        SELECT 1
          FROM bonos_especialidad be
         WHERE be.recibo_id = NEW.recibo_id
           AND be.config_bono_id = v_config_id
    ) INTO v_existe;

    IF NOT v_existe THEN
        INSERT INTO bonos_especialidad (
            recibo_id, config_bono_id, quintales,
            bono_por_quintal, monto_total_bono,
            pagado, created_at, updated_at
        ) VALUES (
            NEW.recibo_id, v_config_id, v_quintales,
            v_bono_quintal, ROUND(v_quintales * v_bono_quintal, 2),
            FALSE, NOW(), NOW()
        );
    END IF;

    RETURN NEW;
END;
$$;

DROP TRIGGER IF EXISTS trg_bono_especialidad ON control_calidad;
CREATE TRIGGER trg_bono_especialidad
AFTER INSERT ON control_calidad
FOR EACH ROW
EXECUTE FUNCTION trg_fn_bono_especialidad();


-- 3.6 Evitar eliminación de socio activo con entregas en temporada.
CREATE OR REPLACE FUNCTION trg_fn_prevent_delete_socio_activo()
RETURNS TRIGGER
LANGUAGE plpgsql
AS $$
DECLARE
    v_inicio_temporada DATE;
    v_fin_temporada DATE;
    v_hoy DATE := CURRENT_DATE;
BEGIN
    IF EXTRACT(MONTH FROM v_hoy) >= 12 THEN
        v_inicio_temporada := MAKE_DATE(EXTRACT(YEAR FROM v_hoy)::INT, 12, 1);
        v_fin_temporada := MAKE_DATE(EXTRACT(YEAR FROM v_hoy)::INT + 1, 5, 31);
    ELSE
        v_inicio_temporada := MAKE_DATE(EXTRACT(YEAR FROM v_hoy)::INT - 1, 12, 1);
        v_fin_temporada := MAKE_DATE(EXTRACT(YEAR FROM v_hoy)::INT, 5, 31);
    END IF;

    IF EXISTS (
        SELECT 1
          FROM recibos r
         WHERE r.productor_id = OLD.productor_id
           AND r.fecha_recibo BETWEEN v_inicio_temporada AND v_fin_temporada
    ) THEN
        RAISE EXCEPTION
            'No se puede eliminar socio %: tiene entregas registradas en temporada activa',
            OLD.id;
    END IF;

    RETURN OLD;
END;
$$;

DROP TRIGGER IF EXISTS trg_prevent_delete_socio_activo ON socios;
CREATE TRIGGER trg_prevent_delete_socio_activo
BEFORE DELETE ON socios
FOR EACH ROW
EXECUTE FUNCTION trg_fn_prevent_delete_socio_activo();


-- 3.7 Registrar cambios en precios.
CREATE OR REPLACE FUNCTION trg_fn_log_precios()
RETURNS TRIGGER
LANGUAGE plpgsql
AS $$
BEGIN
    IF TG_OP = 'INSERT' THEN
        INSERT INTO log_precios (
            precio_id, tipo_cafe_id, precio_anterior, precio_nuevo,
            variacion_abs, variacion_pct, usuario_bd, fecha_cambio
        ) VALUES (
            NEW.id, NEW.tipo_cafe_id, NULL, NEW.precio_quintal,
            NULL, NULL, NULL, NOW()
        );

        RETURN NEW;
    END IF;

    INSERT INTO log_precios (
        precio_id, tipo_cafe_id, precio_anterior, precio_nuevo,
        variacion_abs, variacion_pct, usuario_bd, fecha_cambio
    ) VALUES (
        NEW.id,
        NEW.tipo_cafe_id,
        OLD.precio_quintal,
        NEW.precio_quintal,
        ROUND(NEW.precio_quintal - OLD.precio_quintal, 2),
        CASE
            WHEN OLD.precio_quintal = 0 THEN NULL
            ELSE ROUND(((NEW.precio_quintal - OLD.precio_quintal) / OLD.precio_quintal) * 100, 2)
        END,
        NULL,
        NOW()
    );

    RETURN NEW;
END;
$$;

DROP TRIGGER IF EXISTS trg_log_precios ON precios_cafe;
CREATE TRIGGER trg_log_precios
AFTER INSERT OR UPDATE ON precios_cafe
FOR EACH ROW
EXECUTE FUNCTION trg_fn_log_precios();

-- ============================================================================
-- FIN DE FASE 1
-- ============================================================================
