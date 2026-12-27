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


-- Day vs Night On-Time Delivery Performance

SELECT
    CASE
        WHEN CAST(strftime('%H', created_at) AS INTEGER)
             BETWEEN 0 AND 3
        THEN 'Night'
        ELSE 'Day'
    END AS time_period,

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
    ) AS on_time_percentage

FROM orders
WHERE status = 'DELIVERED'

GROUP BY time_period
ORDER BY time_period;


-- Q2: Net GMV by city since launch

SELECT
    city,
    ROUND(SUM(gmv), 2) AS net_gmv
FROM orders
WHERE created_at >= '2026-09-28 00:00:00'
AND status IN ('DELIVERED', 'REFUNDED')
GROUP BY city
ORDER BY net_gmv DESC;



-- Check refund records
SELECT *
FROM orders
WHERE status = 'REFUNDED'
LIMIT 5;



-- Q3: Share of night orders since launch

SELECT
    COUNT(*) AS total_delivered_orders,

    SUM(
        CASE
            WHEN CAST(strftime('%H', created_at) AS INTEGER)
                 BETWEEN 0 AND 3
            THEN 1
            ELSE 0
        END
    ) AS night_delivered_orders,

    ROUND(
        100.0 * SUM(
            CASE
                WHEN CAST(strftime('%H', created_at) AS INTEGER)
                     BETWEEN 0 AND 3
                THEN 1
                ELSE 0
            END
        ) / COUNT(*), 2
    ) AS night_order_share_percentage

FROM orders
WHERE created_at >= '2026-09-28 00:00:00'
AND status = 'DELIVERED';


-- Q4: Average order value, Night vs Day

SELECT
    CASE
        WHEN CAST(strftime('%H', created_at) AS INTEGER)
             BETWEEN 0 AND 3
        THEN 'Night'
        ELSE 'Day'
    END AS time_period,

    COUNT(*) AS delivered_orders,

    ROUND(AVG(gmv), 2) AS average_order_value

FROM orders

WHERE created_at >= '2026-09-28 00:00:00'
AND status = 'DELIVERED'

GROUP BY time_period
ORDER BY time_period;


-- Q5: On-time delivery percentage since launch

SELECT
    CASE
        WHEN CAST(strftime('%H', created_at) AS INTEGER)
             BETWEEN 0 AND 3
        THEN 'Night'
        ELSE 'Day'
    END AS time_period,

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
        ) / COUNT(*), 2
    ) AS on_time_percentage

FROM orders
WHERE created_at >= '2026-09-28 00:00:00'
AND status = 'DELIVERED'
GROUP BY time_period
ORDER BY time_period;


-- Q8: Night repeat rate since launch

WITH customer_night_orders AS (
    SELECT
        customer_id,
        COUNT(*) AS night_orders
    FROM orders
    WHERE created_at >= '2026-09-28 00:00:00'
      AND status = 'DELIVERED'
      AND CAST(strftime('%H', created_at) AS INTEGER)
          BETWEEN 0 AND 3
    GROUP BY customer_id
)

SELECT
    COUNT(*) AS night_customers,

    SUM(
        CASE WHEN night_orders >= 2
             THEN 1 ELSE 0
        END
    ) AS repeat_customers,

    ROUND(
        100.0 * SUM(
            CASE WHEN night_orders >= 2
                 THEN 1 ELSE 0
            END
        ) / COUNT(*), 2
    ) AS night_repeat_rate_percentage

FROM customer_night_orders;


-- Q9: Refund rate by Night vs Day since launch

SELECT
    CASE
        WHEN CAST(strftime('%H', created_at) AS INTEGER)
             BETWEEN 0 AND 3
        THEN 'Night'
        ELSE 'Day'
    END AS time_period,

    ROUND(
        SUM(CASE WHEN status = 'REFUNDED'
                 THEN -gmv ELSE 0 END), 2
    ) AS refunded_gmv,

    ROUND(
        SUM(CASE WHEN status = 'DELIVERED'
                 THEN gmv ELSE 0 END), 2
    ) AS gross_gmv,

    ROUND(
        100.0 * SUM(CASE WHEN status = 'REFUNDED'
                         THEN -gmv ELSE 0 END)
        / SUM(CASE WHEN status = 'DELIVERED'
                   THEN gmv ELSE 0 END), 2
    ) AS refund_rate_percentage

FROM orders
WHERE created_at >= '2026-09-28 00:00:00'
  AND status IN ('DELIVERED', 'REFUNDED')
GROUP BY time_period
ORDER BY time_period;


-- Q1: Total delivered orders after cleaning
SELECT COUNT(*) AS total_delivered_orders
FROM orders
WHERE status = 'DELIVERED';


-- Q10: Duplicate rows removed
SELECT
    1133 AS exact_duplicate_rows_removed,
    2569 AS excess_duplicate_order_id_rows_removed,
    3702 AS total_duplicate_rows_removed;


-- Q11: Raw rows with UTC timestamps
-- Run this against the RAW orders table.
SELECT COUNT(*) AS utc_timestamp_rows
FROM raw_orders
WHERE created_at LIKE '%Z';


-- Q12: Experiment results
-- Use the verified Python analysis results.
SELECT
    'Control' AS experiment_group,
    0.6501 AS night_orders_per_assigned_user
UNION ALL
SELECT
    'Free Delivery',
    0.7467;