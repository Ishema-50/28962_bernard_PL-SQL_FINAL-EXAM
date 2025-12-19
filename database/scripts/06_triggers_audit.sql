-- =====================================================
-- Triggers with Weekday/Holiday Restrictions and Audit Logging
-- Project: Intelligent Stock Optimization and Auto Replenishment System
-- Student: ISHEMA MANZI Bernard (ID: 28962, Group D)
-- 
-- CRITICAL REQUIREMENT: Employees CANNOT INSERT/UPDATE/DELETE
-- on WEEKDAYS (Monday-Friday) or PUBLIC HOLIDAYS
-- =====================================================

-- =====================================================
-- FUNCTION: Check if current date is a weekday
-- =====================================================
CREATE OR REPLACE FUNCTION is_weekday(p_date IN DATE DEFAULT SYSDATE) RETURN BOOLEAN IS
    v_day_of_week NUMBER;
BEGIN
    v_day_of_week := TO_NUMBER(TO_CHAR(p_date, 'D')); -- 1=Sunday, 2=Monday, ..., 7=Saturday
    -- Return TRUE if Monday (2) through Friday (6)
    RETURN (v_day_of_week >= 2 AND v_day_of_week <= 6);
END is_weekday;
/

-- =====================================================
-- FUNCTION: Check if current date is a public holiday
-- =====================================================
CREATE OR REPLACE FUNCTION is_public_holiday(p_date IN DATE DEFAULT SYSDATE) RETURN BOOLEAN IS
    v_holiday_count NUMBER;
BEGIN
    SELECT COUNT(*)
    INTO v_holiday_count
    FROM public_holidays
    WHERE holiday_date = TRUNC(p_date);
    
    RETURN (v_holiday_count > 0);
END is_public_holiday;
/

-- =====================================================
-- FUNCTION: Check if operation is restricted
-- =====================================================
CREATE OR REPLACE FUNCTION is_operation_restricted RETURN BOOLEAN IS
BEGIN
    -- Check if it's a weekday
    IF is_weekday(SYSDATE) THEN
        RETURN TRUE;
    END IF;
    
    -- Check if it's a public holiday
    IF is_public_holiday(SYSDATE) THEN
        RETURN TRUE;
    END IF;
    
    RETURN FALSE;
END is_operation_restricted;
/

-- =====================================================
-- FUNCTION: Log audit entry
-- =====================================================
CREATE OR REPLACE FUNCTION log_audit_entry (
    p_table_name IN VARCHAR2,
    p_operation_type IN VARCHAR2,
    p_record_id IN VARCHAR2,
    p_old_values IN CLOB DEFAULT NULL,
    p_new_values IN CLOB DEFAULT NULL,
    p_operation_status IN VARCHAR2,
    p_error_message IN VARCHAR2 DEFAULT NULL
) RETURN NUMBER IS
    v_audit_id NUMBER;
BEGIN
    v_audit_id := seq_audit_log.NEXTVAL;
    
    INSERT INTO audit_log (
        audit_id, table_name, operation_type, record_id,
        old_values, new_values, user_name, operation_date,
        operation_status, error_message, session_id
    ) VALUES (
        v_audit_id, p_table_name, p_operation_type, p_record_id,
        p_old_values, p_new_values, USER, SYSDATE,
        p_operation_status, p_error_message, SYS_CONTEXT('USERENV', 'SESSIONID')
    );
    
    COMMIT;
    RETURN v_audit_id;
    
EXCEPTION
    WHEN OTHERS THEN
        RETURN -1;
END log_audit_entry;
/

