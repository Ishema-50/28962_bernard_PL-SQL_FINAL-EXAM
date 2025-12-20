-- =====================================================
-- Table Creation Script
-- Project: Intelligent Stock Optimization and Auto Replenishment System
-- Student: ISHEMA MANZI Bernard (ID: 28962, Group D)
-- =====================================================

-- =====================================================
-- Database Connection (examples)
-- Provided connection string: ISHEMABERNARDMANZ_SCHEMA_HOJG2/NPHVxR3NES5BU4BZY93YXFD29YC!3R@//db.freesql.com:1521/23ai_34ui2
-- Use one of the examples below to connect to the Oracle instance.
-- SQL*Plus:
--   CONNECT ISHEMABERNARDMANZ_SCHEMA_HOJG2/NPHVxR3NES5BU4BZY93YXFD29YC!3R@//db.freesql.com:1521/23ai_34ui2
-- SQLcl:
--   sql ISHEMABERNARDMANZ_SCHEMA_HOJG2/NPHVxR3NES5BU4BZY93YXFD29YC!3R@//db.freesql.com:1521/23ai_34ui2
-- or
--   sql -L ISHEMABERNARDMANZ_SCHEMA_HOJG2/NPHVxR3NES5BU4BZY93YXFD29YC!3R@//db.freesql.com:1521/23ai_34ui2
-- Oracle SQL Developer (New Connection):
--   Username: ISHEMABERNARDMANZ_SCHEMA_HOJG2
--   Password: NPHVxR3NES5BU4BZY93YXFD29YC!3R
--   Hostname: db.freesql.com
--   Port: 1521
--   Service name: 23ai_34ui2
-- NOTE: Keep credentials secure. Do not commit passwords to public repos.


-- Connect as bernard user
-- CONNECT bernard/bernard@d_28962_bernard_stockOptimization_db

-- Drop tables in reverse dependency order (if they exist)
BEGIN
   FOR rec IN (SELECT table_name FROM user_tables ORDER BY table_name DESC) LOOP
      EXECUTE IMMEDIATE 'DROP TABLE ' || rec.table_name || ' CASCADE CONSTRAINTS';
   END LOOP;
END;
/

-- =====================================================
-- 1. SUPPLIERS TABLE
-- =====================================================
CREATE TABLE suppliers (
    supplier_id NUMBER(10) CONSTRAINT pk_suppliers PRIMARY KEY,
    supplier_name VARCHAR2(100) CONSTRAINT nn_supplier_name NOT NULL,
    contact_person VARCHAR2(100),
    email VARCHAR2(100) CONSTRAINT uq_supplier_email UNIQUE,
    phone VARCHAR2(20),
    address VARCHAR2(200),
    city VARCHAR2(50),
    country VARCHAR2(50) DEFAULT 'Rwanda',
    registration_date DATE DEFAULT SYSDATE,
    status VARCHAR2(20) DEFAULT 'ACTIVE' CONSTRAINT chk_supplier_status CHECK (status IN ('ACTIVE', 'INACTIVE', 'SUSPENDED')),
    credit_limit NUMBER(12,2) DEFAULT 0,
    payment_terms NUMBER(3) DEFAULT 30,
    CONSTRAINT chk_credit_limit CHECK (credit_limit >= 0)
) TABLESPACE stock_data;

CREATE INDEX idx_suppliers_status ON suppliers(status) TABLESPACE stock_index;
CREATE INDEX idx_suppliers_city ON suppliers(city) TABLESPACE stock_index;

-- =====================================================
-- 2. PRODUCTS TABLE
-- =====================================================
CREATE TABLE products (
    product_id NUMBER(10) CONSTRAINT pk_products PRIMARY KEY,
    product_code VARCHAR2(50) CONSTRAINT nn_product_code NOT NULL CONSTRAINT uq_product_code UNIQUE,
    product_name VARCHAR2(200) CONSTRAINT nn_product_name NOT NULL,
    category VARCHAR2(50),
    description VARCHAR2(500),
    unit_price NUMBER(10,2) CONSTRAINT nn_unit_price NOT NULL CONSTRAINT chk_unit_price CHECK (unit_price > 0),
    cost_price NUMBER(10,2) CONSTRAINT chk_cost_price CHECK (cost_price >= 0),
    supplier_id NUMBER(10) CONSTRAINT nn_supplier_id NOT NULL,
    min_stock_level NUMBER(10) DEFAULT 10 CONSTRAINT chk_min_stock CHECK (min_stock_level >= 0),
    max_stock_level NUMBER(10) DEFAULT 1000 CONSTRAINT chk_max_stock CHECK (max_stock_level > min_stock_level),
    reorder_point NUMBER(10) DEFAULT 20 CONSTRAINT chk_reorder_point CHECK (reorder_point >= 0),
    unit_of_measure VARCHAR2(20) DEFAULT 'UNIT',
    status VARCHAR2(20) DEFAULT 'ACTIVE' CONSTRAINT chk_product_status CHECK (status IN ('ACTIVE', 'DISCONTINUED', 'OUT_OF_STOCK')),
    created_date DATE DEFAULT SYSDATE,
    last_updated DATE,
    CONSTRAINT fk_products_supplier FOREIGN KEY (supplier_id) REFERENCES suppliers(supplier_id) ON DELETE CASCADE
) TABLESPACE stock_data;

