IF DB_ID(N'TecnoNovaDB') IS NULL
BEGIN
    CREATE DATABASE TecnoNovaDB;
END
GO

USE TecnoNovaDB;
GO

-- Catálogos maestros
CREATE TABLE dbo.Marcas (
    id_marca INT IDENTITY(1,1) NOT NULL,
    nombre NVARCHAR(100) NOT NULL,
    pais_origen NVARCHAR(60) NULL,
    activo BIT NOT NULL CONSTRAINT DF_Marcas_activo DEFAULT (1),
    fecha_creacion DATETIME2(0) NOT NULL CONSTRAINT DF_Marcas_fecha DEFAULT (SYSDATETIME()),
    CONSTRAINT PK_Marcas PRIMARY KEY CLUSTERED (id_marca),
    CONSTRAINT UQ_Marcas_nombre UNIQUE (nombre)
);

CREATE TABLE dbo.Categorias (
    id_categoria INT IDENTITY(1,1) NOT NULL,
    nombre NVARCHAR(100) NOT NULL,
    descripcion NVARCHAR(250) NULL,
    activo BIT NOT NULL CONSTRAINT DF_Categorias_activo DEFAULT (1),
    fecha_creacion DATETIME2(0) NOT NULL CONSTRAINT DF_Categorias_fecha DEFAULT (SYSDATETIME()),
    CONSTRAINT PK_Categorias PRIMARY KEY CLUSTERED (id_categoria),
    CONSTRAINT UQ_Categorias_nombre UNIQUE (nombre)
);

CREATE TABLE dbo.Productos (
    id_producto INT IDENTITY(1,1) NOT NULL,
    sku NVARCHAR(40) NOT NULL,
    nombre NVARCHAR(150) NOT NULL,
    id_marca INT NOT NULL,
    id_categoria INT NOT NULL,
    precio_venta DECIMAL(12,2) NOT NULL,
    costo_unitario DECIMAL(12,2) NOT NULL,
    stock_actual INT NOT NULL CONSTRAINT DF_Productos_stock DEFAULT (0),
    stock_minimo INT NOT NULL CONSTRAINT DF_Productos_stock_min DEFAULT (5),
    activo BIT NOT NULL CONSTRAINT DF_Productos_activo DEFAULT (1),
    fecha_creacion DATETIME2(0) NOT NULL CONSTRAINT DF_Productos_fecha DEFAULT (SYSDATETIME()),
    CONSTRAINT PK_Productos PRIMARY KEY CLUSTERED (id_producto),
    CONSTRAINT UQ_Productos_sku UNIQUE (sku),
    CONSTRAINT FK_Productos_Marcas FOREIGN KEY (id_marca) REFERENCES dbo.Marcas(id_marca),
    CONSTRAINT FK_Productos_Categorias FOREIGN KEY (id_categoria) REFERENCES dbo.Categorias(id_categoria),
    CONSTRAINT CK_Productos_precio CHECK (precio_venta >= 0),
    CONSTRAINT CK_Productos_costo CHECK (costo_unitario >= 0),
    CONSTRAINT CK_Productos_stock CHECK (stock_actual >= 0),
    CONSTRAINT CK_Productos_stock_min CHECK (stock_minimo >= 0)
);

CREATE TABLE dbo.Clientes (
    id_cliente INT IDENTITY(1,1) NOT NULL,
    nombre_completo NVARCHAR(150) NOT NULL,
    correo NVARCHAR(150) NOT NULL,
    telefono NVARCHAR(30) NULL,
    ciudad NVARCHAR(80) NULL,
    pais NVARCHAR(60) NOT NULL CONSTRAINT DF_Clientes_pais DEFAULT (N'Costa Rica'),
    activo BIT NOT NULL CONSTRAINT DF_Clientes_activo DEFAULT (1),
    fecha_registro DATETIME2(0) NOT NULL CONSTRAINT DF_Clientes_fecha DEFAULT (SYSDATETIME()),
    CONSTRAINT PK_Clientes PRIMARY KEY CLUSTERED (id_cliente),
    CONSTRAINT UQ_Clientes_correo UNIQUE (correo)
);