-- =====================================================
-- TRIGGER 1: STOCK_LEVELS - Compound Trigger
-- =====================================================
CREATE OR REPLACE TRIGGER trg_stock_levels_restrict
FOR INSERT OR UPDATE OR DELETE ON stock_levels
COMPOUND TRIGGER

    -- Before statement level
    BEFORE STATEMENT IS
    BEGIN
        NULL; -- No action needed at statement level
    END BEFORE STATEMENT;
    
    -- Before each row
    BEFORE EACH ROW IS
        v_restricted BOOLEAN;
        v_error_msg VARCHAR2(500);
    BEGIN
        v_restricted := is_operation_restricted();
        
        IF v_restricted THEN
            IF INSERTING THEN
                v_error_msg := 'INSERT operation DENIED: Weekday/Holiday restriction. Current date: ' || TO_CHAR(SYSDATE, 'YYYY-MM-DD (Day: ') || TO_CHAR(SYSDATE, 'DY') || ')';
            ELSIF UPDATING THEN
                v_error_msg := 'UPDATE operation DENIED: Weekday/Holiday restriction. Current date: ' || TO_CHAR(SYSDATE, 'YYYY-MM-DD (Day: ') || TO_CHAR(SYSDATE, 'DY') || ')';
            ELSIF DELETING THEN
                v_error_msg := 'DELETE operation DENIED: Weekday/Holiday restriction. Current date: ' || TO_CHAR(SYSDATE, 'YYYY-MM-DD (Day: ') || TO_CHAR(SYSDATE, 'DY') || ')';
            END IF;
            
            -- Log the denied attempt
            log_audit_entry(
                'STOCK_LEVELS',
                CASE 
                    WHEN INSERTING THEN 'INSERT'
                    WHEN UPDATING THEN 'UPDATE'
                    WHEN DELETING THEN 'DELETE'
                END,
                CASE 
                    WHEN INSERTING THEN TO_CHAR(:NEW.stock_id)
                    WHEN UPDATING OR DELETING THEN TO_CHAR(:OLD.stock_id)
                END,
                CASE WHEN DELETING OR UPDATING THEN 
                    '{"stock_id":' || :OLD.stock_id || 
                    ',"product_id":' || :OLD.product_id || 
                    ',"warehouse_id":' || :OLD.warehouse_id || 
                    ',"current_quantity":' || :OLD.current_quantity || '}'
                ELSE NULL END,
                CASE WHEN INSERTING OR UPDATING THEN 
                    '{"stock_id":' || :NEW.stock_id || 
                    ',"product_id":' || :NEW.product_id || 
                    ',"warehouse_id":' || :NEW.warehouse_id || 
                    ',"current_quantity":' || :NEW.current_quantity || '}'
                ELSE NULL END,
                'DENIED',
                v_error_msg
            );
            
            RAISE_APPLICATION_ERROR(-20001, v_error_msg);
        END IF;
    END BEFORE EACH ROW;
    
    -- After each row
    AFTER EACH ROW IS
    BEGIN
        -- Log successful operations
        IF INSERTING THEN
            log_audit_entry(
                'STOCK_LEVELS',
                'INSERT',
                TO_CHAR(:NEW.stock_id),
                NULL,
                '{"stock_id":' || :NEW.stock_id || 
                ',"product_id":' || :NEW.product_id || 
                ',"warehouse_id":' || :NEW.warehouse_id || 
                ',"current_quantity":' || :NEW.current_quantity || '}',
                'SUCCESS'
            );
        ELSIF UPDATING THEN
            log_audit_entry(
                'STOCK_LEVELS',
                'UPDATE',
                TO_CHAR(:NEW.stock_id),
                '{"stock_id":' || :OLD.stock_id || 
                ',"current_quantity":' || :OLD.current_quantity || '}',
                '{"stock_id":' || :NEW.stock_id || 
                ',"current_quantity":' || :NEW.current_quantity || '}',
                'SUCCESS'
            );
        ELSIF DELETING THEN
            log_audit_entry(
                'STOCK_LEVELS',
                'DELETE',
                TO_CHAR(:OLD.stock_id),
                '{"stock_id":' || :OLD.stock_id || 
                ',"product_id":' || :OLD.product_id || 
                ',"warehouse_id":' || :OLD.warehouse_id || 
                ',"current_quantity":' || :OLD.current_quantity || '}',
                NULL,
                'SUCCESS'
            );
        END IF;
    END AFTER EACH ROW;
    
    -- After statement level
    AFTER STATEMENT IS
    BEGIN
        NULL; -- No action needed at statement level
    END AFTER STATEMENT;
    
END trg_stock_levels_restrict;
/

