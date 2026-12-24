-- ==========================================
-- ZIPPTO NIGHT OWL
-- PHASE 5: UNIT ECONOMICS ANALYSIS
-- ==========================================

-- Business Question:
-- Are late-night orders profitable or loss-making?

-- Step 1: Night-time unit economics

SELECT
    COUNT(*) AS delivered_night_orders,

    ROUND(SUM(gmv), 2) AS total_gmv,

    ROUND(SUM(discount), 2) AS total_discount,

    ROUND(SUM(delivery_fee), 2) AS total_delivery_fees,

    ROUND(
        SUM(0.22 * (gmv - discount) + delivery_fee),
        2
    ) AS total_net_revenue,

    ROUND(SUM(7), 2) AS total_packaging_cost,

    ROUND(SUM(58), 2) AS total_rider_cost,

    ROUND(
        SUM(
            0.22 * (gmv - discount)
            + delivery_fee - 7 - 58
        ),
        2
    ) AS contribution_before_store_cost

FROM orders

WHERE CAST(strftime('%H', created_at) AS INTEGER)
BETWEEN 0 AND 3

AND status = 'DELIVERED';

-- Step 2: Count night-enabled stores by city

SELECT
    city,

    COUNT(*) AS total_stores,

    SUM(
        CASE
            WHEN night_enabled = 1 THEN 1
            ELSE 0
        END
    ) AS night_enabled_stores

FROM stores

GROUP BY city

ORDER BY city;


-- Step 3: Calculate night store cost allocation

WITH night_orders AS (

    SELECT
        o.order_id,
        o.store_id,
        DATE(o.created_at) AS order_date

    FROM orders o

    WHERE DATE(o.created_at) >= '2026-09-28'

    AND CAST(strftime('%H', o.created_at) AS INTEGER)
        BETWEEN 0 AND 3
),

store_night_counts AS (

    SELECT
        n.store_id,
        n.order_date,
        COUNT(*) AS total_night_orders

    FROM night_orders n

    JOIN stores s
        ON n.store_id = s.store_id

    WHERE s.night_enabled = 1

    GROUP BY
        n.store_id,
        n.order_date
)

SELECT
    c.store_id,
    s.city,
    c.order_date,
    c.total_night_orders,

    ROUND(
        2300.0 / c.total_night_orders,
        2
    ) AS store_cost_per_order

FROM store_night_counts c

JOIN stores s
    ON c.store_id = s.store_id

ORDER BY
    s.city,
    c.order_date,
    c.store_id;


    -- Step 4: Check night orders by store eligibility

SELECT
    s.night_enabled,

    COUNT(*) AS total_night_orders,

    COUNT(DISTINCT o.store_id) AS number_of_stores

FROM orders o

JOIN stores s
    ON o.store_id = s.store_id

WHERE DATE(o.created_at) >= '2026-09-28'

AND CAST(strftime('%H', o.created_at) AS INTEGER)
    BETWEEN 0 AND 3

GROUP BY s.night_enabled;



-- Step 5: Final night contribution margin by city

WITH store_night_counts AS (

    SELECT
        o.store_id,
        DATE(o.created_at) AS order_date,
        COUNT(*) AS total_night_orders

    FROM orders o

    JOIN stores s
        ON o.store_id = s.store_id

    WHERE DATE(o.created_at) >= '2026-09-28'

    AND CAST(strftime('%H', o.created_at) AS INTEGER)
        BETWEEN 0 AND 3

    AND s.night_enabled = 1

    GROUP BY
        o.store_id,
        DATE(o.created_at)
),

delivered_night AS (

    SELECT
        o.*,
        s.night_enabled,
        COALESCE(
            2300.0 / snc.total_night_orders,
            0
        ) AS allocated_store_cost

    FROM orders o

    JOIN stores s
        ON o.store_id = s.store_id

    LEFT JOIN store_night_counts snc
        ON o.store_id = snc.store_id
        AND DATE(o.created_at) = snc.order_date

    WHERE DATE(o.created_at) >= '2026-09-28'

    AND CAST(strftime('%H', o.created_at) AS INTEGER)
        BETWEEN 0 AND 3

    AND o.status = 'DELIVERED'
)

SELECT
    city,

    COUNT(*) AS delivered_orders,

    ROUND(
        SUM(0.22 * (gmv - discount) + delivery_fee),
        2
    ) AS net_revenue,

    ROUND(SUM(7), 2) AS packaging_cost,

    ROUND(SUM(58), 2) AS rider_cost,

    ROUND(SUM(allocated_store_cost), 2)
        AS allocated_store_cost,

    ROUND(
        SUM(
            0.22 * (gmv - discount)
            + delivery_fee
            - 7
            - 58
            - allocated_store_cost
        ),
        2
    ) AS total_contribution_margin,

    ROUND(
        AVG(
            0.22 * (gmv - discount)
            + delivery_fee
            - 7
            - 58
            - allocated_store_cost
        ),
        2
    ) AS contribution_margin_per_order

FROM delivered_night

GROUP BY city

ORDER BY contribution_margin_per_order;


-- Step 6: Overall night contribution margin

WITH store_night_counts AS (

    SELECT
        o.store_id,
        DATE(o.created_at) AS order_date,
        COUNT(*) AS total_night_orders

    FROM orders o

    JOIN stores s
        ON o.store_id = s.store_id

    WHERE DATE(o.created_at) >= '2026-09-28'
      AND CAST(strftime('%H', o.created_at) AS INTEGER)
          BETWEEN 0 AND 3
      AND s.night_enabled = 1

    GROUP BY o.store_id, DATE(o.created_at)
),

night_economics AS (

    SELECT
        o.order_id,
        o.gmv,
        o.discount,
        o.delivery_fee,

        COALESCE(
            2300.0 / snc.total_night_orders,
            0
        ) AS store_cost

    FROM orders o

    JOIN stores s
        ON o.store_id = s.store_id

    LEFT JOIN store_night_counts snc
        ON o.store_id = snc.store_id
        AND DATE(o.created_at) = snc.order_date

    WHERE DATE(o.created_at) >= '2026-09-28'
      AND CAST(strftime('%H', o.created_at) AS INTEGER)
          BETWEEN 0 AND 3
      AND o.status = 'DELIVERED'
)

SELECT
    COUNT(*) AS delivered_night_orders,

    ROUND(
        SUM(0.22 * (gmv - discount) + delivery_fee),
        2
    ) AS net_revenue,

    ROUND(
        SUM(0.22 * (gmv - discount) + delivery_fee - 7 - 58 - store_cost),
        2
    ) AS total_contribution_margin,

    ROUND(
        AVG(0.22 * (gmv - discount) + delivery_fee - 7 - 58 - store_cost),
        2
    ) AS contribution_margin_per_order

FROM night_economics;