CREATE TABLE dbo.Direcciones_Envio (
    id_direccion INT IDENTITY(1,1) NOT NULL,
    id_cliente INT NOT NULL,
    alias NVARCHAR(60) NOT NULL,
    provincia NVARCHAR(60) NOT NULL,
    canton NVARCHAR(60) NOT NULL,
    detalle_direccion NVARCHAR(250) NOT NULL,
    es_principal BIT NOT NULL CONSTRAINT DF_Direcciones_principal DEFAULT (0),
    CONSTRAINT PK_Direcciones_Envio PRIMARY KEY CLUSTERED (id_direccion),
    CONSTRAINT FK_Direcciones_Clientes FOREIGN KEY (id_cliente) REFERENCES dbo.Clientes(id_cliente)
);

CREATE TABLE dbo.Promociones (
    id_promocion INT IDENTITY(1,1) NOT NULL,
    codigo NVARCHAR(40) NOT NULL,
    descripcion NVARCHAR(200) NOT NULL,
    porcentaje_descuento DECIMAL(5,2) NOT NULL,
    fecha_inicio DATE NOT NULL,
    fecha_fin DATE NOT NULL,
    activa BIT NOT NULL CONSTRAINT DF_Promociones_activa DEFAULT (1),
    CONSTRAINT PK_Promociones PRIMARY KEY CLUSTERED (id_promocion),
    CONSTRAINT UQ_Promociones_codigo UNIQUE (codigo),
    CONSTRAINT CK_Promociones_pct CHECK (porcentaje_descuento > 0 AND porcentaje_descuento <= 100),
    CONSTRAINT CK_Promociones_fechas CHECK (fecha_fin >= fecha_inicio)
);

CREATE TABLE dbo.Producto_Promociones (
    id_producto INT NOT NULL,
    id_promocion INT NOT NULL,
    CONSTRAINT PK_Producto_Promociones PRIMARY KEY CLUSTERED (id_producto, id_promocion),
    CONSTRAINT FK_PP_Productos FOREIGN KEY (id_producto) REFERENCES dbo.Productos(id_producto),
    CONSTRAINT FK_PP_Promociones FOREIGN KEY (id_promocion) REFERENCES dbo.Promociones(id_promocion)
);

-- Carrito de compras
CREATE TABLE dbo.Carritos (
    id_carrito INT IDENTITY(1,1) NOT NULL,
    id_cliente INT NOT NULL,
    estado NVARCHAR(20) NOT NULL CONSTRAINT DF_Carritos_estado DEFAULT (N'Activo'),
    fecha_creacion DATETIME2(0) NOT NULL CONSTRAINT DF_Carritos_creacion DEFAULT (SYSDATETIME()),
    fecha_actualizacion DATETIME2(0) NOT NULL CONSTRAINT DF_Carritos_actualizacion DEFAULT (SYSDATETIME()),
    CONSTRAINT PK_Carritos PRIMARY KEY CLUSTERED (id_carrito),
    CONSTRAINT FK_Carritos_Clientes FOREIGN KEY (id_cliente) REFERENCES dbo.Clientes(id_cliente),
    CONSTRAINT CK_Carritos_estado CHECK (estado IN (N'Activo', N'Convertido', N'Abandonado'))
);

CREATE TABLE dbo.Carrito_Lineas (
    id_carrito_linea INT IDENTITY(1,1) NOT NULL,
    id_carrito INT NOT NULL,
    id_producto INT NOT NULL,
    cantidad INT NOT NULL,
    CONSTRAINT PK_Carrito_Lineas PRIMARY KEY CLUSTERED (id_carrito_linea),
    CONSTRAINT FK_CL_Carritos FOREIGN KEY (id_carrito) REFERENCES dbo.Carritos(id_carrito),
    CONSTRAINT FK_CL_Productos FOREIGN KEY (id_producto) REFERENCES dbo.Productos(id_producto),
    CONSTRAINT UQ_CL_Carrito_Producto UNIQUE (id_carrito, id_producto),
    CONSTRAINT CK_CL_cantidad CHECK (cantidad > 0)
);

-- Pedidos, líneas, pagos, envíos e historial
CREATE TABLE dbo.Estados_Pedido (
    id_estado TINYINT NOT NULL,
    nombre_estado NVARCHAR(30) NOT NULL,
    orden_flujo TINYINT NOT NULL,
    es_cancelable BIT NOT NULL,
    CONSTRAINT PK_Estados_Pedido PRIMARY KEY CLUSTERED (id_estado),
    CONSTRAINT UQ_Estados_Pedido_nombre UNIQUE (nombre_estado)
);

