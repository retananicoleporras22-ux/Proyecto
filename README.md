# TecnoNovaDB — Sistema Transaccional, Analítico y Aplicación en Python

Proyecto de base de datos relacional en **Microsoft SQL Server** (`TecnoNovaDB`), junto con su documentación técnica, salidas de reportes e informe en **Power BI** en `docs/`, y su cuaderno interactivo en Python para **Google Colab** en `app/`.

## Estructura del Repositorio

* **`sql/`**
  * `01_esquema_e_indices.sql`: Creación de la base de datos `TecnoNovaDB`, las 19 tablas normalizadas en 3FN, restricciones (`PK`, `FK`, `UNIQUE`, `CHECK`, `DEFAULT`) e índices no agrupados.
  * `02_vistas.sql`: Vistas operativas y analíticas (incluyendo `vw_Catalogo_Productos` y `vw_Ventas_Validas`).
  * `03_sp_operativos.sql`: Procedimientos almacenados para catálogo, CRUD de productos, carrito, checkout/compras, cambios de estado de pedidos, cancelaciones, inventario y reseñas.
  * `04_triggers.sql`: Triggers de auditoría, control de stock/movimientos de inventario y trazabilidad de cambios.
  * `05_carga_datos.sql`: Poblado inicial de marcas, categorías, productos, clientes, promociones, pedidos y reseñas.
  * `06_sp_reportes_y_analitica.sql`: Procedimientos almacenados de reportes (`R1`–`R10`) y extracciones analíticas (`A1`–`A5`).
  * `07_pruebas_y_ejemplos.sql`: Ejecución de pruebas de reportes, extracciones, transacciones y casos de uso.
* **`docs/`**
  * `diccionario_datos_y_3fn.md`: Diccionario de datos por entidad y justificación de la Tercera Forma Normal (3FN).
  * `justificacion_indices.md`: Diseño y justificación de índices agrupados y no agrupados con columnas `INCLUDE`.
  * `A1.csv`: Salida de `dbo.usp_A1_DetalleVentasPlano`.
  * `A2.csv`: Salida de `dbo.usp_A2_SerieMensualCategoria`.
  * `A3.csv`: Salida de `dbo.usp_A3_PerfilClientesCorte`.
  * `A4.csv`: Salida de `dbo.usp_A4_CanastaProductos`.
  * `A5.csv`: Salida de `dbo.usp_A5_CalidadDatos`.
  * `Reporte1.csv`: Salida de reporte de top clientes (`R1`).
  * `Reporte4.csv`: Salida de reporte de evolución mensual (`R4`).
  * `Resumen_pedido.pdf`: Exportación PDF de resumen/detalle de pedidos.
  * `Grafico.pbix`: Informe y conexión de visualización en **Power BI**.
* **`app/`**
  * `app_tecnonova_colab.ipynb`: Cuaderno interactivo en Python (`pyodbc`, `pandas`, `ipywidgets`) conectado a `TecnoNovaDB` mediante procedimientos almacenados.
* **Raíz del repositorio**
  * `Diagrama Entidad-Relacion.png`: Diagrama Entidad-Relación del modelo relacional de `TecnoNovaDB`.

## Orden de Ejecución en SQL Server

1. Ejecuta en orden los scripts de `sql/` desde `01_esquema_e_indices.sql` hasta `07_pruebas_y_ejemplos.sql` sobre una instancia limpia (o tras reiniciar/limpiar `TecnoNovaDB`), ya que `05_carga_datos.sql` utiliza valores y claves fijas que no son idempotentes en ejecuciones repetidas sin limpieza previa.
2. Verifica que `TecnoNovaDB` cuente con los datos cargados por `05_carga_datos.sql` y que los procedimientos de `06_sp_reportes_y_analitica.sql` respondan sin errores.
3. Al exportar o actualizar los CSV de muestra en `docs/`, utiliza separador coma (`,`), punto decimal y fila de encabezados sin filas de subtotales ni símbolos monetarios.

## Uso de la Aplicación en Google Colab

1. Abre `app/app_tecnonova_colab.ipynb` en **Google Colab** (o en un entorno Python con acceso a red/túnel hacia tu instancia de SQL Server, ya que `localhost` dentro de Colab apunta al contenedor remoto y no a tu equipo local).
2. Revisa y configura los parámetros de conexión (`SQL_SERVER`, `SQL_DATABASE`, `SQL_USER`, `SQL_PASSWORD` o autenticación integrada según el bloque utilizado en el cuaderno), preferiblemente desde los *Secretos* de Colab y evitando credenciales fijas en producción.
3. Ejecuta las celdas para consultar el catálogo, gestionar productos (crear, actualizar y desactivar vía `usp_Producto_*`) y correr reportes o controles de calidad.

## Informe en Power BI

1. Abre `docs/Grafico.pbix` en **Power BI Desktop**.
2. Verifica que el origen de datos apunte a `TecnoNovaDB` invocando los procedimientos almacenados correspondientes en modo **Importar** (sin rehacer cálculos de negocio en DAX o Power Query) y actualiza el modelo.
3. Inspecciona los visuales y confirma que las cifras mostradas coinciden con los resultados obtenidos al ejecutar directamente el procedimiento almacenado en SQL Server.
