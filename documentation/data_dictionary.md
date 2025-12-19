# Data Dictionary

## Intelligent Stock Optimization and Auto Replenishment System

**Student:** ISHEMA MANZI Bernard (ID: 28962, Group D)  
**Date:** December 2025

---

## Table: SUPPLIERS

| Column | Type | Constraints | Purpose |
|--------|------|-------------|---------|
| supplier_id | NUMBER(10) | PK, NOT NULL | Unique identifier for supplier |
| supplier_name | VARCHAR2(100) | NOT NULL | Name of the supplier company |
| contact_person | VARCHAR2(100) | NULL | Primary contact person name |
| email | VARCHAR2(100) | UNIQUE | Supplier email address |
| phone | VARCHAR2(20) | NULL | Contact phone number |
| address | VARCHAR2(200) | NULL | Physical address |
| city | VARCHAR2(50) | NULL | City location |
| country | VARCHAR2(50) | DEFAULT 'Rwanda' | Country (default: Rwanda) |
| registration_date | DATE | DEFAULT SYSDATE | Date supplier was registered |
| status | VARCHAR2(20) | DEFAULT 'ACTIVE', CHECK | Status: ACTIVE, INACTIVE, SUSPENDED |
| credit_limit | NUMBER(12,2) | DEFAULT 0, CHECK >= 0 | Maximum credit allowed |
| payment_terms | NUMBER(3) | DEFAULT 30 | Payment terms in days |

**Indexes:**
- idx_suppliers_status (status)
- idx_suppliers_city (city)

---

## Table: PRODUCTS

| Column | Type | Constraints | Purpose |
|--------|------|-------------|---------|
| product_id | NUMBER(10) | PK, NOT NULL | Unique identifier for product |
| product_code | VARCHAR2(50) | NOT NULL, UNIQUE | Product SKU/barcode |
| product_name | VARCHAR2(200) | NOT NULL | Product name |
| category | VARCHAR2(50) | NULL | Product category |
| description | VARCHAR2(500) | NULL | Product description |
| unit_price | NUMBER(10,2) | NOT NULL, CHECK > 0 | Selling price per unit |
| cost_price | NUMBER(10,2) | CHECK >= 0 | Cost price per unit |
| supplier_id | NUMBER(10) | FK, NOT NULL | Reference to suppliers table |
| min_stock_level | NUMBER(10) | DEFAULT 10, CHECK >= 0 | Minimum stock threshold |
| max_stock_level | NUMBER(10) | DEFAULT 1000, CHECK | Maximum stock capacity |
| reorder_point | NUMBER(10) | DEFAULT 20, CHECK >= 0 | Reorder trigger point |
| unit_of_measure | VARCHAR2(20) | DEFAULT 'UNIT' | Unit of measurement |
| status | VARCHAR2(20) | DEFAULT 'ACTIVE', CHECK | Status: ACTIVE, DISCONTINUED, OUT_OF_STOCK |
| created_date | DATE | DEFAULT SYSDATE | Product creation date |
| last_updated | DATE | NULL | Last update timestamp |

**Foreign Keys:**
- supplier_id → suppliers(supplier_id) ON DELETE CASCADE

**Indexes:**
- idx_products_supplier (supplier_id)
- idx_products_category (category)
- idx_products_status (status)

---

## Table: WAREHOUSES

| Column | Type | Constraints | Purpose |
|--------|------|-------------|---------|
| warehouse_id | NUMBER(10) | PK, NOT NULL | Unique identifier for warehouse |
| warehouse_code | VARCHAR2(20) | NOT NULL, UNIQUE | Warehouse code |
| warehouse_name | VARCHAR2(100) | NOT NULL | Warehouse name |
| location | VARCHAR2(200) | NULL | Physical location address |
| city | VARCHAR2(50) | NULL | City location |
| capacity | NUMBER(10) | CHECK > 0 | Warehouse capacity |
| manager_name | VARCHAR2(100) | NULL | Warehouse manager name |
| phone | VARCHAR2(20) | NULL | Contact phone |
| status | VARCHAR2(20) | DEFAULT 'ACTIVE', CHECK | Status: ACTIVE, INACTIVE, MAINTENANCE |
| created_date | DATE | DEFAULT SYSDATE | Warehouse creation date |

**Indexes:**
- idx_warehouses_status (status)

---

## Table: STOCK_LEVELS

| Column | Type | Constraints | Purpose |
|--------|------|-------------|---------|
| stock_id | NUMBER(10) | PK, NOT NULL | Unique identifier for stock record |
| product_id | NUMBER(10) | FK, NOT NULL | Reference to products table |
| warehouse_id | NUMBER(10) | FK, NOT NULL | Reference to warehouses table |
| current_quantity | NUMBER(10) | DEFAULT 0, CHECK >= 0 | Current stock quantity |
| reserved_quantity | NUMBER(10) | DEFAULT 0, CHECK >= 0 | Reserved/allocated quantity |
| available_quantity | NUMBER(10) | GENERATED (VIRTUAL) | Calculated: current - reserved |
| last_restocked_date | DATE | NULL | Last restock date |
| last_updated | DATE | DEFAULT SYSDATE | Last update timestamp |