CREATE TABLE dbo.Pedidos (
    id_pedido INT IDENTITY(1,1) NOT NULL,
    id_cliente INT NOT NULL,
    id_direccion INT NOT NULL,
    id_promocion INT NULL,
    id_estado TINYINT NOT NULL,
    subtotal DECIMAL(12,2) NOT NULL CONSTRAINT DF_Pedidos_subtotal DEFAULT (0),
    descuento_total DECIMAL(12,2) NOT NULL CONSTRAINT DF_Pedidos_desc DEFAULT (0),
    costo_envio DECIMAL(12,2) NOT NULL CONSTRAINT DF_Pedidos_envio DEFAULT (0),
    total_pedido DECIMAL(12,2) NOT NULL CONSTRAINT DF_Pedidos_total DEFAULT (0),
    fecha_pedido DATETIME2(0) NOT NULL CONSTRAINT DF_Pedidos_fecha DEFAULT (SYSDATETIME()),
    CONSTRAINT PK_Pedidos PRIMARY KEY CLUSTERED (id_pedido),
    CONSTRAINT FK_Pedidos_Clientes FOREIGN KEY (id_cliente) REFERENCES dbo.Clientes(id_cliente),
    CONSTRAINT FK_Pedidos_Direcciones FOREIGN KEY (id_direccion) REFERENCES dbo.Direcciones_Envio(id_direccion),
    CONSTRAINT FK_Pedidos_Promociones FOREIGN KEY (id_promocion) REFERENCES dbo.Promociones(id_promocion),
    CONSTRAINT FK_Pedidos_Estados FOREIGN KEY (id_estado) REFERENCES dbo.Estados_Pedido(id_estado),
    CONSTRAINT CK_Pedidos_montos CHECK (subtotal >= 0 AND descuento_total >= 0 AND costo_envio >= 0 AND total_pedido >= 0)
);

CREATE TABLE dbo.Pedido_Lineas (
    id_pedido_linea INT IDENTITY(1,1) NOT NULL,
    id_pedido INT NOT NULL,
    id_producto INT NOT NULL,
    cantidad INT NOT NULL,
    precio_unitario_historico DECIMAL(12,2) NOT NULL,
    costo_unitario_historico DECIMAL(12,2) NOT NULL,
    descuento_linea DECIMAL(12,2) NOT NULL CONSTRAINT DF_PL_descuento DEFAULT (0),
    CONSTRAINT PK_Pedido_Lineas PRIMARY KEY CLUSTERED (id_pedido_linea),
    CONSTRAINT FK_PL_Pedidos FOREIGN KEY (id_pedido) REFERENCES dbo.Pedidos(id_pedido),
    CONSTRAINT FK_PL_Productos FOREIGN KEY (id_producto) REFERENCES dbo.Productos(id_producto),
    CONSTRAINT UQ_PL_Pedido_Producto UNIQUE (id_pedido, id_producto),
    CONSTRAINT CK_PL_cantidad CHECK (cantidad > 0),
    CONSTRAINT CK_PL_precios CHECK (precio_unitario_historico >= 0 AND costo_unitario_historico >= 0 AND descuento_linea >= 0)
);

CREATE TABLE dbo.Pedido_Historial_Estados (
    id_historial INT IDENTITY(1,1) NOT NULL,
    id_pedido INT NOT NULL,
    id_estado_anterior TINYINT NULL,
    id_estado_nuevo TINYINT NOT NULL,
    comentario NVARCHAR(250) NULL,
    fecha_cambio DATETIME2(0) NOT NULL CONSTRAINT DF_PHE_fecha DEFAULT (SYSDATETIME()),
    usuario_cambio SYSNAME NOT NULL CONSTRAINT DF_PHE_usuario DEFAULT (SUSER_SNAME()),
    CONSTRAINT PK_Pedido_Historial_Estados PRIMARY KEY CLUSTERED (id_historial),
    CONSTRAINT FK_PHE_Pedidos FOREIGN KEY (id_pedido) REFERENCES dbo.Pedidos(id_pedido),
    CONSTRAINT FK_PHE_EstadoAnt FOREIGN KEY (id_estado_anterior) REFERENCES dbo.Estados_Pedido(id_estado),
    CONSTRAINT FK_PHE_EstadoNuevo FOREIGN KEY (id_estado_nuevo) REFERENCES dbo.Estados_Pedido(id_estado)
);

