USE TecnoNovaDB;
GO

CREATE OR ALTER PROCEDURE dbo.usp_Marca_Crear
    @Nombre NVARCHAR(100),
    @PaisOrigen NVARCHAR(60) = NULL
AS
BEGIN
    SET NOCOUNT ON;
    BEGIN TRY
        INSERT INTO dbo.Marcas (nombre, pais_origen)
        VALUES (LTRIM(RTRIM(@Nombre)), @PaisOrigen);

        SELECT SCOPE_IDENTITY() AS id_marca;
    END TRY
    BEGIN CATCH
        THROW;
    END CATCH
END;
GO

CREATE OR ALTER PROCEDURE dbo.usp_Categoria_Crear
    @Nombre NVARCHAR(100),
    @Descripcion NVARCHAR(250) = NULL
AS
BEGIN
    SET NOCOUNT ON;
    BEGIN TRY
        INSERT INTO dbo.Categorias (nombre, descripcion)
        VALUES (LTRIM(RTRIM(@Nombre)), @Descripcion);

        SELECT SCOPE_IDENTITY() AS id_categoria;
    END TRY
    BEGIN CATCH
        THROW;
    END CATCH
END;
GO

CREATE OR ALTER PROCEDURE dbo.usp_Cliente_Crear
    @NombreCompleto NVARCHAR(150),
    @Correo NVARCHAR(150),
    @Telefono NVARCHAR(30) = NULL,
    @Ciudad NVARCHAR(80) = NULL,
    @Pais NVARCHAR(60) = N'Costa Rica',
    @AliasDireccion NVARCHAR(60) = N'Principal',
    @Provincia NVARCHAR(60) = N'San José',
    @Canton NVARCHAR(60) = N'San José',
    @DetalleDireccion NVARCHAR(250) = N'Dirección principal registrada'
AS
BEGIN
    SET NOCOUNT ON;
    BEGIN TRY
        BEGIN TRANSACTION;

        INSERT INTO dbo.Clientes (nombre_completo, correo, telefono, ciudad, pais)
        VALUES (@NombreCompleto, @Correo, @Telefono, @Ciudad, @Pais);

        DECLARE @IdCliente INT = SCOPE_IDENTITY();

        INSERT INTO dbo.Direcciones_Envio (id_cliente, alias, provincia, canton, detalle_direccion, es_principal)
        VALUES (@IdCliente, @AliasDireccion, @Provincia, @Canton, @DetalleDireccion, 1);

        COMMIT TRANSACTION;
        SELECT @IdCliente AS id_cliente;
    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
        THROW;
    END CATCH
END;
GO

CREATE OR ALTER PROCEDURE dbo.usp_Cliente_Actualizar
    @IdCliente INT,
    @NombreCompleto NVARCHAR(150),
    @Correo NVARCHAR(150),
    @Telefono NVARCHAR(30) = NULL,
    @Ciudad NVARCHAR(80) = NULL,
    @Pais NVARCHAR(60) = N'Costa Rica',
    @Activo BIT = 1
AS
BEGIN
    SET NOCOUNT ON;
    BEGIN TRY
        UPDATE dbo.Clientes
        SET nombre_completo = @NombreCompleto,
            correo = @Correo,
            telefono = @Telefono,
            ciudad = @Ciudad,
            pais = @Pais,
            activo = @Activo
        WHERE id_cliente = @IdCliente;

        IF @@ROWCOUNT = 0
            THROW 50001, N'Cliente no encontrado.', 1;
    END TRY
    BEGIN CATCH
        THROW;
    END CATCH
END;
GO

CREATE OR ALTER PROCEDURE dbo.usp_Producto_Crear
    @Sku NVARCHAR(40),
    @Nombre NVARCHAR(150),
    @IdMarca INT,
    @IdCategoria INT,
    @PrecioVenta DECIMAL(12,2),
    @CostoUnitario DECIMAL(12,2),
    @StockInicial INT = 0,
    @StockMinimo INT = 5
