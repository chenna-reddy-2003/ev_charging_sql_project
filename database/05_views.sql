-- 05_views.sql
USE ev_charging;

-- Live status board of all chargers
CREATE OR REPLACE VIEW vw_station_status AS
SELECT s.station_name, s.city, c.charger_id, t.type_name, t.power_kw, c.status
FROM chargers c
JOIN stations s      ON c.station_id = s.station_id
JOIN charger_types t ON c.type_id = t.type_id;

-- Full session details
CREATE OR REPLACE VIEW vw_session_details AS
SELECT cs.session_id, cu.full_name, v.reg_no, v.model, s.station_name,
       t.type_name, cs.start_time, cs.end_time, cs.units_kwh, cs.cost, cs.status
FROM charging_sessions cs
JOIN vehicles v       ON cs.vehicle_id = v.vehicle_id
JOIN customers cu     ON v.customer_id = cu.customer_id
JOIN chargers c       ON cs.charger_id = c.charger_id
JOIN stations s       ON c.station_id = s.station_id
JOIN charger_types t  ON c.type_id = t.type_id;

-- Revenue per station
CREATE OR REPLACE VIEW vw_station_revenue AS
SELECT s.station_id, s.station_name, s.city,
       COUNT(cs.session_id) AS total_sessions,
       COALESCE(SUM(cs.units_kwh),0) AS total_kwh,
       COALESCE(SUM(cs.cost),0) AS revenue
FROM stations s
LEFT JOIN chargers c          ON s.station_id = c.station_id
LEFT JOIN charging_sessions cs ON c.charger_id = cs.charger_id
GROUP BY s.station_id, s.station_name, s.city;

-- Open faults
CREATE OR REPLACE VIEW vw_open_faults AS
SELECT m.log_id, s.station_name, m.charger_id, m.issue, m.reported_on,
       TIMESTAMPDIFF(DAY, m.reported_on, NOW()) AS days_open
FROM maintenance_logs m
JOIN chargers c ON m.charger_id = c.charger_id
JOIN stations s ON c.station_id = s.station_id
WHERE m.resolved_on IS NULL;

-- Customer summary
CREATE OR REPLACE VIEW vw_customer_summary AS
SELECT cu.customer_id, cu.full_name, cu.wallet_balance,
       COUNT(cs.session_id) AS sessions, COALESCE(SUM(cs.cost),0) AS total_spent
FROM customers cu
LEFT JOIN vehicles v           ON cu.customer_id = v.customer_id
LEFT JOIN charging_sessions cs ON v.vehicle_id = cs.vehicle_id
GROUP BY cu.customer_id, cu.full_name, cu.wallet_balance;

-- Usage:
-- SELECT * FROM vw_station_status WHERE status = 'AVAILABLE';
-- SELECT * FROM vw_station_revenue ORDER BY revenue DESC;
