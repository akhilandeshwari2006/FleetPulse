"""Clean the Kaggle files, save clean CSVs for Power BI, and load SQLite."""
import sqlite3
from pathlib import Path
import pandas as pd

raw, clean = Path("data/raw"), Path("data/clean")
clean.mkdir(parents=True, exist_ok=True)
names = ["trucks", "trips", "fuel_purchases", "maintenance_records", "loads", "delivery_events", "routes"]
t = {n: pd.read_csv(raw / f"{n}.csv").drop_duplicates() for n in names}
trips, fuel = t["trips"], t["fuel_purchases"]

# Missing truck_id cannot be recovered: trip and fuel gaps coincide, so these rows stay blank
print("Rows without truck_id (trips, fuel):", trips["truck_id"].isna().sum(), fuel["truck_id"].isna().sum())

trips["distance_km"] = (trips["actual_distance_miles"] * 1.609344).round(1)
fuel["litres"] = (fuel["gallons"] * 3.785412).round(1)
ev = t["delivery_events"]
ev["on_time"] = ev["on_time_flag"].astype(str).str.lower().eq("true").astype(int)
r = t["routes"]
r["lane"] = r["origin_city"] + " - " + r["destination_city"]

with sqlite3.connect("fleetpulse.db") as con:
    for n, df in t.items():
        df.to_csv(clean / f"{n}.csv", index=False)
        df.to_sql(n, con, index=False, if_exists="replace")
print("Saved data/clean and fleetpulse.db")
