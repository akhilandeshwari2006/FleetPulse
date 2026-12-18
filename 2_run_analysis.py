import sqlite3
import pandas as pd

with sqlite3.connect("fleetpulse.db") as con:
    for query in open("sql/analysis.sql").read().split(";\n"):
        if query.strip():
            print("\n" + query.strip().splitlines()[0])
            print(pd.read_sql(query.strip().rstrip(";"), con).to_string(index=False))
