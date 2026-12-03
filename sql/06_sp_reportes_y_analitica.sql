USE TecnoNovaDB;
GO

-- R1: Top 5 clientes por monto neto comprado, pedidos distintos y productos únicos
CREATE OR ALTER PROCEDURE dbo.usp_R1_Top5Clientes
AS
BEGIN
    SET NOCOUNT ON;

    SELECT TOP (5)
        cl.id_cliente,
        cl.nombre_completo AS cliente,
        COUNT(DISTINCT vv.id_pedido) AS pedidos_distintos,
        COUNT(DISTINCT vv.id_producto) AS productos_unicos,
        CAST(SUM(vv.ingreso_neto) AS DECIMAL(12,2)) AS monto_neto_comprado
    FROM dbo.vw_Ventas_Validas AS vv
    INNER JOIN dbo.Clientes AS cl ON vv.id_cliente = cl.id_cliente
    GROUP BY cl.id_cliente, cl.nombre_completo
    ORDER BY monto_neto_comprado DESC, pedidos_distintos DESC;
END;
GO

-- R2: Matriz cruzada cliente por categoría mediante agregación condicional
CREATE OR ALTER PROCEDURE dbo.usp_R2_MatrizClienteCategoria
AS
BEGIN
    SET NOCOUNT ON;

    SELECT
        cl.id_cliente,
        cl.nombre_completo AS cliente,
        CAST(SUM(CASE WHEN vv.id_categoria = 1 THEN vv.ingreso_neto ELSE 0 END) AS DECIMAL(12,2)) AS cat_01,
        CAST(SUM(CASE WHEN vv.id_categoria = 2 THEN vv.ingreso_neto ELSE 0 END) AS DECIMAL(12,2)) AS cat_02,
        CAST(SUM(CASE WHEN vv.id_categoria = 3 THEN vv.ingreso_neto ELSE 0 END) AS DECIMAL(12,2)) AS cat_03,
        CAST(SUM(CASE WHEN vv.id_categoria = 4 THEN vv.ingreso_neto ELSE 0 END) AS DECIMAL(12,2)) AS cat_04,
        CAST(SUM(CASE WHEN vv.id_categoria = 5 THEN vv.ingreso_neto ELSE 0 END) AS DECIMAL(12,2)) AS cat_05,
        CAST(SUM(CASE WHEN vv.id_categoria = 6 THEN vv.ingreso_neto ELSE 0 END) AS DECIMAL(12,2)) AS cat_06,
        CAST(SUM(CASE WHEN vv.id_categoria = 7 THEN vv.ingreso_neto ELSE 0 END) AS DECIMAL(12,2)) AS cat_07,
        CAST(SUM(CASE WHEN vv.id_categoria = 8 THEN vv.ingreso_neto ELSE 0 END) AS DECIMAL(12,2)) AS cat_08,
        CAST(SUM(CASE WHEN vv.id_categoria = 9 THEN vv.ingreso_neto ELSE 0 END) AS DECIMAL(12,2)) AS cat_09,
        CAST(SUM(CASE WHEN vv.id_categoria = 10 THEN vv.ingreso_neto ELSE 0 END) AS DECIMAL(12,2)) AS cat_10,
        CAST(SUM(vv.ingreso_neto) AS DECIMAL(12,2)) AS total_general
    FROM dbo.Clientes AS cl
    LEFT JOIN dbo.vw_Ventas_Validas AS vv ON cl.id_cliente = vv.id_cliente
    GROUP BY cl.id_cliente, cl.nombre_completo
    ORDER BY total_general DESC, cl.id_cliente ASC;
END;
GO

-- R3: Ventas de los 12 meses por marca para un año (@Anio), incluyendo ceros
CREATE OR ALTER PROCEDURE dbo.usp_R3_VentasMensualesPorMarca
    @Anio INT = 2026