CREATE TABLE dbo.Metodos_Pago (
    id_metodo_pago TINYINT NOT NULL,
    nombre NVARCHAR(50) NOT NULL,
    activo BIT NOT NULL CONSTRAINT DF_MetodosPago_activo DEFAULT (1),
    CONSTRAINT PK_Metodos_Pago PRIMARY KEY CLUSTERED (id_metodo_pago),
    CONSTRAINT UQ_Metodos_Pago_nombre UNIQUE (nombre)
);

CREATE TABLE dbo.Pagos (
    id_pago INT IDENTITY(1,1) NOT NULL,
    id_pedido INT NOT NULL,
    id_metodo_pago TINYINT NOT NULL,
    monto DECIMAL(12,2) NOT NULL,
    estado_pago NVARCHAR(20) NOT NULL CONSTRAINT DF_Pagos_estado DEFAULT (N'Aprobado'),
    referencia_transaccion NVARCHAR(80) NOT NULL,
    fecha_pago DATETIME2(0) NOT NULL CONSTRAINT DF_Pagos_fecha DEFAULT (SYSDATETIME()),
    CONSTRAINT PK_Pagos PRIMARY KEY CLUSTERED (id_pago),
    CONSTRAINT FK_Pagos_Pedidos FOREIGN KEY (id_pedido) REFERENCES dbo.Pedidos(id_pedido),
    CONSTRAINT FK_Pagos_Metodos FOREIGN KEY (id_metodo_pago) REFERENCES dbo.Metodos_Pago(id_metodo_pago),
    CONSTRAINT CK_Pagos_monto CHECK (monto >= 0),
    CONSTRAINT CK_Pagos_estado CHECK (estado_pago IN (N'Pendiente', N'Aprobado', N'Rechazado', N'Reembolsado'))
);

CREATE TABLE dbo.Envios (
    id_envio INT IDENTITY(1,1) NOT NULL,
    id_pedido INT NOT NULL,
    transportista NVARCHAR(80) NOT NULL,
    numero_guia NVARCHAR(60) NULL,
    estado_envio NVARCHAR(25) NOT NULL CONSTRAINT DF_Envios_estado DEFAULT (N'Programado'),
    fecha_envio DATETIME2(0) NULL,
    fecha_entrega DATETIME2(0) NULL,
    CONSTRAINT PK_Envios PRIMARY KEY CLUSTERED (id_envio),
    CONSTRAINT UQ_Envios_pedido UNIQUE (id_pedido),
    CONSTRAINT FK_Envios_Pedidos FOREIGN KEY (id_pedido) REFERENCES dbo.Pedidos(id_pedido),
    CONSTRAINT CK_Envios_estado CHECK (estado_envio IN (N'Programado', N'En tránsito', N'Entregado', N'Cancelado'))
);

-- Inventario, reseñas y auditoría
CREATE TABLE dbo.Movimientos_Inventario (
    id_movimiento INT IDENTITY(1,1) NOT NULL,
    id_producto INT NOT NULL,
    tipo_movimiento NVARCHAR(20) NOT NULL,
    cantidad INT NOT NULL,
    referencia NVARCHAR(100) NULL,
    fecha_movimiento DATETIME2(0) NOT NULL CONSTRAINT DF_MovInv_fecha DEFAULT (SYSDATETIME()),
    CONSTRAINT PK_Movimientos_Inventario PRIMARY KEY CLUSTERED (id_movimiento),
    CONSTRAINT FK_MovInv_Productos FOREIGN KEY (id_producto) REFERENCES dbo.Productos(id_producto),
    CONSTRAINT CK_MovInv_tipo CHECK (tipo_movimiento IN (N'Entrada', N'Salida', N'Ajuste', N'Devolucion')),
    CONSTRAINT CK_MovInv_cantidad CHECK (cantidad <> 0)
);