AS
BEGIN
    SET NOCOUNT ON;
    BEGIN TRY
        BEGIN TRANSACTION;

        INSERT INTO dbo.Productos (sku, nombre, id_marca, id_categoria, precio_venta, costo_unitario, stock_actual, stock_minimo)
        VALUES (@Sku, @Nombre, @IdMarca, @IdCategoria, @PrecioVenta, @CostoUnitario, @StockInicial, @StockMinimo);

        DECLARE @IdProducto INT = SCOPE_IDENTITY();

        IF @StockInicial > 0
        BEGIN
            INSERT INTO dbo.Movimientos_Inventario (id_producto, tipo_movimiento, cantidad, referencia)
            VALUES (@IdProducto, N'Entrada', @StockInicial, N'Stock inicial producto');
        END

        COMMIT TRANSACTION;
        SELECT @IdProducto AS id_producto;
    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
        THROW;
    END CATCH
END;
GO

CREATE OR ALTER PROCEDURE dbo.usp_Producto_Actualizar
    @IdProducto INT,
    @Nombre NVARCHAR(150),
    @IdMarca INT,
    @IdCategoria INT,
    @PrecioVenta DECIMAL(12,2),
    @CostoUnitario DECIMAL(12,2),
    @StockMinimo INT,
    @Activo BIT = 1
AS
BEGIN
    SET NOCOUNT ON;
    BEGIN TRY
        UPDATE dbo.Productos
        SET nombre = @Nombre,
            id_marca = @IdMarca,
            id_categoria = @IdCategoria,
            precio_venta = @PrecioVenta,
            costo_unitario = @CostoUnitario,
            stock_minimo = @StockMinimo,
            activo = @Activo
        WHERE id_producto = @IdProducto;

        IF @@ROWCOUNT = 0
            THROW 50002, N'Producto no encontrado.', 1;
    END TRY
    BEGIN CATCH
        THROW;
    END CATCH
END;
GO

CREATE OR ALTER PROCEDURE dbo.usp_Producto_Desactivar
    @IdProducto INT
AS
BEGIN
    SET NOCOUNT ON;
    BEGIN TRY
        UPDATE dbo.Productos
        SET activo = 0
        WHERE id_producto = @IdProducto;

        IF @@ROWCOUNT = 0
            THROW 50003, N'Producto no encontrado.', 1;
    END TRY
    BEGIN CATCH
        THROW;
    END CATCH
END;
GO

CREATE OR ALTER PROCEDURE dbo.usp_Catalogo_Buscar
    @Texto NVARCHAR(150) = NULL,
    @IdCategoria INT = NULL,
    @IdMarca INT = NULL,
    @SoloActivos BIT = 1
AS
BEGIN
    SET NOCOUNT ON;

    SELECT
        id_producto,
        sku,
        producto,
        id_marca,
        marca,
        id_categoria,
        categoria,
        precio_venta,
        stock_actual,
        stock_minimo,
        estado_stock,
        promedio_calificacion,
        total_resenas
    FROM dbo.vw_Catalogo_Productos
    WHERE (@SoloActivos = 0 OR activo = 1)
      AND (@IdCategoria IS NULL OR id_categoria = @IdCategoria)
      AND (@IdMarca IS NULL OR id_marca = @IdMarca)
      AND (
          @Texto IS NULL
          OR LTRIM(RTRIM(@Texto)) = N''
          OR producto LIKE N'%' + @Texto + N'%'
          OR sku LIKE N'%' + @Texto + N'%'
          OR marca LIKE N'%' + @Texto + N'%'
      )
    ORDER BY producto;
END;
GO

CREATE OR ALTER PROCEDURE dbo.usp_Carrito_GestionarLinea
    @IdCliente INT,
    @IdProducto INT,
    @Cantidad INT,
    @CodigoPromocion NVARCHAR(40) = NULL