-- =====================================================
-- TRIGGER 2: SALES - Simple Trigger
-- =====================================================
CREATE OR REPLACE TRIGGER trg_sales_restrict
BEFORE INSERT OR UPDATE OR DELETE ON sales
FOR EACH ROW
DECLARE
    v_restricted BOOLEAN;
    v_error_msg VARCHAR2(500);
BEGIN
    v_restricted := is_operation_restricted();
    
    IF v_restricted THEN
        IF INSERTING THEN
            v_error_msg := 'INSERT operation DENIED: Weekday/Holiday restriction. Current date: ' || TO_CHAR(SYSDATE, 'YYYY-MM-DD (Day: ') || TO_CHAR(SYSDATE, 'DY') || ')';
        ELSIF UPDATING THEN
            v_error_msg := 'UPDATE operation DENIED: Weekday/Holiday restriction. Current date: ' || TO_CHAR(SYSDATE, 'YYYY-MM-DD (Day: ') || TO_CHAR(SYSDATE, 'DY') || ')';
        ELSIF DELETING THEN
            v_error_msg := 'DELETE operation DENIED: Weekday/Holiday restriction. Current date: ' || TO_CHAR(SYSDATE, 'YYYY-MM-DD (Day: ') || TO_CHAR(SYSDATE, 'DY') || ')';
        END IF;
        
        -- Log the denied attempt
        log_audit_entry(
            'SALES',
            CASE 
                WHEN INSERTING THEN 'INSERT'
                WHEN UPDATING THEN 'UPDATE'
                WHEN DELETING THEN 'DELETE'
            END,
            CASE 
                WHEN INSERTING THEN TO_CHAR(:NEW.sale_id)
                WHEN UPDATING OR DELETING THEN TO_CHAR(:OLD.sale_id)
            END,
            CASE WHEN DELETING OR UPDATING THEN 
                '{"sale_id":' || :OLD.sale_id || 
                ',"product_id":' || :OLD.product_id || 
                ',"quantity_sold":' || :OLD.quantity_sold || '}'
            ELSE NULL END,
            CASE WHEN INSERTING OR UPDATING THEN 
                '{"sale_id":' || :NEW.sale_id || 
                ',"product_id":' || :NEW.product_id || 
                ',"quantity_sold":' || :NEW.quantity_sold || '}'
            ELSE NULL END,
            'DENIED',
            v_error_msg
        );
        
        RAISE_APPLICATION_ERROR(-20002, v_error_msg);
    END IF;
    
    -- Log successful operations
    IF INSERTING THEN
        log_audit_entry(
            'SALES',
            'INSERT',
            TO_CHAR(:NEW.sale_id),
            NULL,
            '{"sale_id":' || :NEW.sale_id || 
            ',"product_id":' || :NEW.product_id || 
            ',"quantity_sold":' || :NEW.quantity_sold || '}',
            'SUCCESS'
        );
    ELSIF UPDATING THEN
        log_audit_entry(
            'SALES',
            'UPDATE',
            TO_CHAR(:NEW.sale_id),
            '{"sale_id":' || :OLD.sale_id || 
            ',"quantity_sold":' || :OLD.quantity_sold || '}',
            '{"sale_id":' || :NEW.sale_id || 
            ',"quantity_sold":' || :NEW.quantity_sold || '}',
            'SUCCESS'
        );
    ELSIF DELETING THEN
        log_audit_entry(
            'SALES',
            'DELETE',
            TO_CHAR(:OLD.sale_id),
            '{"sale_id":' || :OLD.sale_id || 
            ',"product_id":' || :OLD.product_id || 
            ',"quantity_sold":' || :OLD.quantity_sold || '}',
            NULL,
            'SUCCESS'
        );
    END IF;
END trg_sales_restrict;
/

-- =====================================================
-- TRIGGER 3: RESTOCK_ORDERS - Simple Trigger
-- =====================================================
CREATE OR REPLACE TRIGGER trg_restock_orders_restrict
BEFORE INSERT OR UPDATE OR DELETE ON restock_orders
FOR EACH ROW
DECLARE
    v_restricted BOOLEAN;
    v_error_msg VARCHAR2(500);
