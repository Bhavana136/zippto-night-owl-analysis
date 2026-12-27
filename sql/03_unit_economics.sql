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



-- ==========================================
-- Step 5: Corrected night contribution margin by city
-- Includes zero-order store-nights
-- ==========================================

WITH RECURSIVE

date_range(night_date) AS (

    SELECT DATE('2026-09-28')

    UNION ALL

    SELECT DATE(night_date, '+1 day')
    FROM date_range
    WHERE night_date < (
        SELECT DATE(MAX(created_at))
        FROM orders
    )
),

store_nights AS (

    SELECT
        s.store_id,
        s.city,
        d.night_date,
        2300.0 AS fixed_store_cost

    FROM stores s
    CROSS JOIN date_range d

    WHERE s.night_enabled = 1
),

night_order_counts AS (

    SELECT
        store_id,
        DATE(created_at) AS order_date,
        COUNT(*) AS total_night_orders

    FROM orders

    WHERE DATE(created_at) >= '2026-09-28'
      AND CAST(strftime('%H', created_at) AS INTEGER)
          BETWEEN 0 AND 3

    GROUP BY store_id, DATE(created_at)
),

store_night_costs AS (

    SELECT
        sn.store_id,
        sn.city,
        sn.night_date,
        sn.fixed_store_cost,
        COALESCE(noc.total_night_orders, 0)
            AS total_night_orders

    FROM store_nights sn

    LEFT JOIN night_order_counts noc
        ON sn.store_id = noc.store_id
       AND sn.night_date = noc.order_date
),

city_store_costs AS (

    SELECT
        city,
        SUM(fixed_store_cost) AS total_store_cost

    FROM store_night_costs

    GROUP BY city
),

delivered_night AS (

    SELECT
        o.*,
        s.city,

        CASE
            WHEN s.night_enabled = 1
            THEN 2300.0 / NULLIF(snc.total_night_orders, 0)
            ELSE 0
        END AS allocated_store_cost

    FROM orders o

    JOIN stores s
        ON o.store_id = s.store_id

    LEFT JOIN store_night_costs snc
        ON o.store_id = snc.store_id
       AND DATE(o.created_at) = snc.night_date

    WHERE DATE(o.created_at) >= '2026-09-28'
      AND CAST(strftime('%H', o.created_at) AS INTEGER)
          BETWEEN 0 AND 3
      AND o.status = 'DELIVERED'
)

SELECT
    dn.city,

    COUNT(*) AS delivered_orders,

    ROUND(
        SUM(0.22 * (dn.gmv - dn.discount) + dn.delivery_fee),
        2
    ) AS net_revenue,

    ROUND(SUM(7), 2) AS packaging_cost,

    ROUND(SUM(58), 2) AS rider_cost,

    ROUND(
        COALESCE(csc.total_store_cost, 0),
        2
    ) AS total_store_cost,

    ROUND(
        SUM(
            0.22 * (dn.gmv - dn.discount)
            + dn.delivery_fee - 7 - 58
            - dn.allocated_store_cost
        ) - COALESCE(csc.total_store_cost, 0)
          + SUM(dn.allocated_store_cost),
        2
    ) AS total_contribution_margin,

    ROUND(
        (
            SUM(
                0.22 * (dn.gmv - dn.discount)
                + dn.delivery_fee - 7 - 58
                - dn.allocated_store_cost
            ) - COALESCE(csc.total_store_cost, 0)
              + SUM(dn.allocated_store_cost)
        ) / COUNT(*),
        2
    ) AS contribution_margin_per_order

FROM delivered_night dn

LEFT JOIN city_store_costs csc
    ON dn.city = csc.city

GROUP BY dn.city

ORDER BY contribution_margin_per_order;


-- ==========================================
-- Step 6: Corrected overall night contribution margin
-- ==========================================

WITH RECURSIVE

date_range(night_date) AS (

    SELECT DATE('2026-09-28')

    UNION ALL

    SELECT DATE(night_date, '+1 day')
    FROM date_range
    WHERE night_date < (
        SELECT DATE(MAX(created_at))
        FROM orders
    )
),

store_nights AS (

    SELECT
        s.store_id,
        d.night_date,
        2300.0 AS fixed_store_cost

    FROM stores s
    CROSS JOIN date_range d

    WHERE s.night_enabled = 1
),

night_order_counts AS (

    SELECT
        store_id,
        DATE(created_at) AS order_date,
        COUNT(*) AS total_night_orders

    FROM orders

    WHERE DATE(created_at) >= '2026-09-28'
      AND CAST(strftime('%H', created_at) AS INTEGER)
          BETWEEN 0 AND 3

    GROUP BY store_id, DATE(created_at)
),

total_store_cost AS (

    SELECT
        SUM(sn.fixed_store_cost) AS total_cost

    FROM store_nights sn
),

delivered_night AS (

    SELECT
        o.gmv,
        o.discount,
        o.delivery_fee,

        CASE
            WHEN s.night_enabled = 1
            THEN 2300.0 / NULLIF(noc.total_night_orders, 0)
            ELSE 0
        END AS allocated_store_cost

    FROM orders o

    JOIN stores s
        ON o.store_id = s.store_id

    LEFT JOIN night_order_counts noc
        ON o.store_id = noc.store_id
       AND DATE(o.created_at) = noc.order_date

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
        SUM(7),
        2
    ) AS packaging_cost,

    ROUND(
        SUM(58),
        2
    ) AS rider_cost,

    ROUND(
        (SELECT total_cost FROM total_store_cost),
        2
    ) AS total_store_cost,

    ROUND(
        SUM(
            0.22 * (gmv - discount)
            + delivery_fee - 7 - 58
            - allocated_store_cost
        )
        - (SELECT total_cost FROM total_store_cost)
        + SUM(allocated_store_cost),
        2
    ) AS total_contribution_margin,

    ROUND(
        (
            SUM(
                0.22 * (gmv - discount)
                + delivery_fee - 7 - 58
                - allocated_store_cost
            )
            - (SELECT total_cost FROM total_store_cost)
            + SUM(allocated_store_cost)
        ) / COUNT(*),
        2
    ) AS contribution_margin_per_order

FROM delivered_night;