CREATE INDEX idx_products_supplier ON products(supplier_id) TABLESPACE stock_index;
CREATE INDEX idx_products_category ON products(category) TABLESPACE stock_index;
CREATE INDEX idx_products_status ON products(status) TABLESPACE stock_index;

-- =====================================================
-- 3. WAREHOUSES TABLE
-- =====================================================
CREATE TABLE warehouses (
    warehouse_id NUMBER(10) CONSTRAINT pk_warehouses PRIMARY KEY,
    warehouse_code VARCHAR2(20) CONSTRAINT nn_warehouse_code NOT NULL CONSTRAINT uq_warehouse_code UNIQUE,
    warehouse_name VARCHAR2(100) CONSTRAINT nn_warehouse_name NOT NULL,
    location VARCHAR2(200),
    city VARCHAR2(50),
    capacity NUMBER(10) CONSTRAINT chk_capacity CHECK (capacity > 0),
    manager_name VARCHAR2(100),
    phone VARCHAR2(20),
    status VARCHAR2(20) DEFAULT 'ACTIVE' CONSTRAINT chk_warehouse_status CHECK (status IN ('ACTIVE', 'INACTIVE', 'MAINTENANCE')),
    created_date DATE DEFAULT SYSDATE
) TABLESPACE stock_data;

CREATE INDEX idx_warehouses_status ON warehouses(status) TABLESPACE stock_index;

-- =====================================================
-- 4. STOCK_LEVELS TABLE (Fact Table)
-- =====================================================
CREATE TABLE stock_levels (
    stock_id NUMBER(10) CONSTRAINT pk_stock_levels PRIMARY KEY,
    product_id NUMBER(10) CONSTRAINT nn_stock_product_id NOT NULL,
    warehouse_id NUMBER(10) CONSTRAINT nn_stock_warehouse_id NOT NULL,
    current_quantity NUMBER(10) DEFAULT 0 CONSTRAINT chk_current_quantity CHECK (current_quantity >= 0),
    reserved_quantity NUMBER(10) DEFAULT 0 CONSTRAINT chk_reserved_quantity CHECK (reserved_quantity >= 0),
    available_quantity NUMBER(10) GENERATED ALWAYS AS (current_quantity - reserved_quantity) VIRTUAL,
    last_restocked_date DATE,
    last_updated DATE DEFAULT SYSDATE,
    CONSTRAINT fk_stock_products FOREIGN KEY (product_id) REFERENCES products(product_id) ON DELETE CASCADE,
    CONSTRAINT fk_stock_warehouses FOREIGN KEY (warehouse_id) REFERENCES warehouses(warehouse_id) ON DELETE CASCADE,
    CONSTRAINT uq_stock_product_warehouse UNIQUE (product_id, warehouse_id)
) TABLESPACE stock_data;

CREATE INDEX idx_stock_levels_product ON stock_levels(product_id) TABLESPACE stock_index;
CREATE INDEX idx_stock_levels_warehouse ON stock_levels(warehouse_id) TABLESPACE stock_index;
CREATE INDEX idx_stock_levels_updated ON stock_levels(last_updated) TABLESPACE stock_index;

-- =====================================================
-- 5. SALES TABLE
-- =====================================================
CREATE TABLE sales (
    sale_id NUMBER(10) CONSTRAINT pk_sales PRIMARY KEY,
    sale_date DATE DEFAULT SYSDATE CONSTRAINT nn_sale_date NOT NULL,
    product_id NUMBER(10) CONSTRAINT nn_sale_product_id NOT NULL,
    warehouse_id NUMBER(10) CONSTRAINT nn_sale_warehouse_id NOT NULL,
    quantity_sold NUMBER(10) CONSTRAINT nn_quantity_sold NOT NULL CONSTRAINT chk_quantity_sold CHECK (quantity_sold > 0),
    unit_price NUMBER(10,2) CONSTRAINT nn_sale_unit_price NOT NULL CONSTRAINT chk_sale_unit_price CHECK (unit_price > 0),
    total_amount NUMBER(12,2) GENERATED ALWAYS AS (quantity_sold * unit_price) VIRTUAL,
    customer_name VARCHAR2(100),
    payment_method VARCHAR2(50),
    sale_status VARCHAR2(20) DEFAULT 'COMPLETED' CONSTRAINT chk_sale_status CHECK (sale_status IN ('COMPLETED', 'PENDING', 'CANCELLED', 'REFUNDED')),
    CONSTRAINT fk_sales_products FOREIGN KEY (product_id) REFERENCES products(product_id) ON DELETE CASCADE,
    CONSTRAINT fk_sales_warehouses FOREIGN KEY (warehouse_id) REFERENCES warehouses(warehouse_id) ON DELETE CASCADE
) TABLESPACE stock_data;

