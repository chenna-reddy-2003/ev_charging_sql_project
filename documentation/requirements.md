# Requirements – EV Charging Station Network Management System

## 1. Problem
Electric-vehicle owners need to find a working charger, book a time slot, charge, and pay. The operator needs live charger status, revenue reports and fault tracking across many stations.

## 2. Functional Requirements
1. Manage stations in multiple cities, each with several chargers.
2. Three charger types (Slow AC, Fast AC, DC Fast), each with its own power (kW) and price per kWh.
3. Track live charger status: AVAILABLE, IN_USE, MAINTENANCE, OFFLINE.
4. Customers register vehicles (registration number, model, battery size) and keep a prepaid wallet.
5. Customers can book a time slot; overlapping bookings on the same charger are rejected.
6. A session can start only on an AVAILABLE charger; ending it calculates units, cost and payment, and frees the charger.
7. Payment by wallet (if balance is enough), UPI or card.
8. Faults are logged; reporting a fault moves the charger to MAINTENANCE and resolving it brings it back.
9. Reports: revenue per station, peak hours, charger-type usage, top customers, open faults, repair cost.

## 3. Non-Functional Requirements
- Integrity via primary/foreign keys, UNIQUE, CHECK and ENUM constraints.
- Indexes on charger, vehicle and booking time lookups.
- Business rules kept inside stored procedures and functions.

## 4. Software
MySQL 8.0+ and MySQL Workbench / DBeaver / CLI.