AS
BEGIN
    SET NOCOUNT ON;

    WITH Meses AS (
        SELECT 1 AS mes UNION ALL SELECT 2 UNION ALL SELECT 3 UNION ALL SELECT 4
        UNION ALL SELECT 5 UNION ALL SELECT 6 UNION ALL SELECT 7 UNION ALL SELECT 8
        UNION ALL SELECT 9 UNION ALL SELECT 10 UNION ALL SELECT 11 UNION ALL SELECT 12
    )
    SELECT
        m.id_marca,
        m.nombre AS marca,
        CAST(SUM(CASE WHEN ms.mes = 1 THEN ISNULL(vv.ingreso_neto, 0) ELSE 0 END) AS DECIMAL(12,2)) AS ene,
        CAST(SUM(CASE WHEN ms.mes = 2 THEN ISNULL(vv.ingreso_neto, 0) ELSE 0 END) AS DECIMAL(12,2)) AS feb,
        CAST(SUM(CASE WHEN ms.mes = 3 THEN ISNULL(vv.ingreso_neto, 0) ELSE 0 END) AS DECIMAL(12,2)) AS mar,
        CAST(SUM(CASE WHEN ms.mes = 4 THEN ISNULL(vv.ingreso_neto, 0) ELSE 0 END) AS DECIMAL(12,2)) AS abr,
        CAST(SUM(CASE WHEN ms.mes = 5 THEN ISNULL(vv.ingreso_neto, 0) ELSE 0 END) AS DECIMAL(12,2)) AS may,
        CAST(SUM(CASE WHEN ms.mes = 6 THEN ISNULL(vv.ingreso_neto, 0) ELSE 0 END) AS DECIMAL(12,2)) AS jun,
        CAST(SUM(CASE WHEN ms.mes = 7 THEN ISNULL(vv.ingreso_neto, 0) ELSE 0 END) AS DECIMAL(12,2)) AS jul,
        CAST(SUM(CASE WHEN ms.mes = 8 THEN ISNULL(vv.ingreso_neto, 0) ELSE 0 END) AS DECIMAL(12,2)) AS ago,
        CAST(SUM(CASE WHEN ms.mes = 9 THEN ISNULL(vv.ingreso_neto, 0) ELSE 0 END) AS DECIMAL(12,2)) AS sep,
        CAST(SUM(CASE WHEN ms.mes = 10 THEN ISNULL(vv.ingreso_neto, 0) ELSE 0 END) AS DECIMAL(12,2)) AS oct,
        CAST(SUM(CASE WHEN ms.mes = 11 THEN ISNULL(vv.ingreso_neto, 0) ELSE 0 END) AS DECIMAL(12,2)) AS nov,
        CAST(SUM(CASE WHEN ms.mes = 12 THEN ISNULL(vv.ingreso_neto, 0) ELSE 0 END) AS DECIMAL(12,2)) AS dic,
        CAST(SUM(ISNULL(vv.ingreso_neto, 0)) AS DECIMAL(12,2)) AS total_anual
    FROM dbo.Marcas AS m
    CROSS JOIN Meses AS ms
    LEFT JOIN dbo.vw_Ventas_Validas AS vv
        ON m.id_marca = vv.id_marca
       AND vv.anio = @Anio
       AND vv.mes = ms.mes
    GROUP BY m.id_marca, m.nombre
    ORDER BY total_anual DESC, m.nombre ASC;
END;
GO

-- R4: Ventas, pedidos y ticket promedio mensual (NULL si no hay pedidos)
CREATE OR ALTER PROCEDURE dbo.usp_R4_EvolucionMensual
    @Anio INT = 2026