CREATE INDEX idx_sales_date ON sales(sale_date) TABLESPACE stock_index;
CREATE INDEX idx_sales_product ON sales(product_id) TABLESPACE stock_index;
CREATE INDEX idx_sales_warehouse ON sales(warehouse_id) TABLESPACE stock_index;

-- =====================================================
-- 6. RESTOCK_ALERTS TABLE (Notifications)
-- =====================================================
CREATE TABLE restock_alerts (
    alert_id NUMBER(10) CONSTRAINT pk_restock_alerts PRIMARY KEY,
    product_id NUMBER(10) CONSTRAINT nn_alert_product_id NOT NULL,
    warehouse_id NUMBER(10) CONSTRAINT nn_alert_warehouse_id NOT NULL,
    current_quantity NUMBER(10) CONSTRAINT nn_current_quantity NOT NULL,
    min_stock_level NUMBER(10) CONSTRAINT nn_min_stock_level NOT NULL,
    alert_type VARCHAR2(50) DEFAULT 'LOW_STOCK' CONSTRAINT chk_alert_type CHECK (alert_type IN ('LOW_STOCK', 'OUT_OF_STOCK', 'REORDER_POINT', 'CRITICAL')),
    alert_date DATE DEFAULT SYSDATE CONSTRAINT nn_alert_date NOT NULL,
    status VARCHAR2(20) DEFAULT 'PENDING' CONSTRAINT chk_alert_status CHECK (status IN ('PENDING', 'ACKNOWLEDGED', 'PROCESSED', 'RESOLVED')),
    resolved_date DATE,
    resolved_by VARCHAR2(100),
    notes VARCHAR2(500),
    CONSTRAINT fk_alerts_products FOREIGN KEY (product_id) REFERENCES products(product_id) ON DELETE CASCADE,
    CONSTRAINT fk_alerts_warehouses FOREIGN KEY (warehouse_id) REFERENCES warehouses(warehouse_id) ON DELETE CASCADE
) TABLESPACE stock_data;

CREATE INDEX idx_alerts_product ON restock_alerts(product_id) TABLESPACE stock_index;
CREATE INDEX idx_alerts_status ON restock_alerts(status) TABLESPACE stock_index;
CREATE INDEX idx_alerts_date ON restock_alerts(alert_date) TABLESPACE stock_index;

-- =====================================================
-- 7. RESTOCK_ORDERS TABLE
-- =====================================================
CREATE TABLE restock_orders (
    order_id NUMBER(10) CONSTRAINT pk_restock_orders PRIMARY KEY,
    order_number VARCHAR2(50) CONSTRAINT nn_order_number NOT NULL CONSTRAINT uq_order_number UNIQUE,
    supplier_id NUMBER(10) CONSTRAINT nn_order_supplier_id NOT NULL,
    product_id NUMBER(10) CONSTRAINT nn_order_product_id NOT NULL,
    warehouse_id NUMBER(10) CONSTRAINT nn_order_warehouse_id NOT NULL,
    quantity_ordered NUMBER(10) CONSTRAINT nn_quantity_ordered NOT NULL CONSTRAINT chk_quantity_ordered CHECK (quantity_ordered > 0),
    unit_cost NUMBER(10,2) CONSTRAINT nn_unit_cost NOT NULL CONSTRAINT chk_unit_cost CHECK (unit_cost > 0),
    total_cost NUMBER(12,2) GENERATED ALWAYS AS (quantity_ordered * unit_cost) VIRTUAL,
    order_date DATE DEFAULT SYSDATE CONSTRAINT nn_order_date NOT NULL,
    expected_delivery_date DATE,
    received_date DATE,
    order_status VARCHAR2(20) DEFAULT 'PENDING' CONSTRAINT chk_order_status CHECK (order_status IN ('PENDING', 'CONFIRMED', 'IN_TRANSIT', 'DELIVERED', 'CANCELLED')),
    created_by VARCHAR2(100),
    notes VARCHAR2(500),
    CONSTRAINT fk_orders_suppliers FOREIGN KEY (supplier_id) REFERENCES suppliers(supplier_id) ON DELETE CASCADE,
    CONSTRAINT fk_orders_products FOREIGN KEY (product_id) REFERENCES products(product_id) ON DELETE CASCADE,
    CONSTRAINT fk_orders_warehouses FOREIGN KEY (warehouse_id) REFERENCES warehouses(warehouse_id) ON DELETE CASCADE
) TABLESPACE stock_data;