AS
BEGIN
    SET NOCOUNT ON;
    BEGIN TRY
        BEGIN TRANSACTION;

        IF NOT EXISTS (SELECT 1 FROM dbo.Clientes WHERE id_cliente = @IdCliente AND activo = 1)
            THROW 50010, N'Cliente inexistente o inactivo.', 1;

        IF NOT EXISTS (SELECT 1 FROM dbo.Productos WHERE id_producto = @IdProducto AND activo = 1)
            THROW 50011, N'Producto inexistente o inactivo.', 1;

        DECLARE @IdCarrito INT;
        SELECT TOP (1) @IdCarrito = id_carrito
        FROM dbo.Carritos
        WHERE id_cliente = @IdCliente AND estado = N'Activo'
        ORDER BY id_carrito DESC;

        IF @IdCarrito IS NULL
        BEGIN
            INSERT INTO dbo.Carritos (id_cliente, estado)
            VALUES (@IdCliente, N'Activo');
            SET @IdCarrito = SCOPE_IDENTITY();
        END

        IF @Cantidad <= 0
        BEGIN
            DELETE FROM dbo.Carrito_Lineas
            WHERE id_carrito = @IdCarrito AND id_producto = @IdProducto;
        END
        ELSE
        BEGIN
            IF EXISTS (SELECT 1 FROM dbo.Carrito_Lineas WHERE id_carrito = @IdCarrito AND id_producto = @IdProducto)
            BEGIN
                UPDATE dbo.Carrito_Lineas
                SET cantidad = @Cantidad
                WHERE id_carrito = @IdCarrito AND id_producto = @IdProducto;
            END
            ELSE
            BEGIN
                INSERT INTO dbo.Carrito_Lineas (id_carrito, id_producto, cantidad)
                VALUES (@IdCarrito, @IdProducto, @Cantidad);
            END
        END

        UPDATE dbo.Carritos
        SET fecha_actualizacion = SYSDATETIME()
        WHERE id_carrito = @IdCarrito;

        DECLARE @Subtotal DECIMAL(12,2) = 0;
        SELECT @Subtotal = ISNULL(SUM(cl.cantidad * p.precio_venta), 0)
        FROM dbo.Carrito_Lineas AS cl
        INNER JOIN dbo.Productos AS p ON cl.id_producto = p.id_producto
        WHERE cl.id_carrito = @IdCarrito;

        DECLARE @PctDesc DECIMAL(5,2) = 0;
        IF @CodigoPromocion IS NOT NULL
        BEGIN
            SELECT TOP (1) @PctDesc = pr.porcentaje_descuento
            FROM dbo.Promociones AS pr
            WHERE pr.codigo = @CodigoPromocion
              AND pr.activa = 1
              AND CAST(GETDATE() AS DATE) BETWEEN pr.fecha_inicio AND pr.fecha_fin;
        END

        DECLARE @Descuento DECIMAL(12,2) = ROUND(@Subtotal * (@PctDesc / 100.0), 2);
        DECLARE @CostoEnvio DECIMAL(12,2) = CASE
            WHEN @Subtotal = 0 THEN 0.00
            WHEN (@Subtotal - @Descuento) >= 150.00 THEN 0.00
            ELSE 10.00
        END;

        COMMIT TRANSACTION;

        SELECT
            @IdCarrito AS id_carrito,
            @Subtotal AS subtotal,
            @Descuento AS descuento_estimado,
            @CostoEnvio AS costo_envio_estimado,
            CAST((@Subtotal - @Descuento) + @CostoEnvio AS DECIMAL(12,2)) AS total_estimado;
    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
        THROW;
    END CATCH
END;
GO

