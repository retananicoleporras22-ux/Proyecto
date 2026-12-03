# Justificación de Índices — TecnoNovaDB

## 1. Estrategia de Indexación
En **TecnoNovaDB**, cada tabla cuenta con su **clave primaria agrupada (`PRIMARY KEY CLUSTERED`)** que ordena físicamente los datos por identificador. Sobre esa base se crearon **6 índices no agrupados (`NONCLUSTERED`)** con columnas `INCLUDE` orientados a acelerar los patrones de consulta más frecuentes del catálogo, el ciclo de compra y los procedimientos analíticos (`R1`–`R10` y `A1`–`A5`) sin sobrecargar innecesariamente las escrituras.

---

## 2. Detalle e Impacto de Cada Índice No Agrupado

### 2.1 `IX_Productos_Categoria_Activo`
- **Tabla:** `dbo.Productos`
- **Columnas clave:** `(id_categoria, activo)`
- **Columnas incluidas (`INCLUDE`):** `(sku, nombre, id_marca, precio_venta, costo_unitario, stock_actual, stock_minimo)`
- **Justificación:** Acelera la búsqueda y filtrado del catálogo por categoría y estado activo (`usp_Catalogo_Buscar`), así como las consultas de rentabilidad y existencias por categoría (`usp_R7_RentabilidadCategoria` y `usp_R6_InventarioCritico`). Al incluir los campos proyectados en `INCLUDE`, permite lecturas de cobertura (*index-only / covering scan*) evitando *key lookups* frecuentes sobre `Productos`.

### 2.2 `IX_Productos_Marca_Activo`
- **Tabla:** `dbo.Productos`
- **Columnas clave:** `(id_marca, activo)`
- **Columnas incluidas (`INCLUDE`):** `(sku, nombre, id_categoria, precio_venta, stock_actual)`
- **Justificación:** Optimiza el filtrado de productos por marca y disponibilidad (`usp_Catalogo_Buscar` con `@IdMarca`) y las uniones entre `Marcas` y `Productos` utilizadas en los reportes de ventas mensuales por marca (`usp_R3_VentasMensualesPorMarca`).

### 2.3 `IX_Pedidos_Fecha_Estado`
- **Tabla:** `dbo.Pedidos`
- **Columnas clave:** `(fecha_pedido, id_estado)`
- **Columnas incluidas (`INCLUDE`):** `(id_cliente, subtotal, descuento_total, costo_envio, total_pedido)`
- **Justificación:** Es clave para las consultas filtradas por rango de fechas y estado de pedido, como `usp_R4_EvolucionMensual`, `usp_R9_ComparacionTemporalMensual` y `usp_R10_ResumenPedidos`, reduciendo el escaneo completo de `Pedidos` cuando se evalúan períodos específicos.

### 2.4 `IX_Pedidos_Cliente_Estado`
- **Tabla:** `dbo.Pedidos`
- **Columnas clave:** `(id_cliente, id_estado)`
- **Columnas incluidas (`INCLUDE`):** `(fecha_pedido, total_pedido)`
- **Justificación:** Mejora el rendimiento de consultas por cliente y estado válido/cancelado, tales como `usp_R1_Top5Clientes`, `usp_R8_ClientesSinCompras` (mediante `NOT EXISTS`), `usp_A3_PerfilClientesCorte` y `usp_HistorialPedido_PorCliente`.

### 2.5 `IX_Pedido_Lineas_Producto`
- **Tabla:** `dbo.Pedido_Lineas`
- **Columnas clave:** `(id_producto)`
- **Columnas incluidas (`INCLUDE`):** `(id_pedido, cantidad, precio_unitario_historico, costo_unitario_historico, descuento_linea)`
- **Justificación:** Facilita las agregaciones por producto y las uniones desde `Productos` o `vw_Ventas_Validas` hacia `Pedido_Lineas`, beneficiando `usp_R5_ProductosMasVendidos`, `usp_R7_RentabilidadCategoria` y `usp_A1_DetalleVentasPlano`, además de respaldar la integridad referencial al consultar historial por producto.

### 2.6 `IX_Movimientos_Inventario_Producto_Fecha`
- **Tabla:** `dbo.Movimientos_Inventario`
- **Columnas clave:** `(id_producto, fecha_movimiento)`
- **Columnas incluidas (`INCLUDE`):** `(tipo_movimiento, cantidad, referencia)`
- **Justificación:** Permite consultar la trazabilidad cronológica de entradas, salidas, ajustes y devoluciones por producto de forma ordenada, apoyando auditorías de stock y verificaciones operativas (`usp_Inventario_RegistrarMovimiento` y `usp_Compra_Realizar`).

---

## 3. Balance entre Lectura y Escritura
No se indexaron columnas de baja selectividad aisladas (como `activo` o `estado_pago` por sí solas) ni todas las columnas de todas las tablas, evitando costos extra de mantenimiento de índices en inserciones/actualizaciones de pedidos, líneas y movimientos de inventario.
