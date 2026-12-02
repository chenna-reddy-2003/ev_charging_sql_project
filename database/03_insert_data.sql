-- 03_insert_data.sql
USE ev_charging;

INSERT INTO stations (station_name, city, address, opened_on) VALUES
('Gachibowli Hub',   'Hyderabad', 'DLF Road, Gachibowli',     '2024-01-15'),
('HITEC City Point', 'Hyderabad', 'Mindspace Circle',         '2024-06-10'),
('Koramangala EV',   'Bengaluru', '5th Block, Koramangala',   '2025-02-01'),
('Bandra Charge',    'Mumbai',    'Linking Road, Bandra',     '2025-08-20');

INSERT INTO charger_types (type_name, power_kw, price_per_kwh) VALUES
('Slow AC',  7.40,  10.00),
('Fast AC', 22.00,  14.00),
('DC Fast', 60.00,  18.00);

INSERT INTO chargers (station_id, type_id, status) VALUES
(1,1,'AVAILABLE'), (1,2,'AVAILABLE'), (1,3,'AVAILABLE'),
(2,2,'AVAILABLE'), (2,3,'MAINTENANCE'),
(3,1,'AVAILABLE'), (3,3,'AVAILABLE'),
(4,2,'AVAILABLE'), (4,3,'OFFLINE');

INSERT INTO customers (full_name, phone, email, wallet_balance) VALUES
('Ravi Kumar',    '9876500001', 'ravi@example.com',   1500.00),
('Anjali Sharma', '9876500002', 'anjali@example.com',  300.00),
('Suresh Reddy',  '9876500003', 'suresh@example.com', 2500.00),
('Priya Singh',   '9876500004', 'priya@example.com',     0.00),
('Arjun Nair',    '9876500005', 'arjun@example.com',   800.00),
('Meena Iyer',    '9876500006', 'meena@example.com',  5000.00);

INSERT INTO vehicles (customer_id, reg_no, model, battery_kwh) VALUES
(1, 'TS09EV1001', 'Tata Nexon EV',   30.2),
(2, 'MH02EV2002', 'MG ZS EV',        50.3),
(3, 'TS08EV3003', 'Hyundai Kona',    39.2),
(4, 'DL01EV4004', 'Tata Tiago EV',   24.0),
(5, 'KA03EV5005', 'Mahindra XUV400', 39.4),
(6, 'KA05EV6006', 'BYD Atto 3',      60.5),
(1, 'TS09EV1007', 'MG Comet',        17.3);

INSERT INTO charging_sessions (vehicle_id, charger_id, start_time, end_time, units_kwh, status) VALUES
(1, 2, '2026-10-02 09:00:00', '2026-10-02 10:30:00', 18.50, 'COMPLETED'),
(2, 8, '2026-10-05 18:15:00', '2026-10-05 19:40:00', 25.00, 'COMPLETED'),
(3, 3, '2026-10-09 07:30:00', '2026-10-09 08:15:00', 32.00, 'COMPLETED'),
(4, 1, '2026-10-12 22:00:00', '2026-10-13 04:30:00', 20.00, 'COMPLETED'),
(5, 7, '2026-10-20 12:00:00', '2026-10-20 12:50:00', 30.50, 'COMPLETED'),
(6, 7, '2026-11-03 17:00:00', '2026-11-03 18:10:00', 45.00, 'COMPLETED'),
(1, 4, '2026-11-08 10:00:00', '2026-11-08 11:20:00', 15.00, 'COMPLETED'),
(7, 6, '2026-11-14 21:00:00', '2026-11-15 02:00:00', 12.00, 'COMPLETED'),
(3, 2, '2026-11-17 08:00:00', '2026-11-17 09:00:00', 20.00, 'COMPLETED');

-- Cost = units x price per kWh of that charger's type
UPDATE charging_sessions s
JOIN chargers c      ON s.charger_id = c.charger_id
JOIN charger_types t ON c.type_id = t.type_id
SET s.cost = s.units_kwh * t.price_per_kwh;

INSERT INTO payments (session_id, paid_at, method, amount)
SELECT session_id, end_time,
       CASE MOD(session_id,3) WHEN 0 THEN 'WALLET' WHEN 1 THEN 'UPI' ELSE 'CARD' END,
       cost
FROM charging_sessions WHERE status = 'COMPLETED';

INSERT INTO bookings (customer_id, charger_id, slot_start, slot_end, status) VALUES
(1, 2, '2026-11-20 09:00:00', '2026-11-20 10:00:00', 'CONFIRMED'),
(2, 3, '2026-11-20 09:30:00', '2026-11-20 10:30:00', 'CONFIRMED'),
(3, 7, '2026-11-21 18:00:00', '2026-11-21 19:00:00', 'CANCELLED'),
(5, 4, '2026-11-19 14:00:00', '2026-11-19 15:00:00', 'CONFIRMED'),
(6, 3, '2026-10-30 08:00:00', '2026-10-30 09:00:00', 'COMPLETED');

INSERT INTO maintenance_logs (charger_id, issue, reported_on, resolved_on, repair_cost) VALUES
(5, 'Cooling fan failure',       '2026-11-10 11:00:00', NULL,                  0),
(9, 'Connector cable damaged',   '2026-11-01 09:30:00', NULL,                  0),
(3, 'Display not working',       '2026-09-15 10:00:00', '2026-09-16 15:00:00', 2500.00),
(7, 'Software update failure',   '2026-10-05 14:00:00', '2026-10-05 18:30:00',  800.00);