CREATE OR ALTER PROCEDURE dbo.usp_Compra_Realizar
    @IdCliente INT,
    @IdDireccion INT = NULL,
    @IdMetodoPago TINYINT = 1,
    @CodigoPromocion NVARCHAR(40) = NULL,
    @Transportista NVARCHAR(80) = N'Correos / Logística TecnoNova',
    @FechaPedido DATETIME2(0) = NULL
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    BEGIN TRY
        BEGIN TRANSACTION;

        IF NOT EXISTS (SELECT 1 FROM dbo.Clientes WHERE id_cliente = @IdCliente AND activo = 1)
            THROW 50020, N'Cliente inexistente o inactivo.', 1;

        IF @IdDireccion IS NULL
        BEGIN
            SELECT TOP (1) @IdDireccion = id_direccion
            FROM dbo.Direcciones_Envio
            WHERE id_cliente = @IdCliente
            ORDER BY es_principal DESC, id_direccion ASC;
        END

        IF @IdDireccion IS NULL OR NOT EXISTS (
            SELECT 1 FROM dbo.Direcciones_Envio
            WHERE id_direccion = @IdDireccion AND id_cliente = @IdCliente
        )
            THROW 50021, N'Dirección de envío inválida para el cliente.', 1;

        IF NOT EXISTS (SELECT 1 FROM dbo.Metodos_Pago WHERE id_metodo_pago = @IdMetodoPago AND activo = 1)
            THROW 50022, N'Método de pago inválido o inactivo.', 1;

        DECLARE @IdCarrito INT;
        SELECT TOP (1) @IdCarrito = id_carrito
        FROM dbo.Carritos
        WHERE id_cliente = @IdCliente AND estado = N'Activo'
        ORDER BY id_carrito DESC;

        IF @IdCarrito IS NULL OR NOT EXISTS (SELECT 1 FROM dbo.Carrito_Lineas WHERE id_carrito = @IdCarrito)
            THROW 50023, N'El carrito del cliente está vacío.', 1;

        DECLARE @Lineas TABLE (
            id_producto INT NOT NULL,
            cantidad INT NOT NULL,
            precio_unitario DECIMAL(12,2) NOT NULL,
            costo_unitario DECIMAL(12,2) NOT NULL,
            stock_actual INT NOT NULL,
            activo BIT NOT NULL
        );

        -- Bloqueo explícito sobre filas de Productos para evitar condición de carrera en última unidad
        INSERT INTO @Lineas (id_producto, cantidad, precio_unitario, costo_unitario, stock_actual, activo)
        SELECT
            cl.id_producto,
            cl.cantidad,
            p.precio_venta,
            p.costo_unitario,
            p.stock_actual,
            p.activo
        FROM dbo.Carrito_Lineas AS cl
        INNER JOIN dbo.Productos AS p WITH (UPDLOCK, HOLDLOCK)
            ON cl.id_producto = p.id_producto
        WHERE cl.id_carrito = @IdCarrito;

        IF EXISTS (SELECT 1 FROM @Lineas WHERE activo = 0)
            THROW 50024, N'Uno o más productos del carrito ya no están activos.', 1;

        IF EXISTS (SELECT 1 FROM @Lineas WHERE stock_actual < cantidad)
            THROW 50025, N'Stock insuficiente para completar la compra.', 1;

        DECLARE @IdPromocion INT = NULL;
        DECLARE @PctDesc DECIMAL(5,2) = 0;
        DECLARE @FechaRef DATE = CAST(ISNULL(@FechaPedido, SYSDATETIME()) AS DATE);

        IF @CodigoPromocion IS NOT NULL
        BEGIN
            SELECT TOP (1)
                @IdPromocion = pr.id_promocion,
                @PctDesc = pr.porcentaje_descuento
            FROM dbo.Promociones AS pr
            WHERE pr.codigo = @CodigoPromocion
              AND pr.activa = 1
              AND @FechaRef BETWEEN pr.fecha_inicio AND pr.fecha_fin;
        END

        DECLARE @Subtotal DECIMAL(12,2) = (SELECT SUM(cantidad * precio_unitario) FROM @Lineas);
        DECLARE @DescuentoTotal DECIMAL(12,2) = ROUND(@Subtotal * (@PctDesc / 100.0), 2);
        DECLARE @CostoEnvio DECIMAL(12,2) = CASE
            WHEN (@Subtotal - @DescuentoTotal) >= 150.00 THEN 0.00
            ELSE 10.00
        END;
        DECLARE @TotalPedido DECIMAL(12,2) = (@Subtotal - @DescuentoTotal) + @CostoEnvio;
        DECLARE @FechaFinal DATETIME2(0) = ISNULL(@FechaPedido, SYSDATETIME());

        INSERT INTO dbo.Pedidos (
            id_cliente, id_direccion, id_promocion, id_estado,
            subtotal, descuento_total, costo_envio, total_pedido, fecha_pedido
        )
        VALUES (
            @IdCliente, @IdDireccion, @IdPromocion, 2, -- Confirmado
            @Subtotal, @DescuentoTotal, @CostoEnvio, @TotalPedido, @FechaFinal
        );

        DECLARE @IdPedido INT = SCOPE_IDENTITY();

        INSERT INTO dbo.Pedido_Lineas (
            id_pedido, id_producto, cantidad,
            precio_unitario_historico, costo_unitario_historico, descuento_linea
        )
        SELECT
            @IdPedido,
            id_producto,
            cantidad,
            precio_unitario,
            costo_unitario,
            ROUND((cantidad * precio_unitario) * (@PctDesc / 100.0), 2)
        FROM @Lineas;

        UPDATE p
        SET p.stock_actual = p.stock_actual - l.cantidad
        FROM dbo.Productos AS p
        INNER JOIN @Lineas AS l ON p.id_producto = l.id_producto;

        INSERT INTO dbo.Movimientos_Inventario (id_producto, tipo_movimiento, cantidad, referencia, fecha_movimiento)
        SELECT
            id_producto,
            N'Salida',
            -cantidad,
            CONCAT(N'Pedido #', @IdPedido),
            @FechaFinal
        FROM @Lineas;

        INSERT INTO dbo.Pagos (id_pedido, id_metodo_pago, monto, estado_pago, referencia_transaccion, fecha_pago)
        VALUES (
            @IdPedido,
            @IdMetodoPago,
            @TotalPedido,
            N'Aprobado',
            CONCAT(N'TXN-', @IdPedido, N'-', FORMAT(@FechaFinal, 'yyyyMMddHHmmss')),
            @FechaFinal
        );

        INSERT INTO dbo.Envios (id_pedido, transportista, numero_guia, estado_envio)
        VALUES (
            @IdPedido,
            @Transportista,
            CONCAT(N'GUIA-', RIGHT(REPLICATE(N'0', 8) + CAST(@IdPedido AS NVARCHAR(8)), 8)),
            N'Programado'
        );

        INSERT INTO dbo.Pedido_Historial_Estados (id_pedido, id_estado_anterior, id_estado_nuevo, comentario, fecha_cambio)
        VALUES (@IdPedido, NULL, 2, N'Pedido confirmado al realizar la compra.', @FechaFinal);

        DELETE FROM dbo.Carrito_Lineas WHERE id_carrito = @IdCarrito;
        UPDATE dbo.Carritos SET estado = N'Convertido', fecha_actualizacion = SYSDATETIME() WHERE id_carrito = @IdCarrito;

        COMMIT TRANSACTION;

        SELECT
            @IdPedido AS id_pedido,
            @Subtotal AS subtotal,
            @DescuentoTotal AS descuento_total,
            @CostoEnvio AS costo_envio,
            @TotalPedido AS total_pedido,
            N'Confirmado' AS estado_pedido;
    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
        THROW;
    END CATCH