**Foreign Keys:**
- product_id → products(product_id) ON DELETE CASCADE
- warehouse_id → warehouses(warehouse_id) ON DELETE CASCADE

**Unique Constraint:**
- (product_id, warehouse_id) - One stock record per product per warehouse

**Indexes:**
- idx_stock_levels_product (product_id)
- idx_stock_levels_warehouse (warehouse_id)
- idx_stock_levels_updated (last_updated)

---

## Table: SALES

| Column | Type | Constraints | Purpose |
|--------|------|-------------|---------|
| sale_id | NUMBER(10) | PK, NOT NULL | Unique identifier for sale |
| sale_date | DATE | DEFAULT SYSDATE, NOT NULL | Sale transaction date |
| product_id | NUMBER(10) | FK, NOT NULL | Reference to products table |
| warehouse_id | NUMBER(10) | FK, NOT NULL | Reference to warehouses table |
| quantity_sold | NUMBER(10) | NOT NULL, CHECK > 0 | Quantity sold |
| unit_price | NUMBER(10,2) | NOT NULL, CHECK > 0 | Price per unit at sale |
| total_amount | NUMBER(12,2) | GENERATED (VIRTUAL) | Calculated: quantity * unit_price |
| customer_name | VARCHAR2(100) | NULL | Customer name |
| payment_method | VARCHAR2(50) | NULL | Payment method used |
| sale_status | VARCHAR2(20) | DEFAULT 'COMPLETED', CHECK | Status: COMPLETED, PENDING, CANCELLED, REFUNDED |

**Foreign Keys:**
- product_id → products(product_id) ON DELETE CASCADE
- warehouse_id → warehouses(warehouse_id) ON DELETE CASCADE

**Indexes:**
- idx_sales_date (sale_date)
- idx_sales_product (product_id)
- idx_sales_warehouse (warehouse_id)

---

## Table: RESTOCK_ALERTS

| Column | Type | Constraints | Purpose |
|--------|------|-------------|---------|
| alert_id | NUMBER(10) | PK, NOT NULL | Unique identifier for alert |
| product_id | NUMBER(10) | FK, NOT NULL | Reference to products table |
| warehouse_id | NUMBER(10) | FK, NOT NULL | Reference to warehouses table |
| current_quantity | NUMBER(10) | NOT NULL | Stock quantity when alert generated |
| min_stock_level | NUMBER(10) | NOT NULL | Minimum threshold that triggered alert |
| alert_type | VARCHAR2(50) | DEFAULT 'LOW_STOCK', CHECK | Type: LOW_STOCK, OUT_OF_STOCK, REORDER_POINT, CRITICAL |
| alert_date | DATE | DEFAULT SYSDATE, NOT NULL | Alert generation date |
| status | VARCHAR2(20) | DEFAULT 'PENDING', CHECK | Status: PENDING, ACKNOWLEDGED, PROCESSED, RESOLVED |
| resolved_date | DATE | NULL | Date alert was resolved |
| resolved_by | VARCHAR2(100) | NULL | User who resolved the alert |
| notes | VARCHAR2(500) | NULL | Additional notes |

**Foreign Keys:**
- product_id → products(product_id) ON DELETE CASCADE
- warehouse_id → warehouses(warehouse_id) ON DELETE CASCADE

**Indexes:**
- idx_alerts_product (product_id)
- idx_alerts_status (status)
- idx_alerts_date (alert_date)

---

## Table: RESTOCK_ORDERS

| Column | Type | Constraints | Purpose |
|--------|------|-------------|---------|
| order_id | NUMBER(10) | PK, NOT NULL | Unique identifier for order |
| order_number | VARCHAR2(50) | NOT NULL, UNIQUE | Order number/PO number |
| supplier_id | NUMBER(10) | FK, NOT NULL | Reference to suppliers table |
| product_id | NUMBER(10) | FK, NOT NULL | Reference to products table |
| warehouse_id | NUMBER(10) | FK, NOT NULL | Reference to warehouses table |
| quantity_ordered | NUMBER(10) | NOT NULL, CHECK > 0 | Quantity to be ordered |
| unit_cost | NUMBER(10,2) | NOT NULL, CHECK > 0 | Cost per unit |
| total_cost | NUMBER(12,2) | GENERATED (VIRTUAL) | Calculated: quantity * unit_cost |
| order_date | DATE | DEFAULT SYSDATE, NOT NULL | Order creation date |
| expected_delivery_date | DATE | NULL | Expected delivery date |
| received_date | DATE | NULL | Actual delivery date |
| order_status | VARCHAR2(20) | DEFAULT 'PENDING', CHECK | Status: PENDING, CONFIRMED, IN_TRANSIT, DELIVERED, CANCELLED |
| created_by | VARCHAR2(100) | NULL | User who created the order |
| notes | VARCHAR2(500) | NULL | Additional notes |

