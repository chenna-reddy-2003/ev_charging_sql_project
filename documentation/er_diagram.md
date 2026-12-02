# E-R Diagram – EV Charging Network

Paste into https://mermaid.live (or any Mermaid viewer / GitHub / VS Code preview).

```mermaid
erDiagram
    STATIONS      ||--o{ CHARGERS : "has"
    CHARGER_TYPES ||--o{ CHARGERS : "defines"
    CUSTOMERS     ||--o{ VEHICLES : "owns"
    CUSTOMERS     ||--o{ BOOKINGS : "makes"
    CHARGERS      ||--o{ BOOKINGS : "reserved in"
    VEHICLES      ||--o{ CHARGING_SESSIONS : "charges in"
    CHARGERS      ||--o{ CHARGING_SESSIONS : "used for"
    CHARGING_SESSIONS ||--o| PAYMENTS : "paid by"
    CHARGERS      ||--o{ MAINTENANCE_LOGS : "has faults"

    STATIONS { int station_id PK
        varchar station_name
        varchar city
        varchar address
        date opened_on }
    CHARGER_TYPES { int type_id PK
        varchar type_name
        decimal power_kw
        decimal price_per_kwh }
    CHARGERS { int charger_id PK
        int station_id FK
        int type_id FK
        enum status }
    CUSTOMERS { int customer_id PK
        varchar full_name
        varchar phone
        varchar email
        decimal wallet_balance }
    VEHICLES { int vehicle_id PK
        int customer_id FK
        varchar reg_no
        varchar model
        decimal battery_kwh }
    BOOKINGS { int booking_id PK
        int customer_id FK
        int charger_id FK
        datetime slot_start
        datetime slot_end
        enum status }
    CHARGING_SESSIONS { int session_id PK
        int vehicle_id FK
        int charger_id FK
        datetime start_time
        datetime end_time
        decimal units_kwh
        decimal cost
        enum status }
    PAYMENTS { int payment_id PK
        int session_id FK
        datetime paid_at
        enum method
        decimal amount }
    MAINTENANCE_LOGS { int log_id PK
        int charger_id FK
        varchar issue
        datetime reported_on
        datetime resolved_on
        decimal repair_cost }
```