END;
GO

CREATE OR ALTER PROCEDURE dbo.usp_Pedido_CambiarEstado
    @IdPedido INT,
    @NuevoEstadoNombre NVARCHAR(30),
    @Comentario NVARCHAR(250) = NULL
AS
BEGIN
    SET NOCOUNT ON;
    BEGIN TRY
        BEGIN TRANSACTION;

        DECLARE @EstadoActual TINYINT;
        SELECT @EstadoActual = id_estado
        FROM dbo.Pedidos
        WHERE id_pedido = @IdPedido;

        IF @EstadoActual IS NULL
            THROW 50030, N'Pedido no encontrado.', 1;

        DECLARE @NuevoEstado TINYINT;
        SELECT @NuevoEstado = id_estado
        FROM dbo.Estados_Pedido
        WHERE nombre_estado = @NuevoEstadoNombre;

        IF @NuevoEstado IS NULL
            THROW 50031, N'Estado de pedido no válido.', 1;

        IF @EstadoActual = @NuevoEstado
            THROW 50032, N'El pedido ya se encuentra en ese estado.', 1;

        -- Flujo secuencial válido: 1 -> 2 -> 3 -> 4 -> 5
        IF @NuevoEstado <> 6 AND NOT (@EstadoActual BETWEEN 1 AND 4 AND @NuevoEstado = @EstadoActual + 1)
            THROW 50033, N'Transición de estado no permitida por la máquina de estados.', 1;

        UPDATE dbo.Pedidos
        SET id_estado = @NuevoEstado
        WHERE id_pedido = @IdPedido;

        INSERT INTO dbo.Pedido_Historial_Estados (id_pedido, id_estado_anterior, id_estado_nuevo, comentario)
        VALUES (@IdPedido, @EstadoActual, @NuevoEstado, ISNULL(@Comentario, CONCAT(N'Cambio de estado a ', @NuevoEstadoNombre)));

        IF @NuevoEstadoNombre = N'Enviado'
        BEGIN
            UPDATE dbo.Envios
            SET estado_envio = N'En tránsito',
                fecha_envio = ISNULL(fecha_envio, SYSDATETIME())
            WHERE id_pedido = @IdPedido;
        END
        ELSE IF @NuevoEstadoNombre = N'Entregado'
        BEGIN
            UPDATE dbo.Envios
            SET estado_envio = N'Entregado',
                fecha_envio = ISNULL(fecha_envio, SYSDATETIME()),
                fecha_entrega = ISNULL(fecha_entrega, SYSDATETIME())
            WHERE id_pedido = @IdPedido;
        END

        COMMIT TRANSACTION;
    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
        THROW;
    END CATCH
