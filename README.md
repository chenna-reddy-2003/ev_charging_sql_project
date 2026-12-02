# EV Charging Station Network Management System – SQL Project

```
ev_charging_sql_project/
├── database/
│   ├── 01_create_database.sql
│   ├── 02_create_tables.sql
│   ├── 03_insert_data.sql
│   ├── 04_queries.sql
│   ├── 05_views.sql
│   ├── 06_procedures.sql
│   ├── 07_functions.sql
│   └── run_all.sql
└── documentation/
    ├── database_design.md
    ├── requirements.md
    └── er_diagram.md
```

Run (MySQL 8+):
```
cd database
mysql -u root -p < run_all.sql
```
Note: `run_all.sql` loads functions (07) before procedures (06) because procedures call `fn_session_cost`.
If running files manually in Workbench, run 07 before 06.
