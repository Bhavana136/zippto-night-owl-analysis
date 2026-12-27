
import pandas as pd
from sqlalchemy import create_engine
import os

# ==========================================
# CONNECT TO DATABASE
# ==========================================

engine = create_engine("sqlite:///data/cleaned/zippto.db")

os.makedirs("reports", exist_ok=True)


# ==========================================
# EXPORT CORRECTED NIGHT PROFITABILITY BY CITY
# Includes zero-order store-nights
# ==========================================

query_city = """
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

city_store_costs AS (

    SELECT
        city,
        SUM(fixed_store_cost) AS total_store_cost

    FROM store_nights
    GROUP BY city
),

delivered_night AS (

    SELECT
        o.*,
        s.city

    FROM orders o

    JOIN stores s
        ON o.store_id = s.store_id

    WHERE DATE(o.created_at) >= '2026-09-28'
      AND CAST(strftime('%H', o.created_at) AS INTEGER)
          BETWEEN 0 AND 3
      AND o.status = 'DELIVERED'
),

city_economics AS (

    SELECT
        city,

        COUNT(*) AS delivered_orders,

        SUM(
            0.22 * (gmv - discount) + delivery_fee
        ) AS net_revenue,

        SUM(7) AS packaging_cost,

        SUM(58) AS rider_cost

    FROM delivered_night

    GROUP BY city
)

SELECT
    ce.city,
    ce.delivered_orders,

    ROUND(ce.net_revenue, 2) AS net_revenue,

    ROUND(ce.packaging_cost, 2) AS packaging_cost,

    ROUND(ce.rider_cost, 2) AS rider_cost,

    ROUND(csc.total_store_cost, 2) AS total_store_cost,

    ROUND(
        ce.net_revenue
        - ce.packaging_cost
        - ce.rider_cost
        - csc.total_store_cost,
        2
    ) AS total_contribution_margin,

    ROUND(
        (
            ce.net_revenue
            - ce.packaging_cost
            - ce.rider_cost
            - csc.total_store_cost
        ) / ce.delivered_orders,
        2
    ) AS contribution_margin_per_order

FROM city_economics ce

JOIN city_store_costs csc
    ON ce.city = csc.city

ORDER BY ce.city;
"""

df_city = pd.read_sql(query_city, engine)

df_city.to_csv(
    "reports/night_profitability_by_city.csv",
    index=False
)



query_overall = """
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

total_store_cost AS (
    SELECT SUM(fixed_store_cost) AS total_cost
    FROM store_nights
),

delivered_night AS (
    SELECT
        o.gmv,
        o.discount,
        o.delivery_fee
    FROM orders o
    WHERE DATE(o.created_at) >= '2026-09-28'
      AND CAST(strftime('%H', o.created_at) AS INTEGER)
          BETWEEN 0 AND 3
      AND o.status = 'DELIVERED'
)

SELECT
    COUNT(*) AS delivered_night_orders,

    ROUND(
        SUM(0.22 * (gmv - discount) + delivery_fee), 2
    ) AS net_revenue,

    ROUND(SUM(7), 2) AS packaging_cost,

    ROUND(SUM(58), 2) AS rider_cost,

    ROUND(
        (SELECT total_cost FROM total_store_cost), 2
    ) AS total_store_cost,

    ROUND(
        SUM(
            0.22 * (gmv - discount)
            + delivery_fee - 7 - 58
        )
        - (SELECT total_cost FROM total_store_cost),
        2
    ) AS total_contribution_margin,

    ROUND(
        (
            SUM(
                0.22 * (gmv - discount)
                + delivery_fee - 7 - 58
            )
            - (SELECT total_cost FROM total_store_cost)
        ) / COUNT(*),
        2
    ) AS contribution_margin_per_order

FROM delivered_night;
"""

df_overall = pd.read_sql(query_overall, engine)

df_overall.to_csv(
    "reports/overall_night_profitability.csv",
    index=False
)










# ==========================================
# EXPORT DAY VS NIGHT DELIVERY PERFORMANCE
# ==========================================

query_delivery = """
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
            THEN 1 ELSE 0
        END
    ) AS on_time_orders,

    ROUND(
        100.0 * SUM(
            CASE
                WHEN delivered_minutes <= promised_minutes
                THEN 1 ELSE 0
            END
        ) / COUNT(*),
        2
    ) AS on_time_percentage

FROM orders

WHERE status = 'DELIVERED'

GROUP BY time_period

ORDER BY time_period;
"""

df_delivery = pd.read_sql(query_delivery, engine)

df_delivery.to_csv(
    "reports/day_vs_night_delivery_performance.csv",
    index=False
)


# ==========================================
# DISPLAY RESULTS
# ==========================================

print("\nCorrected Night Profitability by City:")
print(df_city.to_string(index=False))

print("\nCorrected Overall Night Profitability:")
print(df_overall.to_string(index=False))

print("\nDay vs Night Delivery Performance:")
print(df_delivery.to_string(index=False))

print("\nAll CSV reports exported successfully!")
