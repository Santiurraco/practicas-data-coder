-- PRE_ENTREGA 5 Proyecto RetailPro
-- Consultas con JOINs para el proyecto
-- Título: Cruzando tablas para enriquecer el análisis
-- Autor: Santiago Urraco

USE Ventas_Tech_DB
GO

-- CONSULTA 1: Vista base del proyecto (INNER JOIN)
-- Esta consulta sirve para armar la base y el contexto que permita luego cruzar las tablas de ventas con clientes, tengan o no coincidencias

SELECT
v.id_venta,
v.fecha_venta AS fecha,
c.id_cliente AS identificacion_cliente,
c.nombre AS cliente,
c.ciudad,
p.nombre_producto AS descripcion_producto,
cat.nombre_categoria AS categoria,
v.cantidad,
v.precio_unitario,
(v.cantidad * v.precio_unitario) AS total_venta
FROM ventas v
INNER JOIN clientes c ON v.id_cliente = c.id_cliente
INNER JOIN productos p ON v.id_producto = p.id_producto
INNER JOIN categorias cat ON p.id_categoria = cat.id_categoria;

-- Hallazgo 1: nos permite identificar que las ventas al cliente id_1 representa el 40% de los ingresos totales
-- Hallazgo 2: la categoria de productos más vendidos es la de computacion

-- CONSULTA 2 - Clientes sin ventas (LEFT JOIN)
-- En esta consulta identificaremos si existe algun cliente que no haya efectuado compras, a partir del comando LEFT JOIN

SELECT
c.nombre,
c.email,
c.fecha_registro
FROM clientes c
LEFT JOIN ventas v ON c.id_cliente = v.id_cliente
WHERE v.id_venta IS NULL;

-- Hallazgo 3: no arroja datos como resultado, lo que refleja que todos los clientes tienen al menos una venta

-- CONSULTA 3 - Productos sin ventas (LEFT JOIN)
-- En esta consulta identificaremos si existe algun producto que nunca se haya vendido

SELECT
p.nombre_producto,
cat.nombre_categoria AS categoria,
p.precio
FROM productos p
INNER JOIN categorias cat ON p.id_categoria = cat.id_categoria
LEFT JOIN ventas v ON p.id_producto = v.id_producto
WHERE v.id_venta IS NULL;

-- Hallazgo 4: no arroja datos nuevamente, por lo tanto todos los productos del catalogo tienen al menos una venta

-- CONSULTA 4 - Consolidado por canal
-- Con esta consulta se busca consolidar por canal de venta todos los datos de negocio a traves del comando UNION ALL

SELECT canal,
COUNT(id_venta) AS cantidad_operaciones,
SUM(total_venta) AS total_facturado
FROM (
-- Primer SELECT: Ventas hasta el 10 de marzo (Canal Online)

SELECT 
id_venta,
'Canal Online' AS canal,
(cantidad * precio_unitario) AS total_venta
FROM ventas
WHERE fecha_venta <= '2024-03-10'

UNION ALL

-- Segundo SELECT: Ventas posteriores al 10 de marzo (Venta Directa)
SELECT 
id_venta,
'Venta Directa' AS canal,
(cantidad * precio_unitario) AS total_venta
FROM ventas
WHERE fecha_venta > '2024-03-10'
) AS consolidado
GROUP BY canal;

-- Hallazgo 5: se observa que con el mismo volumen de operaciones (5) en ambos canales, el canal de venta online generó una mayor facturacion e ingresos
-- Hallazgo 6: se observa un ritmo de ventas sostenido para el periodo analizado