AS
BEGIN
    SET NOCOUNT ON;

    WITH Meses AS (
        SELECT 1 AS mes UNION ALL SELECT 2 UNION ALL SELECT 3 UNION ALL SELECT 4
        UNION ALL SELECT 5 UNION ALL SELECT 6 UNION ALL SELECT 7 UNION ALL SELECT 8
        UNION ALL SELECT 9 UNION ALL SELECT 10 UNION ALL SELECT 11 UNION ALL SELECT 12
    ),
    PedidosMes AS (
        SELECT
            MONTH(fecha_pedido) AS mes,
            COUNT(DISTINCT id_pedido) AS total_pedidos,
            CAST(SUM(total_pedido) AS DECIMAL(12,2)) AS ventas_totales
        FROM dbo.Pedidos AS pe
        INNER JOIN dbo.Estados_Pedido AS ep ON pe.id_estado = ep.id_estado
        WHERE YEAR(fecha_pedido) = @Anio
          AND ep.nombre_estado IN (N'Confirmado', N'En preparación', N'Enviado', N'Entregado')
        GROUP BY MONTH(fecha_pedido)
    )
    SELECT
        @Anio AS anio,
        ms.mes,
        DATEFROMPARTS(@Anio, ms.mes, 1) AS inicio_mes,
        ISNULL(pm.total_pedidos, 0) AS total_pedidos,
        CAST(ISNULL(pm.ventas_totales, 0.00) AS DECIMAL(12,2)) AS ventas_totales,
        CASE
            WHEN ISNULL(pm.total_pedidos, 0) = 0 THEN NULL
            ELSE CAST(pm.ventas_totales / pm.total_pedidos AS DECIMAL(12,2))
        END AS ticket_promedio
    FROM Meses AS ms
    LEFT JOIN PedidosMes AS pm ON ms.mes = pm.mes
    ORDER BY ms.mes;
END;
GO

-- R5: Top 10 productos por unidades vendidas y Top 10 por ingresos netos
CREATE OR ALTER PROCEDURE dbo.usp_R5_ProductosMasVendidos
AS
BEGIN
    SET NOCOUNT ON;

    SELECT TOP (10)
        N'Por Unidades' AS ranking_tipo,
        id_producto,
        sku,
        producto,
        marca,
        categoria,
        SUM(cantidad) AS unidades_vendidas,
        CAST(SUM(ingreso_neto) AS DECIMAL(12,2)) AS ingresos_netos
    FROM dbo.vw_Ventas_Validas
    GROUP BY id_producto, sku, producto, marca, categoria
    ORDER BY unidades_vendidas DESC, ingresos_netos DESC;

    SELECT TOP (10)
        N'Por Ingresos Netos' AS ranking_tipo,
        id_producto,
        sku,
        producto,
        marca,
        categoria,
        SUM(cantidad) AS unidades_vendidas,
        CAST(SUM(ingreso_neto) AS DECIMAL(12,2)) AS ingresos_netos
    FROM dbo.vw_Ventas_Validas
    GROUP BY id_producto, sku, producto, marca, categoria
    ORDER BY ingresos_netos DESC, unidades_vendidas DESC;
END;
GO

-- R6: Productos bajo stock_minimo, unidades faltantes y costo de reposición
CREATE OR ALTER PROCEDURE dbo.usp_R6_InventarioCritico
AS
BEGIN
    SET NOCOUNT ON;

    SELECT
        p.id_producto,
        p.sku,
        p.nombre AS producto,
        c.nombre AS categoria,
        m.nombre AS marca,
        p.stock_actual,
        p.stock_minimo,
        CASE
            WHEN p.stock_minimo > p.stock_actual THEN p.stock_minimo - p.stock_actual
            ELSE 0
        END AS unidades_faltantes,
        CAST(
            CASE
                WHEN p.stock_minimo > p.stock_actual THEN (p.stock_minimo - p.stock_actual) * p.costo_unitario
                ELSE 0
            END AS DECIMAL(12,2)
        ) AS costo_reposicion
    FROM dbo.Productos AS p
    INNER JOIN dbo.Categorias AS c ON p.id_categoria = c.id_categoria
    INNER JOIN dbo.Marcas AS m ON p.id_marca = m.id_marca
    WHERE p.activo = 1
      AND p.stock_actual < p.stock_minimo
    ORDER BY unidades_faltantes DESC, costo_reposicion DESC;
END;
GO

