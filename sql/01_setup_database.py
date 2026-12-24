import pandas as pd
from sqlalchemy import create_engine
from pathlib import Path

# Project directory
BASE_DIR = Path(__file__).resolve().parent.parent

# CSV file path
csv_path = BASE_DIR / "data" / "cleaned" / "cleaned_orders_final.csv"

# SQLite database path
db_path = BASE_DIR / "data" / "cleaned" / "zippto.db"

# Read cleaned dataset
df = pd.read_csv(csv_path)

# Create SQLite database connection
engine = create_engine(f"sqlite:///{db_path}")

# Import data into SQLite
df.to_sql(
    name="orders",
    con=engine,
    if_exists="replace",
    index=False
)

print("Database created successfully!")
print("Total rows imported:", len(df))
print("Total columns:", len(df.columns))
print("Database location:", db_path)


# Verify database
with engine.connect() as connection:

    result = connection.exec_driver_sql(
        "SELECT COUNT(*) FROM orders"
    )

    total_rows = result.scalar()

    print("\nDatabase verification:")
    print("Total records:", total_rows)

    result = connection.exec_driver_sql(
        "PRAGMA table_info(orders)"
    )

    print("\nTable columns:")
    for column in result:
        print(column[1])