CREATE INDEX idx_orders_supplier ON restock_orders(supplier_id) TABLESPACE stock_index;
CREATE INDEX idx_orders_product ON restock_orders(product_id) TABLESPACE stock_index;
CREATE INDEX idx_orders_status ON restock_orders(order_status) TABLESPACE stock_index;
CREATE INDEX idx_orders_date ON restock_orders(order_date) TABLESPACE stock_index;

-- =====================================================
-- 8. PUBLIC_HOLIDAYS TABLE (for trigger restrictions)
-- =====================================================
CREATE TABLE public_holidays (
    holiday_id NUMBER(10) CONSTRAINT pk_public_holidays PRIMARY KEY,
    holiday_date DATE CONSTRAINT nn_holiday_date NOT NULL CONSTRAINT uq_holiday_date UNIQUE,
    holiday_name VARCHAR2(100) CONSTRAINT nn_holiday_name NOT NULL,
    country VARCHAR2(50) DEFAULT 'Rwanda',
    is_recurring CHAR(1) DEFAULT 'N' CONSTRAINT chk_is_recurring CHECK (is_recurring IN ('Y', 'N')),
    created_date DATE DEFAULT SYSDATE
) TABLESPACE stock_data;

CREATE INDEX idx_holidays_date ON public_holidays(holiday_date) TABLESPACE stock_index;

-- =====================================================
-- 9. AUDIT_LOG TABLE (for tracking all DML operations)
-- =====================================================
CREATE TABLE audit_log (
    audit_id NUMBER(10) CONSTRAINT pk_audit_log PRIMARY KEY,
    table_name VARCHAR2(50) CONSTRAINT nn_table_name NOT NULL,
    operation_type VARCHAR2(10) CONSTRAINT nn_operation_type NOT NULL CONSTRAINT chk_operation_type CHECK (operation_type IN ('INSERT', 'UPDATE', 'DELETE')),
    record_id VARCHAR2(50),
    old_values CLOB,
    new_values CLOB,
    user_name VARCHAR2(100) DEFAULT USER,
    operation_date DATE DEFAULT SYSDATE CONSTRAINT nn_operation_date NOT NULL,
    operation_status VARCHAR2(20) DEFAULT 'SUCCESS' CONSTRAINT chk_operation_status CHECK (operation_status IN ('SUCCESS', 'DENIED', 'ERROR')),
    error_message VARCHAR2(500),
    ip_address VARCHAR2(50),
    session_id VARCHAR2(100)
) TABLESPACE stock_data;

CREATE INDEX idx_audit_table ON audit_log(table_name) TABLESPACE stock_index;
CREATE INDEX idx_audit_date ON audit_log(operation_date) TABLESPACE stock_index;
CREATE INDEX idx_audit_status ON audit_log(operation_status) TABLESPACE stock_index;
CREATE INDEX idx_audit_user ON audit_log(user_name) TABLESPACE stock_index;

-- =====================================================
-- 10. SEQUENCES for Primary Keys
-- =====================================================
CREATE SEQUENCE seq_suppliers START WITH 1 INCREMENT BY 1 NOCACHE;
CREATE SEQUENCE seq_products START WITH 1 INCREMENT BY 1 NOCACHE;
CREATE SEQUENCE seq_warehouses START WITH 1 INCREMENT BY 1 NOCACHE;
CREATE SEQUENCE seq_stock_levels START WITH 1 INCREMENT BY 1 NOCACHE;
CREATE SEQUENCE seq_sales START WITH 1 INCREMENT BY 1 NOCACHE;
CREATE SEQUENCE seq_restock_alerts START WITH 1 INCREMENT BY 1 NOCACHE;
CREATE SEQUENCE seq_restock_orders START WITH 1 INCREMENT BY 1 NOCACHE;
CREATE SEQUENCE seq_public_holidays START WITH 1 INCREMENT BY 1 NOCACHE;
CREATE SEQUENCE seq_audit_log START WITH 1 INCREMENT BY 1 NOCACHE;

-- =====================================================
-- Verification Queries
-- =====================================================
-- Check all tables created
SELECT table_name, num_rows 
FROM user_tables 
ORDER BY table_name;

-- Check all constraints
SELECT constraint_name, constraint_type, table_name 
FROM user_constraints 
ORDER BY table_name, constraint_type;

-- Check all indexes
SELECT index_name, table_name, uniqueness 
FROM user_indexes 
WHERE table_name NOT LIKE 'SYS%'
ORDER BY table_name, index_name;

-- =====================================================
-- End of Table Creation Script
-- =====================================================



