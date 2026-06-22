SELECT * from empleados;



 
CREATE OR REPLACE PROCEDURE sp_registrar_recibo_pru(
    p_productor_id INT,
    p_tipo_cafe_id INT,
    p_date DATE DEFAULT NOT NULL,

    v_peso_bruto_qq DECIMAL(10,2),
    v_peso_neto_qq DECIMAL(10,2),
    v_recibo_id INT

)
LANGUAGE plpgsql    
AS $$
DECLARE
    v_precio_unitario DECIMAL(10,2);
    v_monto_total DECIMAL(10,2);
    
BEGIN
-- valida la existencia del productor
    IF EXISTS ( 
        SELECT 1 
        from productores p
        WHERE  p.id = 100
    ) THEN
        RAISE EXCEPTION 'El productor con id % no existe', p_productor_id;
    END IF;


-- seleccionar los precios bruto y neto: llegan por parametro


--     determina el precio de compra mediante fn_precio_compra,
    v_precio_unitario := fn_precio_compra(p_productor_id, p_tipo_cafe_id, p_date);
-- calcula el monto total,
    v_monto_total := ROUND(COALESCE(v_peso_neto_qq, v_peso_bruto_qq) * v_precio_unitario, 0);
    v_saldo_pagar := ROUND(v_monto_total - COALESCE(anticipo, 0), 2);
-- insertar el recibo

-- recuperar el id  para la factura

-- genera la factura 
INSERT INTO  facturas_compra (
      numero varchar [not null, unique]
    recibo_id integer [not null]
    contador_id integer [not null]
    fecha_factura date NOW()
    quintales_netos decimal [not null]
    precio_unitario decimal [not null]
    monto_total decimal [not null]
  anticipo decimal [default: 0]
  saldo_pagar decimal [not null]
  forma_pago forma_pago_enum [not null]
    banco varchar
    num_cheque varchar
    fecha_cheque date
  estado estado_factura_enum [not null, default: 'pendiente']
                    CREATE TYPE estado_factura_enum AS ENUM ('pendiente', 'pagada');
  created_at now
  updated_at now
) VALUES();








--     actualiza el inventario de la bodega receptora. 
-- Si el lote califica como café de especialidad,
--      genera automáticamente el registro del bono correspondiente.

-- hay una factura

END;
$$;