BEGIN
    v_restricted := is_operation_restricted();
    
    IF v_restricted THEN
        IF INSERTING THEN
            v_error_msg := 'INSERT operation DENIED: Weekday/Holiday restriction. Current date: ' || TO_CHAR(SYSDATE, 'YYYY-MM-DD (Day: ') || TO_CHAR(SYSDATE, 'DY') || ')';
        ELSIF UPDATING THEN
            v_error_msg := 'UPDATE operation DENIED: Weekday/Holiday restriction. Current date: ' || TO_CHAR(SYSDATE, 'YYYY-MM-DD (Day: ') || TO_CHAR(SYSDATE, 'DY') || ')';
        ELSIF DELETING THEN
            v_error_msg := 'DELETE operation DENIED: Weekday/Holiday restriction. Current date: ' || TO_CHAR(SYSDATE, 'YYYY-MM-DD (Day: ') || TO_CHAR(SYSDATE, 'DY') || ')';
        END IF;
        
        -- Log the denied attempt
        log_audit_entry(
            'RESTOCK_ORDERS',
            CASE 
                WHEN INSERTING THEN 'INSERT'
                WHEN UPDATING THEN 'UPDATE'
                WHEN DELETING THEN 'DELETE'
            END,
            CASE 
                WHEN INSERTING THEN :NEW.order_number
                WHEN UPDATING OR DELETING THEN :OLD.order_number
            END,
            CASE WHEN DELETING OR UPDATING THEN 
                '{"order_id":' || :OLD.order_id || 
                ',"order_number":"' || :OLD.order_number || 
                '","quantity_ordered":' || :OLD.quantity_ordered || '}'
            ELSE NULL END,
            CASE WHEN INSERTING OR UPDATING THEN 
                '{"order_id":' || :NEW.order_id || 
                ',"order_number":"' || :NEW.order_number || 
                '","quantity_ordered":' || :NEW.quantity_ordered || '}'
            ELSE NULL END,
            'DENIED',
            v_error_msg
        );
        
        RAISE_APPLICATION_ERROR(-20003, v_error_msg);
    END IF;
    
    -- Log successful operations
    IF INSERTING THEN
        log_audit_entry(
            'RESTOCK_ORDERS',
            'INSERT',
            :NEW.order_number,
            NULL,
            '{"order_id":' || :NEW.order_id || 
            ',"order_number":"' || :NEW.order_number || 
            '","quantity_ordered":' || :NEW.quantity_ordered || '}',
            'SUCCESS'
        );
    ELSIF UPDATING THEN
        log_audit_entry(
            'RESTOCK_ORDERS',
            'UPDATE',
            :NEW.order_number,
            '{"order_id":' || :OLD.order_id || 
            ',"order_status":"' || :OLD.order_status || '"}',
            '{"order_id":' || :NEW.order_id || 
            ',"order_status":"' || :NEW.order_status || '"}',
            'SUCCESS'
        );
    ELSIF DELETING THEN
        log_audit_entry(
            'RESTOCK_ORDERS',
            'DELETE',
            :OLD.order_number,
            '{"order_id":' || :OLD.order_id || 
            ',"order_number":"' || :OLD.order_number || 
            '","quantity_ordered":' || :OLD.quantity_ordered || '}',
            NULL,
            'SUCCESS'
        );
    END IF;
END trg_restock_orders_restrict;
/

-- =====================================================
-- TRIGGER 4: PRODUCTS - Simple Trigger (for UPDATE/DELETE only)
-- =====================================================
CREATE OR REPLACE TRIGGER trg_products_restrict
BEFORE UPDATE OR DELETE ON products
FOR EACH ROW
DECLARE
    v_restricted BOOLEAN;
    v_error_msg VARCHAR2(500);