-- R7: Ingreso neto, costo histórico y utilidad bruta por categoría
CREATE OR ALTER PROCEDURE dbo.usp_R7_RentabilidadCategoria
AS
BEGIN
    SET NOCOUNT ON;

    SELECT
        c.id_categoria,
        c.nombre AS categoria,
        CAST(ISNULL(SUM(vv.ingreso_neto), 0) AS DECIMAL(12,2)) AS ingreso_neto,
        CAST(ISNULL(SUM(vv.costo_total_linea), 0) AS DECIMAL(12,2)) AS costo_historico,
        CAST(ISNULL(SUM(vv.utilidad_bruta_linea), 0) AS DECIMAL(12,2)) AS utilidad_bruta,
        CASE
            WHEN ISNULL(SUM(vv.ingreso_neto), 0) = 0 THEN NULL
            ELSE CAST((SUM(vv.utilidad_bruta_linea) / SUM(vv.ingreso_neto)) * 100.0 AS DECIMAL(6,2))
        END AS margen_bruto_pct
    FROM dbo.Categorias AS c
    LEFT JOIN dbo.vw_Ventas_Validas AS vv ON c.id_categoria = vv.id_categoria
    GROUP BY c.id_categoria, c.nombre
    ORDER BY utilidad_bruta DESC, ingreso_neto DESC;
END;
GO

-- R8: Clientes sin compras históricas o en un período específico (NOT EXISTS)
CREATE OR ALTER PROCEDURE dbo.usp_R8_ClientesSinCompras
    @FechaInicio DATE = NULL,
    @FechaFin DATE = NULL
AS
BEGIN
    SET NOCOUNT ON;

    SELECT
        cl.id_cliente,
        cl.nombre_completo AS cliente,
        cl.correo,
        cl.ciudad,
        cl.fecha_registro
    FROM dbo.Clientes AS cl
    WHERE cl.activo = 1
      AND NOT EXISTS (
          SELECT 1
          FROM dbo.Pedidos AS pe
          INNER JOIN dbo.Estados_Pedido AS ep ON pe.id_estado = ep.id_estado
          WHERE pe.id_cliente = cl.id_cliente
            AND ep.nombre_estado IN (N'Confirmado', N'En preparación', N'Enviado', N'Entregado')
            AND (@FechaInicio IS NULL OR CAST(pe.fecha_pedido AS DATE) >= @FechaInicio)
            AND (@FechaFin IS NULL OR CAST(pe.fecha_pedido AS DATE) <= @FechaFin)
      )
    ORDER BY cl.id_cliente;
END;
GO

-- R9: Variación absoluta y porcentual mes a mes utilizando LAG()
CREATE OR ALTER PROCEDURE dbo.usp_R9_ComparacionTemporalMensual
    @Anio INT = 2026
AS
BEGIN
    SET NOCOUNT ON;

    WITH SerieMensual AS (
        SELECT
            ms.mes,
            DATEFROMPARTS(@Anio, ms.mes, 1) AS inicio_mes,
            CAST(ISNULL(SUM(vv.ingreso_neto), 0) AS DECIMAL(12,2)) AS ingreso_neto_mes
        FROM (
            SELECT 1 AS mes UNION ALL SELECT 2 UNION ALL SELECT 3 UNION ALL SELECT 4
            UNION ALL SELECT 5 UNION ALL SELECT 6 UNION ALL SELECT 7 UNION ALL SELECT 8
            UNION ALL SELECT 9 UNION ALL SELECT 10 UNION ALL SELECT 11 UNION ALL SELECT 12
        ) AS ms
        LEFT JOIN dbo.vw_Ventas_Validas AS vv
            ON vv.anio = @Anio AND vv.mes = ms.mes
        GROUP BY ms.mes
    )
    SELECT
        mes,
        inicio_mes,
        ingreso_neto_mes,
        LAG(ingreso_neto_mes) OVER (ORDER BY mes) AS ingreso_mes_anterior,
        CAST(ingreso_neto_mes - LAG(ingreso_neto_mes) OVER (ORDER BY mes) AS DECIMAL(12,2)) AS variacion_absoluta,
        CASE
            WHEN LAG(ingreso_neto_mes) OVER (ORDER BY mes) IS NULL
              OR LAG(ingreso_neto_mes) OVER (ORDER BY mes) = 0 THEN NULL
            ELSE CAST(
                ((ingreso_neto_mes - LAG(ingreso_neto_mes) OVER (ORDER BY mes))
                 / LAG(ingreso_neto_mes) OVER (ORDER BY mes)) * 100.0
                AS DECIMAL(8,2)
            )
        END AS variacion_porcentual
    FROM SerieMensual
    ORDER BY mes;
