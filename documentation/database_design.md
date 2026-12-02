# Database Design – `ev_charging`

| Table | Purpose | PK | Foreign keys |
|---|---|---|---|
| stations | Charging locations | station_id | – |
| charger_types | Type, power (kW), price per kWh | type_id | – |
| chargers | Individual charging points + live status | charger_id | station_id, type_id |
| customers | Users with wallet balance | customer_id | – |
| vehicles | EVs owned by customers | vehicle_id | customer_id |
| bookings | Reserved time slots | booking_id | customer_id, charger_id |
| charging_sessions | Each charge: units, cost, status | session_id | vehicle_id, charger_id |
| payments | One payment per session | payment_id | session_id (unique) |
| maintenance_logs | Faults and repairs | log_id | charger_id |

## Relationships
- Station 1 : N Chargers; Charger Type 1 : N Chargers
- Customer 1 : N Vehicles; Customer 1 : N Bookings
- Charger 1 : N Bookings, Charger 1 : N Sessions, Charger 1 : N Maintenance logs
- Vehicle 1 : N Sessions
- Session 1 : 1 Payment

## Design decisions
- Price lives in `charger_types`, so changing a tariff is a one-row update.
- `charging_sessions.cost` stores the final amount so old sessions keep their historical price.
- Charger `status` is changed only by procedures, so the live board stays consistent.
- Normalized to 3NF: no repeated station, vehicle or tariff details.

## Objects
5 views, 4 functions, 6 stored procedures, 3 indexes.
