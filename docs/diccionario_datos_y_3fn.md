# Diccionario de Datos y Normalización (3FN) — TecnoNovaDB

## 1. Visión General del Modelo
**TecnoNovaDB** es una base de datos relacional diseñada en **Microsoft SQL Server** para gestionar la operación de un comercio electrónico tecnológico y su capa de analítica/reporteo. El modelo consta de **19 tablas** organizadas en dominios funcionales:

- **Catálogos y productos:** `Marcas`, `Categorias`, `Productos`, `Promociones`, `Producto_Promociones`.
- **Clientes y direcciones:** `Clientes`, `Direcciones_Envio`.
- **Carrito y ciclo de compra:** `Carritos`, `Carrito_Lineas`, `Estados_Pedido`, `Pedidos`, `Pedido_Lineas`, `Pedido_Historial_Estados`.
- **Pagos y logística:** `Metodos_Pago`, `Pagos`, `Envios`.
- **Inventario, reputación y auditoría:** `Movimientos_Inventario`, `Resenas_Productos`, `Auditoria_Cambios`.

---

## 2. Diccionario de Datos por Tabla

### 2.1 `dbo.Marcas`
Almacena las marcas de productos tecnológicos disponibles en el catálogo.
| Columna | Tipo de Dato | Nulabilidad | Restricciones / Reglas | Descripción |
| :--- | :--- | :--- | :--- | :--- |
| `id_marca` | `INT` | `NOT NULL` | `IDENTITY(1,1)`, `PK` | Identificador único de la marca. |
| `nombre` | `NVARCHAR(100)` | `NOT NULL` | `UNIQUE` | Nombre oficial de la marca. |
| `pais_origen` | `NVARCHAR(60)` | `NULL` | — | País de origen de la marca. |
| `activo` | `BIT` | `NOT NULL` | `DEFAULT (1)` | Indica si la marca está activa (`1`) o inactiva (`0`). |
| `fecha_creacion` | `DATETIME2(0)` | `NOT NULL` | `DEFAULT (SYSDATETIME())` | Fecha y hora de creación del registro. |

### 2.2 `dbo.Categorias`
Almacena las categorías comerciales para clasificar los productos.
| Columna | Tipo de Dato | Nulabilidad | Restricciones / Reglas | Descripción |
| :--- | :--- | :--- | :--- | :--- |
| `id_categoria` | `INT` | `NOT NULL` | `IDENTITY(1,1)`, `PK` | Identificador único de la categoría. |
| `nombre` | `NVARCHAR(100)` | `NOT NULL` | `UNIQUE` | Nombre de la categoría. |
| `descripcion` | `NVARCHAR(250)` | `NULL` | — | Descripción funcional de la categoría. |
| `activo` | `BIT` | `NOT NULL` | `DEFAULT (1)` | Estado de disponibilidad de la categoría. |
| `fecha_creacion` | `DATETIME2(0)` | `NOT NULL` | `DEFAULT (SYSDATETIME())` | Fecha y hora de registro. |

### 2.3 `dbo.Productos`
Entidad principal del catálogo con precios, costos e inventario actual.
| Columna | Tipo de Dato | Nulabilidad | Restricciones / Reglas | Descripción |
| :--- | :--- | :--- | :--- | :--- |
| `id_producto` | `INT` | `NOT NULL` | `IDENTITY(1,1)`, `PK` | Identificador único del producto. |
| `sku` | `NVARCHAR(40)` | `NOT NULL` | `UNIQUE` | Código único de inventario (SKU). |
| `nombre` | `NVARCHAR(150)` | `NOT NULL` | — | Nombre comercial del producto. |
| `id_marca` | `INT` | `NOT NULL` | `FK -> Marcas(id_marca)` | Marca asociada al producto. |
| `id_categoria` | `INT` | `NOT NULL` | `FK -> Categorias(id_categoria)` | Categoría asignada al producto. |
| `precio_venta` | `DECIMAL(12,2)` | `NOT NULL` | `CHECK (>= 0)` | Precio unitario de venta vigente. |
| `costo_unitario` | `DECIMAL(12,2)` | `NOT NULL` | `CHECK (>= 0)` | Costo unitario de adquisición vigente. |
| `stock_actual` | `INT` | `NOT NULL` | `DEFAULT (0)`, `CHECK (>= 0)` | Existencias disponibles en inventario. |
| `stock_minimo` | `INT` | `NOT NULL` | `DEFAULT (5)`, `CHECK (>= 0)` | Umbral mínimo de reposición. |
| `activo` | `BIT` | `NOT NULL` | `DEFAULT (1)` | Indica si el producto está habilitado en catálogo. |
| `fecha_creacion` | `DATETIME2(0)` | `NOT NULL` | `DEFAULT (SYSDATETIME())` | Fecha de alta del producto. |

