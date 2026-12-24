import pandas as pd
from sqlalchemy import create_engine

# Connect to existing SQLite database
engine = create_engine("sqlite:///data/cleaned/zippto.db")

# Read stores dataset
stores = pd.read_csv("data/raw/stores.csv")

# Import stores into SQLite
stores.to_sql(
    "stores",
    engine,
    if_exists="replace",
    index=False
)

print("Stores table imported successfully!")

# Verify the imported data
with engine.connect() as connection:
    from sqlalchemy import text

    result = connection.execute(
        text("SELECT * FROM stores")
    )

    for row in result:
        print(row)