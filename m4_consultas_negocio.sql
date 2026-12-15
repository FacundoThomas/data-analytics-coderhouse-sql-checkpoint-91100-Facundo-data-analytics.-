-- =========================================================
-- Consulta 1: Resumen ejecutivo mensual
-- =========================================================
SELECT
    MONTH(fecha_venta) AS mes,
    SUM(cantidad * precio_unitario) AS total_facturado,
    COUNT(*) AS cantidad_pedidos,
    CAST(AVG(cantidad * precio_unitario) AS DECIMAL(10,2)) AS ticket_promedio
FROM ventas
GROUP BY MONTH(fecha_venta)
ORDER BY mes;

-- =========================================================
-- Consulta 2: Ranking de productos (Top 5 por total facturado)
-- =========================================================
SELECT TOP 5
    id_producto,
    SUM(cantidad) AS unidades_vendidas,
    SUM(cantidad * precio_unitario) AS total_facturado
FROM ventas
GROUP BY id_producto
ORDER BY total_facturado DESC;

-- =========================================================
-- Consulta 3: Clientes recurrentes (más de 1 pedido)
-- =========================================================
SELECT
    id_cliente,
    COUNT(*) AS cantidad_pedidos,
    SUM(cantidad * precio_unitario) AS total_gastado
FROM ventas
GROUP BY id_cliente
HAVING COUNT(*) > 1
ORDER BY total_gastado DESC;

-- =========================================================
-- Consulta 4: Productos por encima / por debajo del promedio
-- =========================================================
WITH facturacion_por_producto AS (
    SELECT
        id_producto,
        SUM(cantidad * precio_unitario) AS total_facturado
    FROM ventas
    GROUP BY id_producto
)
SELECT
    id_producto,
    total_facturado,
    CASE
        WHEN total_facturado >= (
            SELECT AVG(total_facturado)
            FROM facturacion_por_producto
        ) THEN 'Por encima'
        ELSE 'Por debajo'
    END AS comparacion_promedio
FROM facturacion_por_producto
ORDER BY total_facturado DESC;

-- =========================================================
-- Hallazgos de negocio (marzo 2024)
-- =========================================================
-- 1. Concentración de ingresos: El total facturado del mes es de $6,544.00 en 10 pedidos 
    (ticket promedio de $654.40), y el producto 1 aporta $3,600.00 (55.01% de la facturación total).
-- 2. Volumen vs. facturación: El producto 2 es el de mayor rotación con 13 unidades vendidas, pero genera solo $364.00 
    (5.56% del total), quedando por debajo del promedio por producto ($1,090.67).
-- 3. Recurrencia de clientes: Todos los clientes (id_cliente del 1 al 5) realizaron exactamente 2 pedidos en el período, 
    encabezados por el cliente 1 con $2,640.00 gastados.