BEGIN
    v_restricted := is_operation_restricted();
    
    IF v_restricted THEN
        IF UPDATING THEN
            v_error_msg := 'UPDATE operation DENIED: Weekday/Holiday restriction. Current date: ' || TO_CHAR(SYSDATE, 'YYYY-MM-DD (Day: ') || TO_CHAR(SYSDATE, 'DY') || ')';
        ELSIF DELETING THEN
            v_error_msg := 'DELETE operation DENIED: Weekday/Holiday restriction. Current date: ' || TO_CHAR(SYSDATE, 'YYYY-MM-DD (Day: ') || TO_CHAR(SYSDATE, 'DY') || ')';
        END IF;
        
        -- Log the denied attempt
        log_audit_entry(
            'PRODUCTS',
            CASE 
                WHEN UPDATING THEN 'UPDATE'
                WHEN DELETING THEN 'DELETE'
            END,
            TO_CHAR(:OLD.product_id),
            CASE WHEN DELETING OR UPDATING THEN 
                '{"product_id":' || :OLD.product_id || 
                ',"product_name":"' || :OLD.product_name || 
                '","unit_price":' || :OLD.unit_price || '}'
            ELSE NULL END,
            CASE WHEN UPDATING THEN 
                '{"product_id":' || :NEW.product_id || 
                ',"product_name":"' || :NEW.product_name || 
                ',"unit_price":' || :NEW.unit_price || '}'
            ELSE NULL END,
            'DENIED',
            v_error_msg
        );
        
        RAISE_APPLICATION_ERROR(-20004, v_error_msg);
    END IF;
    
    -- Log successful operations
    IF UPDATING THEN
        log_audit_entry(
            'PRODUCTS',
            'UPDATE',
            TO_CHAR(:OLD.product_id),
            '{"product_id":' || :OLD.product_id || 
            ',"unit_price":' || :OLD.unit_price || '}',
            '{"product_id":' || :NEW.product_id || 
            ',"unit_price":' || :NEW.unit_price || '}',
            'SUCCESS'
        );
    ELSIF DELETING THEN
        log_audit_entry(
            'PRODUCTS',
            'DELETE',
            TO_CHAR(:OLD.product_id),
            '{"product_id":' || :OLD.product_id || 
            ',"product_name":"' || :OLD.product_name || '"}',
            NULL,
            'SUCCESS'
        );
    END IF;
END trg_products_restrict;
/

-- =====================================================
-- TRIGGER 5: Auto-generate restock alerts (Business Logic)
-- =====================================================
CREATE OR REPLACE TRIGGER trg_auto_restock_alert
AFTER UPDATE OF current_quantity ON stock_levels
FOR EACH ROW
WHEN (NEW.current_quantity <= (SELECT min_stock_level FROM products WHERE product_id = NEW.product_id))
DECLARE
    v_min_stock NUMBER;
    v_alert_type VARCHAR2(50);
BEGIN
    -- Get min stock level
    SELECT min_stock_level INTO v_min_stock
    FROM products
    WHERE product_id = :NEW.product_id;
    
    -- Determine alert type
    IF :NEW.current_quantity = 0 THEN
        v_alert_type := 'OUT_OF_STOCK';
    ELSIF :NEW.current_quantity <= (v_min_stock * 0.3) THEN
        v_alert_type := 'CRITICAL';
    ELSE
        v_alert_type := 'LOW_STOCK';
    END IF;
    
    -- Check if alert already exists
    IF NOT EXISTS (
        SELECT 1 FROM restock_alerts 
        WHERE product_id = :NEW.product_id 
          AND warehouse_id = :NEW.warehouse_id 
          AND status = 'PENDING'
    ) THEN
        INSERT INTO restock_alerts (
            alert_id, product_id, warehouse_id, current_quantity,
            min_stock_level, alert_type, alert_date, status
        ) VALUES (
            seq_restock_alerts.NEXTVAL, :NEW.product_id, :NEW.warehouse_id,
            :NEW.current_quantity, v_min_stock, v_alert_type, SYSDATE, 'PENDING'
        );
    END IF;
    
EXCEPTION
    WHEN OTHERS THEN
        NULL; -- Don't fail the main transaction
END trg_auto_restock_alert;
/

-- =====================================================
-- Verification: Check triggers created
-- =====================================================
SELECT trigger_name, trigger_type, triggering_event, table_name, status
FROM user_triggers
WHERE table_name IN ('STOCK_LEVELS', 'SALES', 'RESTOCK_ORDERS', 'PRODUCTS')
ORDER BY table_name, trigger_name;

-- =====================================================
-- End of Triggers and Audit Script
-- =====================================================



