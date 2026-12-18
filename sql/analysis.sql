-- 1. Fleet KPIs
SELECT ROUND((SELECT SUM(total_cost) FROM fuel_purchases) / SUM(distance_km), 3) AS fuel_usd_per_km,
       ROUND((SELECT SUM(total_cost) FROM maintenance_records) / SUM(distance_km), 3) AS maint_usd_per_km,
       ROUND(SUM(distance_km) / (SUM(fuel_gallons_used) * 3.785412), 2) AS km_per_litre
FROM trips;

-- 2. Ten costliest trucks per km
WITH tr AS (SELECT truck_id, SUM(distance_km) km FROM trips GROUP BY truck_id),
     f  AS (SELECT truck_id, SUM(total_cost) fuel FROM fuel_purchases GROUP BY truck_id),
     m  AS (SELECT truck_id, SUM(total_cost) maint, SUM(downtime_hours) down FROM maintenance_records GROUP BY truck_id)
SELECT t.truck_id, t.make, t.model_year, ROUND((f.fuel + COALESCE(m.maint,0)) / tr.km, 3) AS usd_per_km,
       ROUND(COALESCE(m.down,0)) AS downtime_hours
FROM trucks t JOIN tr USING (truck_id) JOIN f USING (truck_id) LEFT JOIN m USING (truck_id)
ORDER BY usd_per_km DESC LIMIT 10;

-- 3. Utilisation: share of days in the data period with a dispatch
WITH p AS (SELECT julianday(MAX(dispatch_date)) - julianday(MIN(dispatch_date)) + 1 AS days FROM trips)
SELECT t.truck_id, t.status, ROUND(COUNT(DISTINCT tr.dispatch_date) * 100.0 / p.days, 1) AS utilisation_pct
FROM trucks t LEFT JOIN trips tr USING (truck_id) CROSS JOIN p
GROUP BY t.truck_id ORDER BY utilisation_pct LIMIT 10;

-- 4. Downtime and cost by maintenance type
SELECT maintenance_type, COUNT(*) AS jobs, ROUND(SUM(downtime_hours)) AS downtime_hours,
       ROUND(SUM(total_cost)) AS cost_usd
FROM maintenance_records GROUP BY maintenance_type ORDER BY cost_usd DESC;

-- 5. On-time delivery by year
SELECT substr(scheduled_datetime,1,4) AS year, COUNT(*) AS deliveries, ROUND(AVG(on_time)*100,1) AS on_time_pct
FROM delivery_events WHERE event_type = 'Delivery' GROUP BY year;

-- 6. Ten worst lanes for on-time delivery
SELECT r.lane, COUNT(*) AS deliveries, ROUND(AVG(e.on_time)*100,1) AS on_time_pct
FROM delivery_events e JOIN loads l USING (load_id) JOIN routes r USING (route_id)
WHERE e.event_type = 'Delivery' GROUP BY r.route_id ORDER BY on_time_pct LIMIT 10;
