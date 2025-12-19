# System Architecture

## Intelligent Stock Optimization and Auto Replenishment System

**Student:** ISHEMA MANZI Bernard (ID: 28962, Group D)  
**Date:** December 2025

---

## 1. Architecture Overview

The system is built on Oracle Database using PL/SQL for business logic implementation. It follows a three-tier architecture:

1. **Data Layer:** Oracle Pluggable Database (PDB) with normalized tables
2. **Business Logic Layer:** PL/SQL procedures, functions, packages, and triggers
3. **Presentation Layer:** SQL queries and reports (can be extended with BI tools)

---

## 2. Database Architecture

### 2.1 Database Structure

```
d_28962_bernard_stockOptimization_db (PDB)
├── Tablespaces
│   ├── stock_data (100M, autoextend to 500M)
│   ├── stock_index (50M, autoextend to 250M)
│   └── stock_temp (50M, autoextend to 200M)
├── User: bernard (DBA privileges)
└── Archive Logging: Enabled
```

### 2.2 Table Relationships

```
SUPPLIERS (1) ────< (M) PRODUCTS
                         │
                         │ (M)
                         │
                         ▼
                    STOCK_LEVELS
                         │
                         │ (M)
                         │
                         ▼
                    SALES
                         │
                         │ (M)
                         │
                         ▼
                    RESTOCK_ALERTS

WAREHOUSES (1) ────< (M) STOCK_LEVELS
                         │
                         │ (M)
                         │
                         ▼
                    SALES
                         │
                         │ (M)
                         │
                         ▼
                    RESTOCK_ALERTS
                         │
                         │ (M)
                         │
                         ▼
                    RESTOCK_ORDERS

SUPPLIERS (1) ────< (M) RESTOCK_ORDERS
PRODUCTS (1) ────< (M) RESTOCK_ORDERS
```

---

## 3. PL/SQL Architecture

### 3.1 Procedures (5 Total)

1. **check_stock_levels_and_alert**
   - Purpose: Check stock levels and generate alerts
   - Parameters: warehouse_id (optional), product_id (optional)
   - Logic: Cursor-based scanning, alert generation

2. **process_sale**
   - Purpose: Process sales and update stock
   - Parameters: product_id, warehouse_id, quantity, price, customer, payment
   - Output: sale_id, status, message
   - Logic: Stock validation, sale insertion, stock update, alert check

3. **create_restock_order**
   - Purpose: Create purchase orders
   - Parameters: supplier_id, product_id, warehouse_id, quantity, cost
   - Output: order_id, order_number, status, message
   - Logic: Validation, order creation, alert update

4. **receive_restock_order**
   - Purpose: Receive delivered orders
   - Parameters: order_id, received_by
   - Output: status, message
   - Logic: Order update, stock replenishment, alert resolution

5. **update_product_price**
   - Purpose: Update product pricing
   - Parameters: product_id, new_price, update_type, updated_by
   - Output: status, message
   - Logic: Validation, price update

### 3.2 Functions (5 Total)

1. **calculate_total_stock_value**
   - Purpose: Calculate total inventory value
   - Parameters: warehouse_id (optional)
   - Returns: NUMBER (total value)

2. **get_sales_forecast**
   - Purpose: Forecast future sales
   - Parameters: product_id, days_ahead
   - Returns: NUMBER (forecasted quantity)

3. **is_restock_needed**
   - Purpose: Determine if restock is needed
   - Parameters: product_id, warehouse_id
   - Returns: VARCHAR2 (CRITICAL, URGENT, NEEDED, OK, ERROR)

4. **calculate_profit_margin**
   - Purpose: Calculate profit margin percentage
   - Parameters: product_id, start_date, end_date
   - Returns: NUMBER (margin percentage)

5. **get_supplier_performance_score**
   - Purpose: Calculate supplier performance
   - Parameters: supplier_id
   - Returns: NUMBER (score 0-100)

### 3.3 Packages (2 Total)

#### Package 1: pkg_stock_management
- **Procedures:**
  - check_all_stock_levels
  - generate_replenishment_report
  - optimize_stock_levels
- **Functions:**
  - get_stock_turnover_rate
  - calculate_optimal_stock
- **Constants:**
  - DEFAULT_SAFETY_STOCK = 1.5
  - MIN_TURNOVER_RATE = 0.1

#### Package 2: pkg_analytics
- **Procedures:**
  - generate_sales_ranking_report
  - generate_stock_movement_report
  - generate_product_performance_report
- **Functions:**
  - get_top_products (returns ref cursor)
  - get_sales_trend (returns ref cursor)

### 3.4 Triggers (5 Total)

1. **trg_stock_levels_restrict** (Compound Trigger)
   - Type: BEFORE/AFTER EACH ROW
   - Purpose: Enforce weekday/holiday restrictions, audit logging
   - Tables: stock_levels

2. **trg_sales_restrict** (Simple Trigger)
   - Type: BEFORE EACH ROW
   - Purpose: Enforce weekday/holiday restrictions, audit logging
   - Tables: sales

