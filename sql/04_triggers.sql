USE TecnoNovaDB;
GO

CREATE OR ALTER TRIGGER dbo.trg_Productos_Auditoria
ON dbo.Productos
AFTER INSERT, UPDATE, DELETE
AS
BEGIN
    SET NOCOUNT ON;

    -- INSERT
    INSERT INTO dbo.Auditoria_Cambios (tabla_afectada, id_registro, operacion, datos_anteriores, datos_nuevos)
    SELECT
        N'Productos',
        CAST(i.id_producto AS NVARCHAR(50)),
        N'INSERT',
        NULL,
        (
            SELECT
                i.id_producto, i.sku, i.nombre, i.id_marca, i.id_categoria,
                i.precio_venta, i.costo_unitario, i.stock_actual, i.stock_minimo, i.activo
            FOR JSON PATH, WITHOUT_ARRAY_WRAPPER
        )
    FROM inserted AS i
    LEFT JOIN deleted AS d ON i.id_producto = d.id_producto
    WHERE d.id_producto IS NULL;

    -- DELETE
    INSERT INTO dbo.Auditoria_Cambios (tabla_afectada, id_registro, operacion, datos_anteriores, datos_nuevos)
    SELECT
        N'Productos',
        CAST(d.id_producto AS NVARCHAR(50)),
        N'DELETE',
        (
            SELECT
                d.id_producto, d.sku, d.nombre, d.id_marca, d.id_categoria,
                d.precio_venta, d.costo_unitario, d.stock_actual, d.stock_minimo, d.activo
            FOR JSON PATH, WITHOUT_ARRAY_WRAPPER
        ),
        NULL
    FROM deleted AS d
    LEFT JOIN inserted AS i ON d.id_producto = i.id_producto
    WHERE i.id_producto IS NULL;

    -- UPDATE
    INSERT INTO dbo.Auditoria_Cambios (tabla_afectada, id_registro, operacion, datos_anteriores, datos_nuevos)
    SELECT
        N'Productos',
        CAST(i.id_producto AS NVARCHAR(50)),
        N'UPDATE',
        (
            SELECT
                d.id_producto, d.sku, d.nombre, d.id_marca, d.id_categoria,
                d.precio_venta, d.costo_unitario, d.stock_actual, d.stock_minimo, d.activo
            FOR JSON PATH, WITHOUT_ARRAY_WRAPPER
        ),
        (
            SELECT
                i.id_producto, i.sku, i.nombre, i.id_marca, i.id_categoria,
                i.precio_venta, i.costo_unitario, i.stock_actual, i.stock_minimo, i.activo
            FOR JSON PATH, WITHOUT_ARRAY_WRAPPER
        )
    FROM inserted AS i
    INNER JOIN deleted AS d ON i.id_producto = d.id_producto;
END;
GO

CREATE OR ALTER TRIGGER dbo.trg_Pedidos_SincronizarEstado
ON dbo.Pedidos
AFTER UPDATE
AS
BEGIN
    SET NOCOUNT ON;

    IF NOT UPDATE(id_estado)
        RETURN;

    -- Registrar en historial si se modificó id_estado fuera del SP
    INSERT INTO dbo.Pedido_Historial_Estados (id_pedido, id_estado_anterior, id_estado_nuevo, comentario)
    SELECT
        i.id_pedido,
        d.id_estado,
        i.id_estado,
        N'Sincronización automática de estado de pedido.'
    FROM inserted AS i
    INNER JOIN deleted AS d ON i.id_pedido = d.id_pedido
    WHERE i.id_estado <> d.id_estado
      AND NOT EXISTS (
          SELECT 1
          FROM dbo.Pedido_Historial_Estados AS h
          WHERE h.id_pedido = i.id_pedido
            AND h.id_estado_anterior = d.id_estado
            AND h.id_estado_nuevo = i.id_estado
            AND h.fecha_cambio >= DATEADD(SECOND, -5, SYSDATETIME())
      );

    -- Sincronizar estado de envío cuando pasa a Cancelado (6)
    UPDATE e
    SET e.estado_envio = N'Cancelado'
    FROM dbo.Envios AS e
    INNER JOIN inserted AS i ON e.id_pedido = i.id_pedido
    INNER JOIN deleted AS d ON i.id_pedido = d.id_pedido
    WHERE i.id_estado = 6 AND d.id_estado <> 6;
END;
GO