CREATE TABLE dbo.Resenas_Productos (
    id_resena INT IDENTITY(1,1) NOT NULL,
    id_producto INT NOT NULL,
    id_cliente INT NOT NULL,
    calificacion TINYINT NOT NULL,
    comentario NVARCHAR(500) NULL,
    fecha_resena DATETIME2(0) NOT NULL CONSTRAINT DF_Resenas_fecha DEFAULT (SYSDATETIME()),
    CONSTRAINT PK_Resenas_Productos PRIMARY KEY CLUSTERED (id_resena),
    CONSTRAINT FK_Resenas_Productos FOREIGN KEY (id_producto) REFERENCES dbo.Productos(id_producto),
    CONSTRAINT FK_Resenas_Clientes FOREIGN KEY (id_cliente) REFERENCES dbo.Clientes(id_cliente),
    CONSTRAINT UQ_Resenas_Producto_Cliente UNIQUE (id_producto, id_cliente),
    CONSTRAINT CK_Resenas_calificacion CHECK (calificacion BETWEEN 1 AND 5)
);

CREATE TABLE dbo.Auditoria_Cambios (
    id_auditoria BIGINT IDENTITY(1,1) NOT NULL,
    tabla_afectada SYSNAME NOT NULL,
    id_registro NVARCHAR(50) NOT NULL,
    operacion NVARCHAR(10) NOT NULL,
    datos_anteriores NVARCHAR(MAX) NULL,
    datos_nuevos NVARCHAR(MAX) NULL,
    usuario_bd SYSNAME NOT NULL CONSTRAINT DF_Auditoria_usuario DEFAULT (SUSER_SNAME()),
    fecha_cambio DATETIME2(0) NOT NULL CONSTRAINT DF_Auditoria_fecha DEFAULT (SYSDATETIME()),
    CONSTRAINT PK_Auditoria_Cambios PRIMARY KEY CLUSTERED (id_auditoria),
    CONSTRAINT CK_Auditoria_operacion CHECK (operacion IN (N'INSERT', N'UPDATE', N'DELETE'))
);
GO

-- Catálogo base de estados y métodos de pago
INSERT INTO dbo.Estados_Pedido (id_estado, nombre_estado, orden_flujo, es_cancelable) VALUES
(1, N'Pendiente', 1, 1),
(2, N'Confirmado', 2, 1),
(3, N'En preparación', 3, 1),
(4, N'Enviado', 4, 0),
(5, N'Entregado', 5, 0),
(6, N'Cancelado', 6, 0);

INSERT INTO dbo.Metodos_Pago (id_metodo_pago, nombre, activo) VALUES
(1, N'Tarjeta de Crédito/Débito', 1),
(2, N'Transferencia Bancaria', 1),
(3, N'SINPE Móvil', 1),
(4, N'Pago Contra Entrega', 1);
GO

-- Índices no agrupados para consultas operativas y analíticas
CREATE NONCLUSTERED INDEX IX_Productos_Categoria_Activo
    ON dbo.Productos (id_categoria, activo)
    INCLUDE (sku, nombre, id_marca, precio_venta, costo_unitario, stock_actual, stock_minimo);

CREATE NONCLUSTERED INDEX IX_Productos_Marca_Activo
    ON dbo.Productos (id_marca, activo)
    INCLUDE (sku, nombre, id_categoria, precio_venta, stock_actual);

CREATE NONCLUSTERED INDEX IX_Pedidos_Fecha_Estado
    ON dbo.Pedidos (fecha_pedido, id_estado)
    INCLUDE (id_cliente, subtotal, descuento_total, costo_envio, total_pedido);

CREATE NONCLUSTERED INDEX IX_Pedidos_Cliente_Estado
    ON dbo.Pedidos (id_cliente, id_estado)
    INCLUDE (fecha_pedido, total_pedido);

CREATE NONCLUSTERED INDEX IX_Pedido_Lineas_Producto
    ON dbo.Pedido_Lineas (id_producto)
    INCLUDE (id_pedido, cantidad, precio_unitario_historico, costo_unitario_historico, descuento_linea);

CREATE NONCLUSTERED INDEX IX_Movimientos_Inventario_Producto_Fecha
    ON dbo.Movimientos_Inventario (id_producto, fecha_movimiento)
    INCLUDE (tipo_movimiento, cantidad, referencia);
GO
