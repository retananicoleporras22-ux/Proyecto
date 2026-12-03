USE TecnoNovaDB;
GO

CREATE OR ALTER VIEW dbo.vw_Catalogo_Productos
AS
SELECT
    p.id_producto,
    p.sku,
    p.nombre AS producto,
    m.id_marca,
    m.nombre AS marca,
    c.id_categoria,
    c.nombre AS categoria,
    p.precio_venta,
    p.costo_unitario,
    p.stock_actual,
    p.stock_minimo,
    p.activo,
    CASE
        WHEN p.stock_actual = 0 THEN N'Sin stock'
        WHEN p.stock_actual <= p.stock_minimo THEN N'Crítico'
        ELSE N'Disponible'
    END AS estado_stock,
    ISNULL(r.promedio_calificacion, 0.0) AS promedio_calificacion,
    ISNULL(r.total_resenas, 0) AS total_resenas
FROM dbo.Productos AS p
INNER JOIN dbo.Marcas AS m
    ON p.id_marca = m.id_marca
INNER JOIN dbo.Categorias AS c
    ON p.id_categoria = c.id_categoria
LEFT JOIN (
    SELECT
        id_producto,
        CAST(AVG(CAST(calificacion AS DECIMAL(4,2))) AS DECIMAL(4,2)) AS promedio_calificacion,
        COUNT(*) AS total_resenas
    FROM dbo.Resenas_Productos
    GROUP BY id_producto
) AS r
    ON p.id_producto = r.id_producto;
GO

CREATE OR ALTER VIEW dbo.vw_Ventas_Validas
AS
SELECT
    pe.id_pedido,
    pe.fecha_pedido,
    YEAR(pe.fecha_pedido) AS anio,
    MONTH(pe.fecha_pedido) AS mes,
    DATEFROMPARTS(YEAR(pe.fecha_pedido), MONTH(pe.fecha_pedido), 1) AS inicio_mes,
    pe.id_cliente,
    pe.id_direccion,
    pe.id_estado,
    ep.nombre_estado AS estado_pedido,
    pl.id_pedido_linea,
    pl.id_producto,
    p.sku,
    p.nombre AS producto,
    p.id_marca,
    m.nombre AS marca,
    p.id_categoria,
    c.nombre AS categoria,
    pl.cantidad,
    pl.precio_unitario_historico,
    pl.costo_unitario_historico,
    pl.descuento_linea,
    CAST((pl.cantidad * pl.precio_unitario_historico) - pl.descuento_linea AS DECIMAL(12,2)) AS ingreso_neto,
    CAST(pl.cantidad * pl.costo_unitario_historico AS DECIMAL(12,2)) AS costo_total_linea,
    CAST(((pl.cantidad * pl.precio_unitario_historico) - pl.descuento_linea) - (pl.cantidad * pl.costo_unitario_historico) AS DECIMAL(12,2)) AS utilidad_bruta_linea
FROM dbo.Pedidos AS pe
INNER JOIN dbo.Estados_Pedido AS ep
    ON pe.id_estado = ep.id_estado
INNER JOIN dbo.Pedido_Lineas AS pl
    ON pe.id_pedido = pl.id_pedido
INNER JOIN dbo.Productos AS p
    ON pl.id_producto = p.id_producto
INNER JOIN dbo.Marcas AS m
    ON p.id_marca = m.id_marca
INNER JOIN dbo.Categorias AS c
    ON p.id_categoria = c.id_categoria
WHERE ep.nombre_estado IN (N'Confirmado', N'En preparación', N'Enviado', N'Entregado');
GO

CREATE OR ALTER VIEW dbo.vw_Resumen_Pedidos
AS
SELECT
    pe.id_pedido,
    pe.fecha_pedido,
    pe.id_cliente,
    cl.nombre_completo AS cliente,
    cl.ciudad,
    pe.id_direccion,
    de.provincia,
    de.canton,
    pe.id_estado,
    ep.nombre_estado AS estado_pedido,
    pe.subtotal,
    pe.descuento_total,
    pe.costo_envio,
    pe.total_pedido,
    ISNULL(agg.total_unidades, 0) AS total_unidades,
    ISNULL(agg.ingreso_neto_lineas, 0.00) AS ingreso_neto_lineas,
    CASE
        WHEN ep.nombre_estado IN (N'Confirmado', N'En preparación', N'Enviado', N'Entregado') THEN CAST(1 AS BIT)
        ELSE CAST(0 AS BIT)
    END AS es_venta_valida,
    pg.estado_pago,
    env.estado_envio,
    env.numero_guia
FROM dbo.Pedidos AS pe
INNER JOIN dbo.Clientes AS cl
    ON pe.id_cliente = cl.id_cliente
INNER JOIN dbo.Direcciones_Envio AS de
    ON pe.id_direccion = de.id_direccion
INNER JOIN dbo.Estados_Pedido AS ep
    ON pe.id_estado = ep.id_estado
LEFT JOIN (
    SELECT
        id_pedido,
        SUM(cantidad) AS total_unidades,
        SUM((cantidad * precio_unitario_historico) - descuento_linea) AS ingreso_neto_lineas
    FROM dbo.Pedido_Lineas
    GROUP BY id_pedido
) AS agg
    ON pe.id_pedido = agg.id_pedido
LEFT JOIN dbo.Pagos AS pg
    ON pe.id_pedido = pg.id_pedido
LEFT JOIN dbo.Envios AS env
    ON pe.id_pedido = env.id_pedido;
GO