**Foreign Keys:**
- supplier_id → suppliers(supplier_id) ON DELETE CASCADE
- product_id → products(product_id) ON DELETE CASCADE
- warehouse_id → warehouses(warehouse_id) ON DELETE CASCADE

**Indexes:**
- idx_orders_supplier (supplier_id)
- idx_orders_product (product_id)
- idx_orders_status (order_status)
- idx_orders_date (order_date)

---

## Table: PUBLIC_HOLIDAYS

| Column | Type | Constraints | Purpose |
|--------|------|-------------|---------|
| holiday_id | NUMBER(10) | PK, NOT NULL | Unique identifier for holiday |
| holiday_date | DATE | NOT NULL, UNIQUE | Holiday date |
| holiday_name | VARCHAR2(100) | NOT NULL | Name of the holiday |
| country | VARCHAR2(50) | DEFAULT 'Rwanda' | Country |
| is_recurring | CHAR(1) | DEFAULT 'N', CHECK | Recurring: Y or N |
| created_date | DATE | DEFAULT SYSDATE | Record creation date |

**Indexes:**
- idx_holidays_date (holiday_date)

---

## Table: AUDIT_LOG

| Column | Type | Constraints | Purpose |
|--------|------|-------------|---------|
| audit_id | NUMBER(10) | PK, NOT NULL | Unique identifier for audit record |
| table_name | VARCHAR2(50) | NOT NULL | Name of table being audited |
| operation_type | VARCHAR2(10) | NOT NULL, CHECK | Operation: INSERT, UPDATE, DELETE |
| record_id | VARCHAR2(50) | NULL | ID of affected record |
| old_values | CLOB | NULL | JSON of old values (for UPDATE/DELETE) |
| new_values | CLOB | NULL | JSON of new values (for INSERT/UPDATE) |
| user_name | VARCHAR2(100) | DEFAULT USER | User who performed operation |
| operation_date | DATE | DEFAULT SYSDATE, NOT NULL | Operation timestamp |
| operation_status | VARCHAR2(20) | DEFAULT 'SUCCESS', CHECK | Status: SUCCESS, DENIED, ERROR |
| error_message | VARCHAR2(500) | NULL | Error message if operation failed |
| ip_address | VARCHAR2(50) | NULL | IP address of user |
| session_id | VARCHAR2(100) | NULL | Database session ID |

**Indexes:**
- idx_audit_table (table_name)
- idx_audit_date (operation_date)
- idx_audit_status (operation_status)
- idx_audit_user (user_name)

---

## Sequences

| Sequence Name | Purpose | Start Value | Increment |
|--------------|---------|-------------|-----------|
| seq_suppliers | Supplier IDs | 1 | 1 |
| seq_products | Product IDs | 1 | 1 |
| seq_warehouses | Warehouse IDs | 1 | 1 |
| seq_stock_levels | Stock record IDs | 1 | 1 |
| seq_sales | Sale IDs | 1 | 1 |
| seq_restock_alerts | Alert IDs | 1 | 1 |
| seq_restock_orders | Order IDs | 1 | 1 |
| seq_public_holidays | Holiday IDs | 1 | 1 |
| seq_audit_log | Audit record IDs | 1 | 1 |

---

## Assumptions

1. **Currency:** All monetary values are in Rwandan Francs (RWF)
2. **Time Zone:** All dates/times use database server timezone
3. **Product Uniqueness:** Product codes are unique across all products
4. **Stock Tracking:** One stock record per product per warehouse
5. **Holiday Calendar:** Public holidays are pre-loaded for Rwanda
6. **Weekday Restrictions:** Operations blocked Monday-Friday (weekends allowed)
7. **Audit Logging:** All DML operations on critical tables are audited
8. **Cascade Deletes:** Deleting a supplier/product/warehouse cascades to related records
9. **Virtual Columns:** Calculated columns (total_amount, available_quantity) are virtual for data integrity
10. **Status Values:** Status fields use predefined CHECK constraints for data consistency

---

## Data Volume Estimates

- **Suppliers:** 20 records
- **Products:** 150 records
- **Warehouses:** 5 records
- **Stock Levels:** ~750 records (150 products × 5 warehouses)
- **Sales:** 500+ records
- **Restock Alerts:** Variable (generated automatically)
- **Restock Orders:** Variable (created as needed)
- **Public Holidays:** 15+ records
- **Audit Log:** Continuous growth (all operations logged)

---

**End of Data Dictionary**



