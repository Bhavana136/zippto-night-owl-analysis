-- Check timestamp format
SELECT
    created_at
FROM orders
LIMIT 10;

-- Count night orders
SELECT
    COUNT(*) AS total_night_orders
FROM orders
WHERE CAST(strftime('%H', created_at) AS INTEGER)
BETWEEN 0 AND 3;

-- Compare night and daytime orders
SELECT
    CASE
        WHEN CAST(strftime('%H', created_at) AS INTEGER)
             BETWEEN 0 AND 3
        THEN 'Night'
        ELSE 'Day'
    END AS time_period,

    COUNT(*) AS total_orders

FROM orders
GROUP BY time_period
ORDER BY total_orders DESC;

-- City-wise night order analysis
SELECT
    city,
    COUNT(*) AS night_orders
FROM orders
WHERE CAST(strftime('%H', created_at) AS INTEGER)
BETWEEN 0 AND 3
GROUP BY city
ORDER BY night_orders DESC;

-- City-wise night GMV and revenue
SELECT
    city,
    COUNT(*) AS night_orders,
    ROUND(SUM(gmv), 2) AS total_gmv,
    ROUND(AVG(gmv), 2) AS average_gmv
FROM orders
WHERE CAST(strftime('%H', created_at) AS INTEGER)
BETWEEN 0 AND 3
GROUP BY city
ORDER BY total_gmv DESC;

-- Night order status by city
SELECT
    city,
    status,
    COUNT(*) AS total_orders
FROM orders
WHERE CAST(strftime('%H', created_at) AS INTEGER)
BETWEEN 0 AND 3
GROUP BY city, status
ORDER BY city, total_orders DESC;

-- Night refund and cancellation rates by city

SELECT
    city,

    COUNT(*) AS total_night_orders,

    SUM(CASE
        WHEN status = 'REFUNDED' THEN 1
        ELSE 0
    END) AS refunded_orders,

    SUM(CASE
        WHEN status = 'CANCELLED' THEN 1
        ELSE 0
    END) AS cancelled_orders,

    ROUND(
        100.0 * SUM(CASE
            WHEN status = 'REFUNDED' THEN 1
            ELSE 0
        END) / COUNT(*), 2
    ) AS refund_rate,

    ROUND(
        100.0 * SUM(CASE
            WHEN status = 'CANCELLED' THEN 1
            ELSE 0
        END) / COUNT(*), 2
    ) AS cancellation_rate

FROM orders

WHERE CAST(strftime('%H', created_at) AS INTEGER)
BETWEEN 0 AND 3

GROUP BY city
ORDER BY refund_rate DESC;


-- Average night delivery time by city

SELECT
    city,
    COUNT(*) AS delivered_orders,
    ROUND(AVG(delivered_minutes), 2) AS avg_delivery_minutes,
    ROUND(AVG(promised_minutes), 2) AS avg_promised_minutes

FROM orders

WHERE CAST(strftime('%H', created_at) AS INTEGER)
BETWEEN 0 AND 3

AND status = 'DELIVERED'

GROUP BY city

ORDER BY avg_delivery_minutes DESC;


-- Check missing promised delivery times by city

SELECT
    city,
    COUNT(*) AS delivered_night_orders,

    SUM(
        CASE
            WHEN promised_minutes IS NULL THEN 1
            ELSE 0
        END
    ) AS missing_promised_minutes,

    SUM(
        CASE
            WHEN promised_minutes IS NOT NULL THEN 1
            ELSE 0
        END
    ) AS available_promised_minutes

FROM orders

WHERE CAST(strftime('%H', created_at) AS INTEGER)
BETWEEN 0 AND 3

AND status = 'DELIVERED'

GROUP BY city;



SELECT
    COUNT(*) AS total_orders,
    COUNT(promised_minutes) AS non_null_values,
    COUNT(DISTINCT promised_minutes) AS unique_values,
    MIN(promised_minutes) AS minimum_value,
    MAX(promised_minutes) AS maximum_value,
    AVG(promised_minutes) AS average_value

FROM orders

WHERE city = 'Mumbai'
AND status = 'DELIVERED'
AND CAST(strftime('%H', created_at) AS INTEGER)
BETWEEN 0 AND 3;


SELECT
    city,
    COUNT(*) AS delivered_orders,
    ROUND(AVG(delivered_minutes), 2) AS avg_delivery_minutes,
    ROUND(AVG(promised_minutes), 2) AS avg_promised_minutes

FROM orders

WHERE CAST(strftime('%H', created_at) AS INTEGER)
BETWEEN 0 AND 3

AND status = 'DELIVERED'

GROUP BY city

ORDER BY avg_delivery_minutes DESC;


-- Night on-time delivery rate by city

SELECT
    city,

    COUNT(*) AS delivered_orders,

    SUM(
        CASE
            WHEN delivered_minutes <= promised_minutes
            THEN 1
            ELSE 0
        END
    ) AS on_time_orders,

    ROUND(
        100.0 * SUM(
            CASE
                WHEN delivered_minutes <= promised_minutes
                THEN 1
                ELSE 0
            END
        ) / COUNT(*),
        2
    ) AS on_time_delivery_rate

FROM orders

WHERE CAST(strftime('%H', created_at) AS INTEGER)
BETWEEN 0 AND 3

AND status = 'DELIVERED'

GROUP BY city

ORDER BY on_time_delivery_rate DESC;


-- Day vs Night on-time delivery comparison

SELECT
    CASE
        WHEN CAST(strftime('%H', created_at) AS INTEGER)
             BETWEEN 0 AND 3
        THEN 'Night'
        ELSE 'Day'
    END AS period,

    COUNT(*) AS delivered_orders,

    SUM(
        CASE
            WHEN delivered_minutes <= promised_minutes
            THEN 1
            ELSE 0
        END
    ) AS on_time_orders,

    ROUND(
        100.0 * SUM(
            CASE
                WHEN delivered_minutes <= promised_minutes
                THEN 1
                ELSE 0
            END
        ) / COUNT(*),
        2
    ) AS on_time_delivery_rate

FROM orders

WHERE status = 'DELIVERED'

GROUP BY period;