3. **trg_restock_orders_restrict** (Simple Trigger)
   - Type: BEFORE EACH ROW
   - Purpose: Enforce weekday/holiday restrictions, audit logging
   - Tables: restock_orders

4. **trg_products_restrict** (Simple Trigger)
   - Type: BEFORE EACH ROW (UPDATE/DELETE only)
   - Purpose: Enforce weekday/holiday restrictions, audit logging
   - Tables: products

5. **trg_auto_restock_alert** (Simple Trigger)
   - Type: AFTER EACH ROW
   - Purpose: Auto-generate alerts when stock falls below minimum
   - Tables: stock_levels

---

## 4. Business Rules Architecture

### 4.1 Weekday/Holiday Restriction Logic

```
Operation Request
    │
    ▼
Is Weekday? ────YES───> DENY + Log Audit
    │ NO
    ▼
Is Holiday? ────YES───> DENY + Log Audit
    │ NO
    ▼
ALLOW + Log Audit
```

**Implementation:**
- `is_weekday()` function checks day of week (Monday-Friday = weekday)
- `is_public_holiday()` function checks public_holidays table
- `is_operation_restricted()` combines both checks
- Triggers enforce restrictions at row level

### 4.2 Alert Generation Logic

```
Stock Update
    │
    ▼
Current Qty <= Min Stock?
    │ YES
    ▼
Determine Alert Type:
    - 0 qty → OUT_OF_STOCK
    - <= 30% min → CRITICAL
    - <= reorder point → REORDER_POINT
    - else → LOW_STOCK
    │
    ▼
Check Existing Alert
    │
    ▼
Create Alert (if not exists)
```

### 4.3 Sales Processing Logic

```
Sale Request
    │
    ▼
Validate Stock Availability
    │
    ▼
Check Weekday/Holiday Restriction
    │
    ▼
Insert Sale Record
    │
    ▼
Update Stock Levels
    │
    ▼
Check if Alert Needed
    │
    ▼
Generate Alert (if needed)
```

---

## 5. Audit Architecture

### 5.1 Audit Logging Flow

```
DML Operation
    │
    ▼
Trigger Fired
    │
    ▼
Check Restrictions
    │
    ├─── DENIED ───> Log with status='DENIED'
    │                Include error message
    │
    └─── ALLOWED ───> Execute Operation
                      │
                      ▼
                      Log with status='SUCCESS'
                      Include old/new values
```

### 5.2 Audit Log Structure

- **Before Operation:** Log attempt with old values
- **After Operation:** Log result with new values
- **Error Handling:** Log errors with error_message
- **Metadata:** user_name, operation_date, session_id

---

## 6. Data Flow Architecture

### 6.1 Stock Monitoring Flow

```
Stock Level Change
    │
    ▼
Trigger: trg_auto_restock_alert
    │
    ▼
Check Threshold
    │
    ▼
Generate Alert
    │
    ▼
Restock Alert Table
    │
    ▼
Manual Review / Auto-Process
    │
    ▼
Create Restock Order
    │
    ▼
Order Delivery
    │
    ▼
Receive Order
    │
    ▼
Update Stock Levels
```

### 6.2 Sales Processing Flow

```
Sale Transaction
    │
    ▼
Procedure: process_sale
    │
    ├─── Validate Stock
    ├─── Check Restrictions
    ├─── Insert Sale
    ├─── Update Stock
    └─── Check Alerts
    │
    ▼
Sales Table + Stock Updated
```

---

## 7. Security Architecture

### 7.1 Access Control

- **Database User:** bernard (DBA privileges)
- **Tablespace Quotas:** Unlimited
- **Object Privileges:** Full access to all objects

### 7.2 Operation Restrictions

- **Weekday Blocking:** Monday-Friday operations blocked
- **Holiday Blocking:** Public holidays blocked
- **Audit Trail:** All operations logged
- **Error Handling:** Comprehensive exception handling

---

## 8. Performance Considerations

### 8.1 Indexing Strategy

- Primary keys automatically indexed
- Foreign keys indexed for join performance
- Frequently queried columns indexed (status, dates)
- Composite indexes for unique constraints

### 8.2 Query Optimization

- Window functions for analytical queries
- Bulk operations in cursors
- Virtual columns for calculated values
- Partitioning-ready design (for future scaling)

### 8.3 Cursor Usage

- Explicit cursors for multi-row processing
- Bulk operations for performance
- Ref cursors for package functions

---

## 9. Scalability Considerations

### 9.1 Current Design

- Supports multiple warehouses
- Supports multiple suppliers
- Handles 150+ products
- Processes 500+ sales records

### 9.2 Future Enhancements

- Table partitioning for large tables
- Materialized views for reporting
- Advanced indexing strategies
- Connection pooling
- Read replicas for reporting

---

## 10. Integration Points

### 10.1 External Systems (Future)

- **ERP Integration:** REST APIs for order processing
- **BI Tools:** ODBC/JDBC connections
- **Mobile Apps:** RESTful web services
- **Email Notifications:** SMTP integration for alerts

### 10.2 Data Export

- CSV export capabilities
- JSON format for APIs
- XML for data exchange
- PDF reports generation

---

**End of Architecture Documentation**