END;
GO

CREATE OR ALTER PROCEDURE dbo.usp_Pedido_Cancelar
    @IdPedido INT,
    @Motivo NVARCHAR(250) = N'Cancelación solicitada'
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    BEGIN TRY
        BEGIN TRANSACTION;

        DECLARE @EstadoActual TINYINT;
        SELECT @EstadoActual = id_estado
        FROM dbo.Pedidos WITH (UPDLOCK, HOLDLOCK)
        WHERE id_pedido = @IdPedido;

        IF @EstadoActual IS NULL
            THROW 50040, N'Pedido no encontrado.', 1;

        IF @EstadoActual = 6
            THROW 50041, N'El pedido ya fue cancelado previamente.', 1;

        -- Solo se permite cancelar antes de Enviado (estados 1, 2 o 3)
        IF @EstadoActual NOT IN (1, 2, 3)
            THROW 50042, N'No se puede cancelar un pedido que ya fue enviado o entregado.', 1;

        -- Reintegrar stock una única vez
        UPDATE p
        SET p.stock_actual = p.stock_actual + pl.cantidad
        FROM dbo.Productos AS p
        INNER JOIN dbo.Pedido_Lineas AS pl ON p.id_producto = pl.id_producto
        WHERE pl.id_pedido = @IdPedido;

        INSERT INTO dbo.Movimientos_Inventario (id_producto, tipo_movimiento, cantidad, referencia)
        SELECT
            pl.id_producto,
            N'Devolucion',
            pl.cantidad,
            CONCAT(N'Cancelación Pedido #', @IdPedido)
        FROM dbo.Pedido_Lineas AS pl
        WHERE pl.id_pedido = @IdPedido;

        UPDATE dbo.Pedidos
        SET id_estado = 6
        WHERE id_pedido = @IdPedido;

        UPDATE dbo.Pagos
        SET estado_pago = CASE WHEN estado_pago = N'Aprobado' THEN N'Reembolsado' ELSE estado_pago END
        WHERE id_pedido = @IdPedido;

        UPDATE dbo.Envios
        SET estado_envio = N'Cancelado'
        WHERE id_pedido = @IdPedido;

        INSERT INTO dbo.Pedido_Historial_Estados (id_pedido, id_estado_anterior, id_estado_nuevo, comentario)
        VALUES (@IdPedido, @EstadoActual, 6, @Motivo);

        COMMIT TRANSACTION;
    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
        THROW;
    END CATCH
END;
GO

CREATE OR ALTER PROCEDURE dbo.usp_HistorialPedido_PorCliente
    @IdCliente INT
