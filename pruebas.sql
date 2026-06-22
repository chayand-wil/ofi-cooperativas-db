




-- ============================================================================
-- FUNCIONES
-- ===============================================================================
 CREATE OR REPLACE FUNCTION fn_precio_compra(
    p_productor_id INT,
    p_tipo_cafe_id INT,
    p_fecha DATE
)
RETURNS DECIMAL(10,2)
LANGUAGE plpgsql
AS $$
DECLARE
    v_es_socio_activo BOOLEAN;
BEGIN
 

    RETURN ROUND(v_precio_base, 2);
END;
$$;

---============================================================+++++
procedures

//procecure basica de ejemplo
CREATE OR REPLACE PROCEDURE sp_registrar_recibo(
    p_productor_id INT,
    p_parametro2 VARCHAR(50)
    p_existe BOOLEAN;
)
LANGUAGE plpgsql
AS $$
BEGIN
valida la existencia del productor
SELECT EXISTS(
    SELECT 1
    from productores p
    where p.id = p_pro
)


calcula el monto total,
    determina el precio de compra mediante fn_precio_compra,
genera la factura y 
    actualiza el inventario de la bodega receptora. 
Si el lote califica como café de especialidad,
     genera automáticamente el registro del bono correspondiente.

hay una factura

END;
$$;








---===========================================================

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
$$;--- ========================================================================




--- ========================================================================
--- ========================================================================



--- =========================================================================
triggers
----=========================================================================