END;
GO

-- R10: Listado general de pedidos filtrable por rango de fechas y estado (incluye cancelados)
CREATE OR ALTER PROCEDURE dbo.usp_R10_ResumenPedidos
    @FechaInicio DATE = NULL,
    @FechaFin DATE = NULL,
    @EstadoPedido NVARCHAR(30) = NULL
AS
BEGIN
    SET NOCOUNT ON;

    SELECT
        id_pedido,
        fecha_pedido,
        id_cliente,
        cliente,
        ciudad,
        estado_pedido,
        es_venta_valida,
        total_unidades,
        subtotal,
        descuento_total,
        costo_envio,
        total_pedido,
        estado_pago,
        estado_envio
    FROM dbo.vw_Resumen_Pedidos
    WHERE (@FechaInicio IS NULL OR CAST(fecha_pedido AS DATE) >= @FechaInicio)
      AND (@FechaFin IS NULL OR CAST(fecha_pedido AS DATE) <= @FechaFin)
      AND (@EstadoPedido IS NULL OR estado_pedido = @EstadoPedido)
    ORDER BY fecha_pedido DESC, id_pedido DESC;
END;
GO

-- A1: Una fila por línea vendida (sin datos personales sensibles)
CREATE OR ALTER PROCEDURE dbo.usp_A1_DetalleVentasPlano
AS
BEGIN
    SET NOCOUNT ON;

    SELECT
        id_pedido,
        id_pedido_linea,
        fecha_pedido,
        inicio_mes,
        id_cliente,
        id_producto,
        sku,
        producto,
        id_marca,
        marca,
        id_categoria,
        categoria,
        estado_pedido,
        cantidad,
        precio_unitario_historico,
        costo_unitario_historico,
        descuento_linea,
        ingreso_neto,
        costo_total_linea,
        utilidad_bruta_linea
    FROM dbo.vw_Ventas_Validas
    ORDER BY fecha_pedido, id_pedido, id_pedido_linea;
END;
GO

-- A2: Una fila por combinación (inicio_mes, id_categoria) del año (formato largo)
CREATE OR ALTER PROCEDURE dbo.usp_A2_SerieMensualCategoria
    @Anio INT = 2026
AS
BEGIN
    SET NOCOUNT ON;

    WITH Meses AS (
        SELECT 1 AS mes UNION ALL SELECT 2 UNION ALL SELECT 3 UNION ALL SELECT 4
        UNION ALL SELECT 5 UNION ALL SELECT 6 UNION ALL SELECT 7 UNION ALL SELECT 8
        UNION ALL SELECT 9 UNION ALL SELECT 10 UNION ALL SELECT 11 UNION ALL SELECT 12
    )
    SELECT
        DATEFROMPARTS(@Anio, ms.mes, 1) AS inicio_mes,
        c.id_categoria,
        c.nombre AS categoria,
        ISNULL(SUM(vv.cantidad), 0) AS unidades_vendidas,
        CAST(ISNULL(SUM(vv.ingreso_neto), 0) AS DECIMAL(12,2)) AS ingreso_neto,
        CAST(ISNULL(SUM(vv.costo_total_linea), 0) AS DECIMAL(12,2)) AS costo_historico,
        CAST(ISNULL(SUM(vv.utilidad_bruta_linea), 0) AS DECIMAL(12,2)) AS utilidad_bruta
    FROM Meses AS ms
    CROSS JOIN dbo.Categorias AS c
    LEFT JOIN dbo.vw_Ventas_Validas AS vv
        ON vv.anio = @Anio
       AND vv.mes = ms.mes
       AND vv.id_categoria = c.id_categoria
    GROUP BY ms.mes, c.id_categoria, c.nombre
    ORDER BY inicio_mes, c.id_categoria;