### 2.4 `dbo.Clientes`
Registra los clientes del comercio electrónico.
| Columna | Tipo de Dato | Nulabilidad | Restricciones / Reglas | Descripción |
| :--- | :--- | :--- | :--- | :--- |
| `id_cliente` | `INT` | `NOT NULL` | `IDENTITY(1,1)`, `PK` | Identificador único del cliente. |
| `nombre_completo` | `NVARCHAR(150)` | `NOT NULL` | — | Nombre y apellidos del cliente. |
| `correo` | `NVARCHAR(150)` | `NOT NULL` | `UNIQUE` | Correo electrónico único del cliente. |
| `telefono` | `NVARCHAR(30)` | `NULL` | — | Teléfono de contacto. |
| `ciudad` | `NVARCHAR(80)` | `NULL` | — | Ciudad de residencia principal. |
| `pais` | `NVARCHAR(60)` | `NOT NULL` | `DEFAULT (N'Costa Rica')` | País del cliente. |
| `activo` | `BIT` | `NOT NULL` | `DEFAULT (1)` | Indica si la cuenta está activa. |
| `fecha_registro` | `DATETIME2(0)` | `NOT NULL` | `DEFAULT (SYSDATETIME())` | Fecha de registro del cliente. |

### 2.5 `dbo.Direcciones_Envio`
Permite que cada cliente tenga múltiples direcciones de entrega.
| Columna | Tipo de Dato | Nulabilidad | Restricciones / Reglas | Descripción |
| :--- | :--- | :--- | :--- | :--- |
| `id_direccion` | `INT` | `NOT NULL` | `IDENTITY(1,1)`, `PK` | Identificador único de la dirección. |
| `id_cliente` | `INT` | `NOT NULL` | `FK -> Clientes(id_cliente)` | Cliente propietario de la dirección. |
| `alias` | `NVARCHAR(60)` | `NOT NULL` | — | Etiqueta descriptiva (ej. *Casa*, *Oficina*). |
| `provincia` | `NVARCHAR(60)` | `NOT NULL` | — | Provincia o estado de entrega. |
| `canton` | `NVARCHAR(60)` | `NOT NULL` | — | Cantón o municipio de entrega. |
| `detalle_direccion` | `NVARCHAR(250)` | `NOT NULL` | — | Señas exactas de entrega. |
| `es_principal` | `BIT` | `NOT NULL` | `DEFAULT (0)` | Marca la dirección predeterminada del cliente. |

### 2.6 `dbo.Promociones` y `dbo.Producto_Promociones`
- **`Promociones`**: `id_promocion` (`PK`), `codigo` (`UNIQUE`), `descripcion`, `porcentaje_descuento` (`CHECK > 0 AND <= 100`), `fecha_inicio`, `fecha_fin` (`CHECK fecha_fin >= fecha_inicio`), `activa`.
- **`Producto_Promociones`**: tabla puente N:M con clave primaria compuesta `(id_producto, id_promocion)` y `FK` hacia `Productos` y `Promociones`.

### 2.7 `dbo.Carritos` y `dbo.Carrito_Lineas`
- **`Carritos`**: `id_carrito` (`PK`), `id_cliente` (`FK -> Clientes`), `estado` (`Activo`, `Convertido`, `Abandonado`), `fecha_creacion`, `fecha_actualizacion`.
- **`Carrito_Lineas`**: `id_carrito_linea` (`PK`), `id_carrito` (`FK -> Carritos`), `id_producto` (`FK -> Productos`), `cantidad` (`CHECK > 0`), `UNIQUE (id_carrito, id_producto)`.

### 2.8 `dbo.Estados_Pedido`, `dbo.Pedidos`, `dbo.Pedido_Lineas` y `dbo.Pedido_Historial_Estados`
- **`Estados_Pedido`**: `id_estado` (`PK`), `nombre_estado` (`UNIQUE`: *Pendiente*, *Confirmado*, *En preparación*, *Enviado*, *Entregado*, *Cancelado*), `orden_flujo`, `es_cancelable`.
- **`Pedidos`**: `id_pedido` (`PK`), `id_cliente` (`FK`), `id_direccion` (`FK`), `id_promocion` (`FK`, nullable), `id_estado` (`FK`), `subtotal`, `descuento_total`, `costo_envio`, `total_pedido` (todos `DECIMAL(12,2)` con `CHECK >= 0`), `fecha_pedido`.
- **`Pedido_Lineas`**: `id_pedido_linea` (`PK`), `id_pedido` (`FK`), `id_producto` (`FK`), `cantidad` (`CHECK > 0`), `precio_unitario_historico`, `costo_unitario_historico`, `descuento_linea` (`DECIMAL(12,2)` con `CHECK >= 0`), `UNIQUE (id_pedido, id_producto)`. Conserva **precio y costo histórico** al momento de la compra para proteger la analítica ante cambios futuros de catálogo.
- **`Pedido_Historial_Estados`**: `id_historial` (`PK`), `id_pedido` (`FK`), `id_estado_anterior` (`FK`, nullable), `id_estado_nuevo` (`FK`), `comentario`, `fecha_cambio`, `usuario_cambio`.

