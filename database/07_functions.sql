-- 07_functions.sql
USE ev_charging;
DELIMITER //

-- 1. Cost of charging 'units' kWh on a given charger
CREATE FUNCTION fn_session_cost(p_charger_id INT, p_units DECIMAL(8,2))
RETURNS DECIMAL(10,2)
DETERMINISTIC READS SQL DATA
BEGIN
    DECLARE v_rate DECIMAL(6,2);
    SELECT t.price_per_kwh INTO v_rate
    FROM chargers c JOIN charger_types t ON c.type_id = t.type_id
    WHERE c.charger_id = p_charger_id;
    RETURN ROUND(p_units * v_rate, 2);
END //

-- 2. Estimated minutes to charge a battery from 'from_pct' to 'to_pct' on a charger
CREATE FUNCTION fn_estimated_minutes(p_vehicle_id INT, p_charger_id INT, p_from_pct INT, p_to_pct INT)
RETURNS INT
DETERMINISTIC READS SQL DATA
BEGIN
    DECLARE v_battery DECIMAL(5,1);
    DECLARE v_power   DECIMAL(6,2);
    SELECT battery_kwh INTO v_battery FROM vehicles WHERE vehicle_id = p_vehicle_id;
    SELECT t.power_kw INTO v_power
    FROM chargers c JOIN charger_types t ON c.type_id = t.type_id
    WHERE c.charger_id = p_charger_id;
    RETURN CEIL(v_battery * (p_to_pct - p_from_pct) / 100 / v_power * 60);
END //

-- 3. Customer tier based on lifetime spending
CREATE FUNCTION fn_customer_tier(p_customer_id INT)
RETURNS VARCHAR(10)
DETERMINISTIC READS SQL DATA
BEGIN
    DECLARE v_spent DECIMAL(12,2);
    SELECT COALESCE(SUM(cs.cost),0) INTO v_spent
    FROM charging_sessions cs JOIN vehicles v ON cs.vehicle_id = v.vehicle_id
    WHERE v.customer_id = p_customer_id;
    RETURN CASE WHEN v_spent >= 1000 THEN 'GOLD'
                WHEN v_spent >= 400  THEN 'SILVER'
                ELSE 'BRONZE' END;
END //

-- 4. Percentage of a station's chargers that are AVAILABLE
CREATE FUNCTION fn_station_availability(p_station_id INT)
RETURNS DECIMAL(5,2)
DETERMINISTIC READS SQL DATA
BEGIN
    DECLARE v_total INT; DECLARE v_avail INT;
    SELECT COUNT(*), SUM(status = 'AVAILABLE') INTO v_total, v_avail
    FROM chargers WHERE station_id = p_station_id;
    RETURN IF(v_total = 0, 0, ROUND(v_avail * 100 / v_total, 2));
END //

DELIMITER ;

-- Usage:
-- SELECT fn_session_cost(3, 20);                     -- 20 kWh on charger 3
-- SELECT fn_estimated_minutes(1, 2, 20, 80);         -- 20% to 80%
-- SELECT full_name, fn_customer_tier(customer_id) FROM customers;
-- SELECT station_name, fn_station_availability(station_id) AS pct_available FROM stations;
