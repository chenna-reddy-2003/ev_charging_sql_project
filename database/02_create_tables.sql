-- 02_create_tables.sql
USE ev_charging;

CREATE TABLE stations (
    station_id    INT AUTO_INCREMENT PRIMARY KEY,
    station_name  VARCHAR(100) NOT NULL,
    city          VARCHAR(50)  NOT NULL,
    address       VARCHAR(150),
    opened_on     DATE NOT NULL
);

CREATE TABLE charger_types (
    type_id        INT AUTO_INCREMENT PRIMARY KEY,
    type_name      VARCHAR(30) NOT NULL UNIQUE,      -- Slow AC / Fast AC / DC Fast
    power_kw       DECIMAL(6,2) NOT NULL CHECK (power_kw > 0),
    price_per_kwh  DECIMAL(6,2) NOT NULL CHECK (price_per_kwh > 0)
);

CREATE TABLE chargers (
    charger_id    INT AUTO_INCREMENT PRIMARY KEY,
    station_id    INT NOT NULL,
    type_id       INT NOT NULL,
    status        ENUM('AVAILABLE','IN_USE','MAINTENANCE','OFFLINE') NOT NULL DEFAULT 'AVAILABLE',
    FOREIGN KEY (station_id) REFERENCES stations(station_id),
    FOREIGN KEY (type_id)    REFERENCES charger_types(type_id)
);

CREATE TABLE customers (
    customer_id    INT AUTO_INCREMENT PRIMARY KEY,
    full_name      VARCHAR(100) NOT NULL,
    phone          VARCHAR(15)  NOT NULL UNIQUE,
    email          VARCHAR(100) UNIQUE,
    wallet_balance DECIMAL(10,2) NOT NULL DEFAULT 0 CHECK (wallet_balance >= 0)
);

CREATE TABLE vehicles (
    vehicle_id    INT AUTO_INCREMENT PRIMARY KEY,
    customer_id   INT NOT NULL,
    reg_no        VARCHAR(15) NOT NULL UNIQUE,
    model         VARCHAR(50) NOT NULL,
    battery_kwh   DECIMAL(5,1) NOT NULL CHECK (battery_kwh > 0),
    FOREIGN KEY (customer_id) REFERENCES customers(customer_id)
);

CREATE TABLE bookings (
    booking_id    INT AUTO_INCREMENT PRIMARY KEY,
    customer_id   INT NOT NULL,
    charger_id    INT NOT NULL,
    slot_start    DATETIME NOT NULL,
    slot_end      DATETIME NOT NULL,
    status        ENUM('CONFIRMED','COMPLETED','CANCELLED') NOT NULL DEFAULT 'CONFIRMED',
    CHECK (slot_end > slot_start),
    FOREIGN KEY (customer_id) REFERENCES customers(customer_id),
    FOREIGN KEY (charger_id)  REFERENCES chargers(charger_id)
);

CREATE TABLE charging_sessions (
    session_id    INT AUTO_INCREMENT PRIMARY KEY,
    vehicle_id    INT NOT NULL,
    charger_id    INT NOT NULL,
    start_time    DATETIME NOT NULL,
    end_time      DATETIME,
    units_kwh     DECIMAL(8,2) DEFAULT 0,
    cost          DECIMAL(10,2) DEFAULT 0,
    status        ENUM('RUNNING','COMPLETED') NOT NULL DEFAULT 'RUNNING',
    FOREIGN KEY (vehicle_id) REFERENCES vehicles(vehicle_id),
    FOREIGN KEY (charger_id) REFERENCES chargers(charger_id)
);

CREATE TABLE payments (
    payment_id    INT AUTO_INCREMENT PRIMARY KEY,
    session_id    INT NOT NULL UNIQUE,
    paid_at       DATETIME NOT NULL,
    method        ENUM('WALLET','UPI','CARD') NOT NULL,
    amount        DECIMAL(10,2) NOT NULL,
    FOREIGN KEY (session_id) REFERENCES charging_sessions(session_id)
);

CREATE TABLE maintenance_logs (
    log_id        INT AUTO_INCREMENT PRIMARY KEY,
    charger_id    INT NOT NULL,
    issue         VARCHAR(150) NOT NULL,
    reported_on   DATETIME NOT NULL,
    resolved_on   DATETIME,
    repair_cost   DECIMAL(10,2) DEFAULT 0,
    FOREIGN KEY (charger_id) REFERENCES chargers(charger_id)
);

CREATE INDEX idx_sessions_charger ON charging_sessions(charger_id);
CREATE INDEX idx_sessions_vehicle ON charging_sessions(vehicle_id);
CREATE INDEX idx_bookings_charger ON bookings(charger_id, slot_start);
