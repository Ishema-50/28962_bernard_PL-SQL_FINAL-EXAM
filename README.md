# Intelligent Stock Optimization and Auto Replenishment System

## Project Overview

This is a comprehensive PL/SQL Oracle database system designed to help sellers and suppliers monitor stock levels and predict restocking needs based on previous sales patterns. The system automatically generates "Restock Alert" notifications when product quantities fall below minimum thresholds, enabling proactive inventory management.

## Student Information

- **Student ID:** 28962
- **Name:** ISHEMA MANZI Bernard
- **Group:** D
- **Course:** Database Development with PL/SQL (INSY 8311)
- **Institution:** Adventist University of Central Africa (AUCA)
- **Lecturer:** Eric Maniraguha
- **Academic Year:** 2025-2026 | Semester: I
- **Project Completion Date:** December 7, 2025

## Problem Statement

Traditional inventory management systems lack intelligent prediction capabilities and automated alert mechanisms. This system addresses the critical need for:
- Real-time stock level monitoring across multiple warehouses
- Automated restock alerts based on minimum stock thresholds
- Sales pattern analysis for demand forecasting
- Supplier performance tracking
- Comprehensive audit logging for compliance

## Key Objectives

1. **Automated Stock Monitoring:** Continuously monitor stock levels and generate alerts when products fall below minimum thresholds
2. **Sales Pattern Analysis:** Analyze historical sales data to predict future demand
3. **Intelligent Replenishment:** Automatically suggest optimal restock quantities based on sales forecasts
4. **Supplier Management:** Track supplier performance and delivery metrics
5. **Audit & Compliance:** Comprehensive logging of all database operations with weekday/holiday restrictions
6. **Business Intelligence:** Provide analytical insights through window functions and aggregations

## Database Information

- **Database Name:** `d_28962_bernard_stockOptimization_db`
- **Admin User:** `bernard`
- **Password:** `bernard`
- **Tablespaces:**
  - `stock_data` - Data storage
  - `stock_index` - Index storage
  - `stock_temp` - Temporary operations

## Quick Start Instructions

### 1. Database Setup
```sql
-- Run as SYSDBA
@database/scripts/01_database_setup.sql
```

### 2. Create Tables
```sql
-- Connect as bernard user
CONNECT bernard/bernard@d_28962_bernard_stockOptimization_db
@database/scripts/02_create_tables.sql
```

### 3. Insert Data
```sql
@database/scripts/03_insert_data.sql
```

### 4. Create Procedures and Functions
```sql
@database/scripts/04_procedures_functions.sql
```

### 5. Create Packages
```sql
@database/scripts/05_packages_cursors.sql
```

### 6. Create Triggers
```sql
@database/scripts/06_triggers_audit.sql
```

## Project Structure

```
bernard_pl_sql/
├── README.md                          # This file
├── database/
│   ├── scripts/
│   │   ├── 01_database_setup.sql      # PDB creation and configuration
│   │   ├── 02_create_tables.sql       # Table creation scripts
│   │   ├── 03_insert_data.sql         # Data insertion scripts
│   │   ├── 04_procedures_functions.sql # PL/SQL procedures and functions
│   │   ├── 05_packages_cursors.sql    # Packages and window functions
│   │   └── 06_triggers_audit.sql      # Triggers and audit logging
│   └── documentation/                 # Database documentation
├── queries/
│   ├── data_retrieval.sql             # Basic retrieval queries
│   ├── analytics_queries.sql          # Analytics with window functions
│   └── audit_queries.sql              # Audit log queries
├── business_intelligence/
│   ├── bi_requirements.md             # BI requirements
│   ├── dashboards.md                  # Dashboard specifications
│   └── kpi_definitions.md             # KPI definitions
├── screenshots/
│   ├── oem_monitoring/                # OEM monitoring screenshots
│   ├── database_objects/              # Database object screenshots
│   └── test_results/                  # Test execution screenshots
└── documentation/
    ├── data_dictionary.md             # Complete data dictionary
    ├── architecture.md                # System architecture
    └── design_decisions.md            # Design decisions and rationale
```

## Key Features