AS
BEGIN
    SET NOCOUNT ON;

    SELECT
        pe.id_pedido,
        pe.fecha_pedido,
        ep.nombre_estado AS estado_actual,
        pe.total_pedido,
        phe.id_historial,
        ea.nombre_estado AS estado_anterior,
        en.nombre_estado AS estado_nuevo,
        phe.comentario,
        phe.fecha_cambio,
        phe.usuario_cambio
    FROM dbo.Pedidos AS pe
    INNER JOIN dbo.Estados_Pedido AS ep ON pe.id_estado = ep.id_estado
    LEFT JOIN dbo.Pedido_Historial_Estados AS phe ON pe.id_pedido = phe.id_pedido
    LEFT JOIN dbo.Estados_Pedido AS ea ON phe.id_estado_anterior = ea.id_estado
    INNER JOIN dbo.Estados_Pedido AS en ON phe.id_estado_nuevo = en.id_estado
    WHERE pe.id_cliente = @IdCliente
    ORDER BY pe.fecha_pedido DESC, phe.fecha_cambio ASC, phe.id_historial ASC;
END;
GO

CREATE OR ALTER PROCEDURE dbo.usp_Inventario_RegistrarMovimiento
    @IdProducto INT,
    @TipoMovimiento NVARCHAR(20),
    @Cantidad INT,
    @Referencia NVARCHAR(100) = NULL
AS
BEGIN
    SET NOCOUNT ON;
    BEGIN TRY
        BEGIN TRANSACTION;

        IF @TipoMovimiento NOT IN (N'Entrada', N'Salida', N'Ajuste', N'Devolucion')
            THROW 50050, N'Tipo de movimiento de inventario inválido.', 1;

        IF @Cantidad = 0
            THROW 50051, N'La cantidad del movimiento no puede ser cero.', 1;

        DECLARE @Delta INT = CASE
            WHEN @TipoMovimiento = N'Salida' AND @Cantidad > 0 THEN -@Cantidad
            WHEN @TipoMovimiento IN (N'Entrada', N'Devolucion') AND @Cantidad < 0 THEN ABS(@Cantidad)
            ELSE @Cantidad
        END;

        DECLARE @StockActual INT;
        SELECT @StockActual = stock_actual
        FROM dbo.Productos WITH (UPDLOCK, HOLDLOCK)
        WHERE id_producto = @IdProducto;

        IF @StockActual IS NULL
            THROW 50052, N'Producto no encontrado.', 1;

        IF (@StockActual + @Delta) < 0
            THROW 50053, N'El movimiento dejaría el inventario en negativo.', 1;

        UPDATE dbo.Productos
        SET stock_actual = stock_actual + @Delta
        WHERE id_producto = @IdProducto;

        INSERT INTO dbo.Movimientos_Inventario (id_producto, tipo_movimiento, cantidad, referencia)
        VALUES (@IdProducto, @TipoMovimiento, @Delta, @Referencia);

        COMMIT TRANSACTION;

        SELECT id_producto, stock_actual
        FROM dbo.Productos
        WHERE id_producto = @IdProducto;
    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
        THROW;
    END CATCH
END;
GO

CREATE OR ALTER PROCEDURE dbo.usp_Resena_Crear
    @IdProducto INT,
    @IdCliente INT,
    @Calificacion TINYINT,
    @Comentario NVARCHAR(500) = NULL
AS
BEGIN
    SET NOCOUNT ON;
    BEGIN TRY
        IF @Calificacion NOT BETWEEN 1 AND 5
            THROW 50060, N'La calificación debe estar entre 1 y 5.', 1;

        INSERT INTO dbo.Resenas_Productos (id_producto, id_cliente, calificacion, comentario)
        VALUES (@IdProducto, @IdCliente, @Calificacion, @Comentario);

        SELECT SCOPE_IDENTITY() AS id_resena;
    END TRY
    BEGIN CATCH
        THROW;
    END CATCH
END;
GO

-- Rol operativo para clientes externos (sin acceso directo a tablas base)
IF DATABASE_PRINCIPAL_ID(N'rol_app_ecommerce') IS NULL
BEGIN
    CREATE ROLE rol_app_ecommerce;
END
GO

DENY SELECT, INSERT, UPDATE, DELETE ON SCHEMA::dbo TO rol_app_ecommerce;
GRANT EXECUTE ON SCHEMA::dbo TO rol_app_ecommerce;
GO