END;
GO

-- A3: Una fila por cliente a una @FechaCorte (recencia, frecuencia y monto acumulado)
CREATE OR ALTER PROCEDURE dbo.usp_A3_PerfilClientesCorte
    @FechaCorte DATE = NULL
AS
BEGIN
    SET NOCOUNT ON;

    DECLARE @Corte DATE = ISNULL(@FechaCorte, CAST(GETDATE() AS DATE));

    SELECT
        cl.id_cliente,
        cl.ciudad,
        cl.pais,
        cl.activo,
        MAX(CAST(vv.fecha_pedido AS DATE)) AS ultima_compra,
        CASE
            WHEN MAX(vv.fecha_pedido) IS NULL THEN NULL
            ELSE DATEDIFF(DAY, CAST(MAX(vv.fecha_pedido) AS DATE), @Corte)
        END AS recencia_dias,
        COUNT(DISTINCT vv.id_pedido) AS frecuencia_pedidos,
        CAST(ISNULL(SUM(vv.ingreso_neto), 0) AS DECIMAL(12,2)) AS monto_acumulado
    FROM dbo.Clientes AS cl
    LEFT JOIN dbo.vw_Ventas_Validas AS vv
        ON cl.id_cliente = vv.id_cliente
       AND CAST(vv.fecha_pedido AS DATE) <= @Corte
    GROUP BY cl.id_cliente, cl.ciudad, cl.pais, cl.activo
    ORDER BY cl.id_cliente;
END;
GO

-- A4: Una fila por par único (SKU_A, SKU_B) co-ocurrente en pedidos válidos
CREATE OR ALTER PROCEDURE dbo.usp_A4_CanastaProductos
AS
BEGIN
    SET NOCOUNT ON;

    WITH LineasValidas AS (
        SELECT DISTINCT
            id_pedido,
            sku
        FROM dbo.vw_Ventas_Validas
    )
    SELECT
        a.sku AS SKU_A,
        b.sku AS SKU_B,
        COUNT(*) AS pedidos_co_ocurrentes
    FROM LineasValidas AS a
    INNER JOIN LineasValidas AS b
        ON a.id_pedido = b.id_pedido
       AND a.sku < b.sku
    GROUP BY a.sku, b.sku
    ORDER BY pedidos_co_ocurrentes DESC, SKU_A ASC, SKU_B ASC;
END;
GO

-- A5: Controles de integridad (SKU duplicado, categoría ausente, cuadre de pedido y stock negativo)
CREATE OR ALTER PROCEDURE dbo.usp_A5_CalidadDatos
AS
BEGIN
    SET NOCOUNT ON;

    SELECT
        N'SKU duplicado' AS control_calidad,
        COUNT(*) AS registros_con_anomalia
    FROM (
        SELECT sku
        FROM dbo.Productos
        GROUP BY sku
        HAVING COUNT(*) > 1
    ) AS d_sku

    UNION ALL

    SELECT
        N'Categoría ausente o inactiva en producto activo',
        COUNT(*)
    FROM dbo.Productos AS p
    LEFT JOIN dbo.Categorias AS c ON p.id_categoria = c.id_categoria
    WHERE p.activo = 1
      AND (c.id_categoria IS NULL OR c.activo = 0)

    UNION ALL

    SELECT
        N'Descuadre en total de pedido',
        COUNT(*)
    FROM dbo.Pedidos AS pe
    WHERE ABS(pe.total_pedido - ((pe.subtotal - pe.descuento_total) + pe.costo_envio)) > 0.01

    UNION ALL

    SELECT
        N'Stock negativo en productos',
        COUNT(*)
    FROM dbo.Productos
    WHERE stock_actual < 0;
END;
GO