### 1. Automated Stock Monitoring
- Real-time stock level tracking
- Automatic alert generation when stock falls below thresholds
- Multi-warehouse support

### 2. Sales Forecasting
- Historical sales pattern analysis
- 30-day demand forecasting
- Optimal stock level calculations

### 3. PL/SQL Components
- **5 Procedures:** Stock checking, sale processing, order management, price updates, order receiving
- **5 Functions:** Stock value calculation, sales forecast, restock validation, profit margin, supplier performance
- **2 Packages:** Stock management package, Analytics package with window functions
- **5 Triggers:** Weekday/holiday restrictions, audit logging, auto-alert generation

### 4. Business Rules
- **Weekday/Holiday Restrictions:** DML operations (INSERT/UPDATE/DELETE) are blocked on weekdays (Monday-Friday) and public holidays
- **Automatic Alerts:** System generates restock alerts when stock falls below minimum levels
- **Comprehensive Auditing:** All operations are logged with success/denial status

### 5. Analytics Capabilities
- Sales ranking with ROW_NUMBER(), RANK(), DENSE_RANK()
- Stock movement analysis with LAG() and LEAD()
- Product performance metrics with window functions
- Time series analysis with moving averages

## Database Schema

### Core Tables
- **suppliers** - Supplier information
- **products** - Product catalog
- **warehouses** - Warehouse locations
- **stock_levels** - Current stock quantities
- **sales** - Sales transactions
- **restock_alerts** - Low stock notifications
- **restock_orders** - Purchase orders
- **public_holidays** - Holiday calendar
- **audit_log** - Operation audit trail

## Testing

### Test Weekday Restriction
```sql
-- This will be DENIED on weekdays
INSERT INTO stock_levels (stock_id, product_id, warehouse_id, current_quantity)
VALUES (seq_stock_levels.NEXTVAL, 1, 1, 100);
```

### Test Weekend Allowance
```sql
-- This will be ALLOWED on weekends
INSERT INTO stock_levels (stock_id, product_id, warehouse_id, current_quantity)
VALUES (seq_stock_levels.NEXTVAL, 1, 1, 100);
```

### Test Stock Alert Generation
```sql
-- Check stock levels and generate alerts
EXEC check_stock_levels_and_alert();
```

## Sample Queries

### Get Low Stock Products
```sql
SELECT p.product_name, w.warehouse_name, s.current_quantity, p.min_stock_level
FROM stock_levels s
JOIN products p ON s.product_id = p.product_id
JOIN warehouses w ON s.warehouse_id = w.warehouse_id
WHERE s.current_quantity <= p.min_stock_level;
```

### Generate Replenishment Report
```sql
EXEC pkg_stock_management.generate_replenishment_report();
```

### View Audit Log
```sql
SELECT * FROM audit_log 
WHERE operation_status = 'DENIED'
ORDER BY operation_date DESC;
```

## Links to Documentation

- [Data Dictionary](documentation/data_dictionary.md)
- [Architecture Documentation](documentation/architecture.md)
- [Design Decisions](documentation/design_decisions.md)
- [BI Requirements](business_intelligence/bi_requirements.md)
- [Dashboard Specifications](business_intelligence/dashboards.md)
- [KPI Definitions](business_intelligence/kpi_definitions.md)

## Screenshots

Screenshots are available in the `screenshots/` directory:
- Database objects structure
- Test execution results
- OEM monitoring views

## Technologies Used

- **Database:** Oracle Database (Pluggable Database)
- **Language:** PL/SQL
- **Tools:** SQL Developer, Oracle SQL*Plus

## Compliance

This project implements:
- ✅ Weekday/Holiday operation restrictions
- ✅ Comprehensive audit logging
- ✅ Data integrity constraints
- ✅ Business rule enforcement
- ✅ Error handling and exception management

## Contact

For questions or issues, please contact:
- **Student:** ISHEMA MANZI Bernard
- **Student ID:** 28962
- **Email:** ishemabernardmanzi@gmail.com

---

**Note:** This project serves as the FINAL EXAM for Database Development with PL/SQL (INSY 8311) at AUCA.



