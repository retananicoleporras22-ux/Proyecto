USE TecnoNovaDB;
GO

SET NOCOUNT ON;

-- 1. 10 Marcas
DECLARE @m INT = 1;
DECLARE @NombreMarca NVARCHAR(100);
DECLARE @PaisMarca NVARCHAR(60);

WHILE @m <= 10
BEGIN
    SET @NombreMarca = N'Marca_' + RIGHT(N'00' + CAST(@m AS NVARCHAR(2)), 2);
    SET @PaisMarca = CASE WHEN @m % 2 = 0 THEN N'Estados Unidos' ELSE N'Taiwán' END;

    EXEC dbo.usp_Marca_Crear
        @Nombre = @NombreMarca,
        @PaisOrigen = @PaisMarca;

    SET @m = @m + 1;
END;

-- 2. 10 Categorías
DECLARE @c INT = 1;
DECLARE @NombreCat NVARCHAR(100);
DECLARE @DescCat NVARCHAR(250);

WHILE @c <= 10
BEGIN
    SET @NombreCat = N'Categoria_' + RIGHT(N'00' + CAST(@c AS NVARCHAR(2)), 2);
    SET @DescCat = N'Categoría tecnológica #' + CAST(@c AS NVARCHAR(2));

    EXEC dbo.usp_Categoria_Crear
        @Nombre = @NombreCat,
        @Descripcion = @DescCat;

    SET @c = @c + 1;
END;

-- 3. 50 Productos (id_producto 49 queda con 1 unidad para prueba de concurrencia)
DECLARE @p INT = 1;
DECLARE @IdMarca INT;
DECLARE @IdCat INT;
DECLARE @SkuProd NVARCHAR(40);
DECLARE @NombreProd NVARCHAR(150);
DECLARE @PrecioProd DECIMAL(12,2);
DECLARE @CostoProd DECIMAL(12,2);
DECLARE @StockIni INT;

WHILE @p <= 50
BEGIN
    SET @IdMarca = ((@p - 1) % 10) + 1;
    SET @IdCat = ((@p - 1) % 10) + 1;
    SET @SkuProd = N'TN-SKU-' + RIGHT(N'000' + CAST(@p AS NVARCHAR(3)), 3);
    SET @NombreProd = N'Producto TecnoNova ' + RIGHT(N'00' + CAST(@p AS NVARCHAR(2)), 2);
    SET @PrecioProd = CAST(35.00 + (@p * 12.50) AS DECIMAL(12,2));
    SET @CostoProd = CAST(@PrecioProd * 0.62 AS DECIMAL(12,2));
    SET @StockIni = CASE
        WHEN @p = 49 THEN 1
        WHEN @p <= 5 THEN 3
        ELSE 25
    END;

    EXEC dbo.usp_Producto_Crear
        @Sku = @SkuProd,
        @Nombre = @NombreProd,
        @IdMarca = @IdMarca,
        @IdCategoria = @IdCat,
        @PrecioVenta = @PrecioProd,
        @CostoUnitario = @CostoProd,
        @StockInicial = @StockIni,
        @StockMinimo = 5;

    SET @p = @p + 1;
END;

-- 4. 20 Clientes (los últimos 4 quedan sin compras)
DECLARE @cl INT = 1;
DECLARE @NombreCli NVARCHAR(150);
DECLARE @CorreoCli NVARCHAR(150);
DECLARE @TelCli NVARCHAR(30);
DECLARE @CiudadCli NVARCHAR(80);

WHILE @cl <= 20
BEGIN
    SET @NombreCli = N'Cliente ' + RIGHT(N'00' + CAST(@cl AS NVARCHAR(2)), 2) + N' Apellido';
    SET @CorreoCli = N'cliente' + CAST(@cl AS NVARCHAR(2)) + N'@tecnonova.cr';
    SET @TelCli = N'8800-00' + RIGHT(N'00' + CAST(@cl AS NVARCHAR(2)), 2);
    SET @CiudadCli = CASE (@cl % 4)
        WHEN 0 THEN N'Heredia'
        WHEN 1 THEN N'San José'
        WHEN 2 THEN N'Alajuela'
        ELSE N'Cartago'
    END;

    EXEC dbo.usp_Cliente_Crear
        @NombreCompleto = @NombreCli,
        @Correo = @CorreoCli,
        @Telefono = @TelCli,
        @Ciudad = @CiudadCli,
        @Pais = N'Costa Rica';

    SET @cl = @cl + 1;
