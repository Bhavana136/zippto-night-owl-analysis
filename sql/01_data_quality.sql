-- 1. Check total number of orders
SELECT COUNT(*) AS total_orders
FROM orders;

-- 2. Check unique order IDs
SELECT COUNT(DISTINCT order_id) AS unique_orders
FROM orders;

-- 3. Check order status distribution
SELECT
    status,
    COUNT(*) AS total_orders
FROM orders
GROUP BY status
ORDER BY total_orders DESC;

-- 4. Check city-wise order distribution
SELECT
    city,
    COUNT(*) AS total_orders
FROM orders
GROUP BY city
ORDER BY total_orders DESC;