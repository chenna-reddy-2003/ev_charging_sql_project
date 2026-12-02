-- 04_queries.sql
USE ev_charging;

-- 1. Chargers with station, type and current status
SELECT s.station_name, s.city, t.type_name, t.power_kw, c.charger_id, c.status
FROM chargers c
JOIN stations s      ON c.station_id = s.station_id
JOIN charger_types t ON c.type_id = t.type_id
ORDER BY s.station_name;

-- 2. Available DC Fast chargers right now
SELECT s.station_name, c.charger_id
FROM chargers c
JOIN stations s      ON c.station_id = s.station_id
JOIN charger_types t ON c.type_id = t.type_id
WHERE c.status = 'AVAILABLE' AND t.type_name = 'DC Fast';

-- 3. Total energy (kWh) and revenue per station
SELECT s.station_name, SUM(cs.units_kwh) AS total_kwh, SUM(cs.cost) AS revenue
FROM charging_sessions cs
JOIN chargers c  ON cs.charger_id = c.charger_id
JOIN stations s  ON c.station_id = s.station_id
GROUP BY s.station_name ORDER BY revenue DESC;

-- 4. Monthly revenue
SELECT DATE_FORMAT(start_time,'%Y-%m') AS month, COUNT(*) AS sessions, SUM(cost) AS revenue
FROM charging_sessions GROUP BY month ORDER BY month;

-- 5. Most used charger type
SELECT t.type_name, COUNT(*) AS times_used, SUM(cs.units_kwh) AS kwh
FROM charging_sessions cs
JOIN chargers c      ON cs.charger_id = c.charger_id
JOIN charger_types t ON c.type_id = t.type_id
GROUP BY t.type_name ORDER BY times_used DESC;

-- 6. Top 3 customers by spending
SELECT cu.full_name, SUM(cs.cost) AS total_spent
FROM charging_sessions cs
JOIN vehicles v   ON cs.vehicle_id = v.vehicle_id
JOIN customers cu ON v.customer_id = cu.customer_id
GROUP BY cu.customer_id, cu.full_name ORDER BY total_spent DESC LIMIT 3;

-- 7. Average session duration (minutes) per station
SELECT s.station_name,
       ROUND(AVG(TIMESTAMPDIFF(MINUTE, cs.start_time, cs.end_time)),1) AS avg_minutes
FROM charging_sessions cs
JOIN chargers c ON cs.charger_id = c.charger_id
JOIN stations s ON c.station_id = s.station_id
GROUP BY s.station_name;

-- 8. Peak hours: sessions started per hour of day
SELECT HOUR(start_time) AS hour_of_day, COUNT(*) AS sessions
FROM charging_sessions GROUP BY hour_of_day ORDER BY sessions DESC;

-- 9. Chargers with unresolved faults
SELECT c.charger_id, s.station_name, m.issue, m.reported_on
FROM maintenance_logs m
JOIN chargers c ON m.charger_id = c.charger_id
JOIN stations s ON c.station_id = s.station_id
WHERE m.resolved_on IS NULL;

-- 10. Total repair cost per station
SELECT s.station_name, SUM(m.repair_cost) AS repair_cost
FROM maintenance_logs m
JOIN chargers c ON m.charger_id = c.charger_id
JOIN stations s ON c.station_id = s.station_id
GROUP BY s.station_name;

-- 11. Customers with low wallet balance (< 500)
SELECT full_name, phone, wallet_balance FROM customers WHERE wallet_balance < 500;

-- 12. Chargers that were never used
SELECT c.charger_id, s.station_name
FROM chargers c JOIN stations s ON c.station_id = s.station_id
WHERE c.charger_id NOT IN (SELECT DISTINCT charger_id FROM charging_sessions);

-- 13. Double-booking check: overlapping confirmed bookings on same charger
SELECT a.booking_id AS booking_1, b.booking_id AS booking_2, a.charger_id
FROM bookings a JOIN bookings b
  ON a.charger_id = b.charger_id AND a.booking_id < b.booking_id
 AND a.status = 'CONFIRMED' AND b.status = 'CONFIRMED'
 AND a.slot_start < b.slot_end AND a.slot_end > b.slot_start;

-- 14. Payment method share
SELECT method, COUNT(*) AS payments, SUM(amount) AS amount FROM payments GROUP BY method;
