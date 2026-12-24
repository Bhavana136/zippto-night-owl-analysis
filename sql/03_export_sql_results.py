
import pandas as pd
from sqlalchemy import create_engine

# Connect to SQLite database
engine = create_engine("sqlite:///data/cleaned/zippto.db")

# Create reports folder if it doesn't exist
import os
os.makedirs("reports", exist_ok=True)

# Export night profitability by city
query_city = """
SELECT
   
    o.city AS city,
    COUNT(*) AS delivered_orders,
    ROUND(
        SUM(0.22 * (gmv - discount) + delivery_fee),
        2
    ) AS net_revenue,
    ROUND(SUM(7), 2) AS packaging_cost,
    ROUND(SUM(58), 2) AS rider_cost,
    ROUND(SUM(
        COALESCE(2300.0 / snc.total_night_orders, 0)
    ), 2) AS allocated_store_cost
FROM orders o
JOIN stores s ON o.store_id = s.store_id
LEFT JOIN (
    SELECT
        o.store_id,
        DATE(o.created_at) AS order_date,
        COUNT(*) AS total_night_orders
    FROM orders o
    JOIN stores s ON o.store_id = s.store_id
    WHERE DATE(o.created_at) >= '2026-09-28'
      AND CAST(strftime('%H', o.created_at) AS INTEGER) BETWEEN 0 AND 3
      AND s.night_enabled = 1
    GROUP BY o.store_id, DATE(o.created_at)
) snc
ON o.store_id = snc.store_id
AND DATE(o.created_at) = snc.order_date
WHERE DATE(o.created_at) >= '2026-09-28'
  AND CAST(strftime('%H', o.created_at) AS INTEGER) BETWEEN 0 AND 3
  AND o.status = 'DELIVERED'
GROUP BY o.city
ORDER BY o.city;
"""

df_city = pd.read_sql(query_city, engine)
df_city["total_contribution_margin"] = (
    df_city["net_revenue"]
    - df_city["packaging_cost"]
    - df_city["rider_cost"]
    - df_city["allocated_store_cost"]
)
df_city["contribution_margin_per_order"] = (
    df_city["total_contribution_margin"]
    / df_city["delivered_orders"]
)

df_city.to_csv("reports/night_profitability_by_city.csv", index=False)

# Export overall night profitability
df_overall = pd.DataFrame([{
    "delivered_night_orders": int(df_city["delivered_orders"].sum()),
    "net_revenue": round(df_city["net_revenue"].sum(), 2),
    "total_contribution_margin": round(
        df_city["total_contribution_margin"].sum(), 2
    ),
    "contribution_margin_per_order": round(
        df_city["total_contribution_margin"].sum()
        / df_city["delivered_orders"].sum(), 2
    )
}])

df_overall.to_csv("reports/overall_night_profitability.csv", index=False)

print("CSV files exported successfully!")
print(df_city)
print(df_overall)
