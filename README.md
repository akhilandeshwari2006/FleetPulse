# FleetPulse: Fleet Management & Operational Analytics

Analysis of fleet cost, fuel efficiency, utilisation, downtime and delivery performance for 2022-2024.

**Data:** [Logistics Operations Database](https://www.kaggle.com/datasets/yogape/logistics-operations-database) from Kaggle.
It is a **synthetic** dataset, so the findings show the method and are not about a real company.

**Tools:** Python (pandas), SQL (SQLite), Power BI

## Dashboard
![Cost and maintenance](page1.png)
![Delivery and utilisation](page2.png)

## Key results
| Measure | Value |
|---|---|
| Distance | 196.6M km |
| Fuel cost | $95.59M |
| Maintenance cost | $5.73M |
| Cost per km (fuel + maintenance) | $0.52 |
| Fuel efficiency | 2.74 km per litre |
| Utilisation (all 120 trucks) | 43.2% |
| On-time delivery | 44.6% |

## Findings and recommendations
1. **Fuel is about 94% of fuel and maintenance spend.** Start cost reduction with fuel efficiency.
2. **28 of 120 trucks made no trips** (13 marked Inactive, 15 Maintenance). Check their status before keeping, repairing or selling them.
3. **On-time delivery is low across the fleet.** Even the ten worst lanes (42-43%) are close to the 44.6% average, so review scheduling in general rather than a few routes.
4. **Downtime is similar across maintenance types** (about 10,000-10,700 hours each). Inspections cost much less but take as much time, so check whether they can be scheduled or done faster.

## How to run
1. Put trucks, trips, fuel_purchases, maintenance_records, loads, delivery_events and routes CSV files in `data/raw`.
2. `pip install pandas`
3. `python 1_clean_and_load.py`
4. `python 2_run_analysis.py`
5. Import `data/clean` into Power BI.

## Limitations
Some trips and fuel purchases have no truck ID. They are excluded from per-truck results but kept in fleet totals.
Fuel cost uses fuel purchases, while fuel efficiency uses fuel burned on trips.