### 2.9 `dbo.Metodos_Pago`, `dbo.Pagos` y `dbo.Envios`
- **`Metodos_Pago`**: `id_metodo_pago` (`PK`), `nombre` (`UNIQUE`), `activo`.
- **`Pagos`**: `id_pago` (`PK`), `id_pedido` (`FK`), `id_metodo_pago` (`FK`), `monto` (`CHECK >= 0`), `estado_pago` (*Pendiente*, *Aprobado*, *Rechazado*, *Reembolsado*), `referencia_transaccion`, `fecha_pago`.
- **`Envios`**: `id_envio` (`PK`), `id_pedido` (`FK`, `UNIQUE`), `transportista`, `numero_guia`, `estado_envio` (*Programado*, *En tránsito*, *Entregado*, *Cancelado*), `fecha_envio`, `fecha_entrega`.

### 2.10 `dbo.Movimientos_Inventario`, `dbo.Resenas_Productos` y `dbo.Auditoria_Cambios`
- **`Movimientos_Inventario`**: `id_movimiento` (`PK`), `id_producto` (`FK`), `tipo_movimiento` (*Entrada*, *Salida*, *Ajuste*, *Devolucion*), `cantidad` (`CHECK <> 0`), `referencia`, `fecha_movimiento`.
- **`Resenas_Productos`**: `id_resena` (`PK`), `id_producto` (`FK`), `id_cliente` (`FK`), `calificacion` (`CHECK BETWEEN 1 AND 5`), `comentario`, `fecha_resena`, `UNIQUE (id_producto, id_cliente)`.
- **`Auditoria_Cambios`**: `id_auditoria` (`BIGINT IDENTITY`, `PK`), `tabla_afectada`, `id_registro`, `operacion` (*INSERT*, *UPDATE*, *DELETE*), `datos_anteriores` (JSON), `datos_nuevos` (JSON), `usuario_bd`, `fecha_cambio`.

---

## 3. Justificación de Tercera Forma Normal (3FN) y Decisiones de Diseño

1. **Primera Forma Normal (1FN):** Todas las tablas poseen clave primaria, dominios atómicos y carecen de grupos repetitivos o columnas multivaluadas. Por ejemplo, las direcciones del cliente se separan en `Direcciones_Envio` y los ítems de un pedido en `Pedido_Lineas`.
2. **Segunda Forma Normal (2FN):** Toda columna no clave depende por completo de la clave primaria completa. En tablas con clave compuesta como `Producto_Promociones (id_producto, id_promocion)` no existen atributos no clave dependientes solo de una parte de la clave; los atributos propios de la promoción (`porcentaje_descuento`, `fecha_inicio`, `fecha_fin`) residen en `Promociones`.
3. **Tercera Forma Normal (3FN):** Ningún atributo no clave depende transitivamente de otro atributo no clave:
   - `Productos` referencia `id_marca` y `id_categoria` mediante claves foráneas en vez de repetir nombres o países de marca/categoría, evitando anomalías de actualización.
   - `Pedidos` referencia `id_estado` (`Estados_Pedido`) en vez de almacenar texto libre repetido del estado.
   - `Pagos` referencia `id_metodo_pago` (`Metodos_Pago`) en lugar de duplicar el nombre del método de pago en cada transacción.
4. **Snapshot histórico intencional en `Pedido_Lineas` y totales en `Pedidos`:** Almacenar `precio_unitario_historico` y `costo_unitario_historico` en `Pedido_Lineas` no viola la 3FN del estado actual del catálogo, ya que representa un hecho histórico inmutable del momento de venta (si cambia `Productos.precio_venta` o `costo_unitario` hoy, las ventas pasadas no se alteran). Asimismo, los totales de cabecera en `Pedidos` se calculan y validan dentro de `usp_Compra_Realizar` de forma transaccional.