END;

-- 5. Promociones (vigente y vencida)
INSERT INTO dbo.Promociones (codigo, descripcion, porcentaje_descuento, fecha_inicio, fecha_fin, activa) VALUES
(N'TECH10', N'Promoción vigente 10% descuento', 10.00, N'2026-01-01', N'2026-12-31', 1),
(N'OLD20', N'Promoción vencida 20% descuento', 20.00, N'2025-01-01', N'2025-12-31', 0);

-- 6. 32 Pedidos distribuidos a lo largo de 2026 evitando febrero para mantener mes sin ventas
DECLARE @ped INT = 1;
DECLARE @IdCliCompra INT;
DECLARE @MesPedido INT;
DECLARE @DiaPedido INT;
DECLARE @FechaPed DATETIME2(0);
DECLARE @Prod1 INT;
DECLARE @Prod2 INT;
DECLARE @MetodoPago TINYINT;
DECLARE @PromoCod NVARCHAR(40);
DECLARE @IdPedidoGenerado INT;

WHILE @ped <= 32
BEGIN
    SET @IdCliCompra = ((@ped - 1) % 16) + 1;
    SET @MesPedido = CASE (@ped % 11)
        WHEN 0 THEN 12
        WHEN 1 THEN 1
        ELSE (@ped % 11) + 1
    END;
    IF @MesPedido = 2 SET @MesPedido = 3;

    SET @DiaPedido = ((@ped - 1) % 25) + 1;
    SET @FechaPed = DATETIMEFROMPARTS(2026, @MesPedido, @DiaPedido, 10, 0, 0, 0);

    SET @Prod1 = ((@ped * 2) % 48) + 1;
    SET @Prod2 = ((@ped * 2 + 1) % 48) + 1;
    IF @Prod1 = @Prod2 SET @Prod2 = @Prod1 + 1;

    SET @MetodoPago = ((@ped - 1) % 4) + 1;
    SET @PromoCod = CASE WHEN @ped % 4 = 0 THEN N'TECH10' ELSE NULL END;

    EXEC dbo.usp_Carrito_GestionarLinea @IdCliente = @IdCliCompra, @IdProducto = @Prod1, @Cantidad = 1;
    EXEC dbo.usp_Carrito_GestionarLinea @IdCliente = @IdCliCompra, @IdProducto = @Prod2, @Cantidad = 1;

    EXEC dbo.usp_Compra_Realizar
        @IdCliente = @IdCliCompra,
        @IdMetodoPago = @MetodoPago,
        @CodigoPromocion = @PromoCod,
        @FechaPedido = @FechaPed;

    SELECT TOP (1) @IdPedidoGenerado = id_pedido
    FROM dbo.Pedidos
    WHERE id_cliente = @IdCliCompra
    ORDER BY id_pedido DESC;

    IF @ped % 8 = 0
        EXEC dbo.usp_Pedido_Cancelar @IdPedido = @IdPedidoGenerado, @Motivo = N'Cancelado en prueba de carga';
    ELSE IF @ped % 3 = 0
        EXEC dbo.usp_Pedido_CambiarEstado @IdPedido = @IdPedidoGenerado, @NuevoEstadoNombre = N'En preparación';
    ELSE IF @ped % 2 = 0
    BEGIN
        EXEC dbo.usp_Pedido_CambiarEstado @IdPedido = @IdPedidoGenerado, @NuevoEstadoNombre = N'En preparación';
        EXEC dbo.usp_Pedido_CambiarEstado @IdPedido = @IdPedidoGenerado, @NuevoEstadoNombre = N'Enviado';
        EXEC dbo.usp_Pedido_CambiarEstado @IdPedido = @IdPedidoGenerado, @NuevoEstadoNombre = N'Entregado';
    END

    SET @ped = @ped + 1;
END;

-- 7. Reseñas iniciales
EXEC dbo.usp_Resena_Crear @IdProducto = 1, @IdCliente = 1, @Calificacion = 5, @Comentario = N'Excelente rendimiento.';
EXEC dbo.usp_Resena_Crear @IdProducto = 2, @IdCliente = 2, @Calificacion = 4, @Comentario = N'Buena relación calidad-precio.';
EXEC dbo.usp_Resena_Crear @IdProducto = 3, @IdCliente = 3, @Calificacion = 5, @Comentario = N'Entrega rápida.';
GO
