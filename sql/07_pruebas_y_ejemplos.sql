USE TecnoNovaDB;
GO

SET NOCOUNT ON;

PRINT '=== 1. PRUEBA DE REPORTES R1 - R10 ===';
EXEC dbo.usp_R1_Top5Clientes;
EXEC dbo.usp_R2_MatrizClienteCategoria;
EXEC dbo.usp_R3_VentasMensualesPorMarca @Anio = 2026;
EXEC dbo.usp_R4_EvolucionMensual @Anio = 2026;
EXEC dbo.usp_R5_ProductosMasVendidos;
EXEC dbo.usp_R6_InventarioCritico;
EXEC dbo.usp_R7_RentabilidadCategoria;
EXEC dbo.usp_R8_ClientesSinCompras;
EXEC dbo.usp_R9_ComparacionTemporalMensual @Anio = 2026;
EXEC dbo.usp_R10_ResumenPedidos;

PRINT '=== 2. PRUEBA DE EXTRACCIONES A1 - A5 ===';
EXEC dbo.usp_A1_DetalleVentasPlano;
EXEC dbo.usp_A2_SerieMensualCategoria @Anio = 2026;
EXEC dbo.usp_A3_PerfilClientesCorte @FechaCorte = '2026-12-02';
EXEC dbo.usp_A4_CanastaProductos;
EXEC dbo.usp_A5_CalidadDatos;

PRINT '=== 3. PRUEBA CASO LIMITE: STOCK INSUFICIENTE (ERROR 50025) ===';
BEGIN TRY
    EXEC dbo.usp_Carrito_GestionarLinea @IdCliente = 1, @IdProducto = 49, @Cantidad = 5;
    EXEC dbo.usp_Compra_Realizar @IdCliente = 1;
END TRY
BEGIN CATCH
    PRINT CONCAT(N'Error esperado capturado: ', ERROR_NUMBER(), N' - ', ERROR_MESSAGE());
    DELETE FROM dbo.Carrito_Lineas WHERE id_carrito IN (SELECT id_carrito FROM dbo.Carritos WHERE id_cliente = 1 AND estado = N'Activo');
END CATCH;

PRINT '=== 4. PRUEBA CANCELACION Y REINTEGRO DE STOCK ===';
DECLARE @IdPedidoPrueba INT;
EXEC dbo.usp_Carrito_GestionarLinea @IdCliente = 2, @IdProducto = 10, @Cantidad = 2;
EXEC dbo.usp_Compra_Realizar @IdCliente = 2;
SELECT TOP (1) @IdPedidoPrueba = id_pedido FROM dbo.Pedidos WHERE id_cliente = 2 ORDER BY id_pedido DESC;

EXEC dbo.usp_Pedido_Cancelar @IdPedido = @IdPedidoPrueba, @Motivo = N'Prueba de cancelación';
EXEC dbo.usp_HistorialPedido_PorCliente @IdCliente = 2;

PRINT '=== 5. PRUEBA AUDITORIA EN PRODUCTOS ===';
SELECT TOP (5) * FROM dbo.Auditoria_Cambios ORDER BY id_auditoria DESC;
GO
