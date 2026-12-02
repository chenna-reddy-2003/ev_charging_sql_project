-- 06_procedures.sql  (run 07_functions.sql first - these procedures use fn_session_cost)
USE ev_charging;
DELIMITER //

-- 1. Top up wallet
CREATE PROCEDURE sp_topup_wallet(IN p_customer_id INT, IN p_amount DECIMAL(10,2))
BEGIN
    IF p_amount <= 0 THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Amount must be positive';
    END IF;
    UPDATE customers SET wallet_balance = wallet_balance + p_amount
    WHERE customer_id = p_customer_id;
END //

-- 2. Book a slot (rejects overlapping bookings and unavailable chargers)
CREATE PROCEDURE sp_book_slot(IN p_customer_id INT, IN p_charger_id INT,
                              IN p_start DATETIME, IN p_end DATETIME)
BEGIN
    DECLARE v_status VARCHAR(20);
    DECLARE v_clash INT;

    SELECT status INTO v_status FROM chargers WHERE charger_id = p_charger_id;
    IF v_status IN ('MAINTENANCE','OFFLINE') THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Charger is not in service';
    END IF;

    SELECT COUNT(*) INTO v_clash FROM bookings
    WHERE charger_id = p_charger_id AND status = 'CONFIRMED'
      AND p_start < slot_end AND p_end > slot_start;
    IF v_clash > 0 THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Slot already booked';
    END IF;

    INSERT INTO bookings (customer_id, charger_id, slot_start, slot_end)
    VALUES (p_customer_id, p_charger_id, p_start, p_end);
END //

-- 3. Start a charging session (charger must be AVAILABLE)
CREATE PROCEDURE sp_start_session(IN p_vehicle_id INT, IN p_charger_id INT, OUT p_session_id INT)
BEGIN
    DECLARE v_status VARCHAR(20);
    SELECT status INTO v_status FROM chargers WHERE charger_id = p_charger_id;
    IF v_status <> 'AVAILABLE' THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Charger is not available';
    END IF;

    INSERT INTO charging_sessions (vehicle_id, charger_id, start_time)
    VALUES (p_vehicle_id, p_charger_id, NOW());
    SET p_session_id = LAST_INSERT_ID();

    UPDATE chargers SET status = 'IN_USE' WHERE charger_id = p_charger_id;
END //

-- 4. End a session: calculate cost, take payment (wallet first, else UPI), free the charger
CREATE PROCEDURE sp_end_session(IN p_session_id INT, IN p_units DECIMAL(8,2))
BEGIN
    DECLARE v_charger INT; DECLARE v_customer INT;
    DECLARE v_cost DECIMAL(10,2); DECLARE v_wallet DECIMAL(10,2);

    SELECT cs.charger_id, v.customer_id INTO v_charger, v_customer
    FROM charging_sessions cs JOIN vehicles v ON cs.vehicle_id = v.vehicle_id
    WHERE cs.session_id = p_session_id AND cs.status = 'RUNNING';

    IF v_charger IS NULL THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'No running session found';
    END IF;

    SET v_cost = fn_session_cost(v_charger, p_units);

    UPDATE charging_sessions
    SET end_time = NOW(), units_kwh = p_units, cost = v_cost, status = 'COMPLETED'
    WHERE session_id = p_session_id;

    SELECT wallet_balance INTO v_wallet FROM customers WHERE customer_id = v_customer;
    IF v_wallet >= v_cost THEN
        UPDATE customers SET wallet_balance = wallet_balance - v_cost WHERE customer_id = v_customer;
        INSERT INTO payments (session_id, paid_at, method, amount)
        VALUES (p_session_id, NOW(), 'WALLET', v_cost);
    ELSE
        INSERT INTO payments (session_id, paid_at, method, amount)
        VALUES (p_session_id, NOW(), 'UPI', v_cost);
    END IF;

    UPDATE chargers SET status = 'AVAILABLE' WHERE charger_id = v_charger;
END //

-- 5. Report a fault: charger goes to MAINTENANCE
CREATE PROCEDURE sp_report_fault(IN p_charger_id INT, IN p_issue VARCHAR(150))
BEGIN
    INSERT INTO maintenance_logs (charger_id, issue, reported_on) VALUES (p_charger_id, p_issue, NOW());
    UPDATE chargers SET status = 'MAINTENANCE' WHERE charger_id = p_charger_id;
END //

-- 6. Resolve a fault: charger goes back to AVAILABLE
CREATE PROCEDURE sp_resolve_fault(IN p_log_id INT, IN p_cost DECIMAL(10,2))
BEGIN
    DECLARE v_charger INT;
    SELECT charger_id INTO v_charger FROM maintenance_logs WHERE log_id = p_log_id;
    UPDATE maintenance_logs SET resolved_on = NOW(), repair_cost = p_cost WHERE log_id = p_log_id;
    UPDATE chargers SET status = 'AVAILABLE' WHERE charger_id = v_charger;
END //

DELIMITER ;

-- Usage example (full live flow):
-- CALL sp_topup_wallet(2, 500);
-- CALL sp_start_session(1, 1, @sid);
-- CALL sp_end_session(@sid, 12.5);
-- CALL sp_book_slot(1, 3, '2026-11-25 10:00:00', '2026-11-25 11:00:00');
-- CALL sp_report_fault(1, 'Charging gun stuck');
