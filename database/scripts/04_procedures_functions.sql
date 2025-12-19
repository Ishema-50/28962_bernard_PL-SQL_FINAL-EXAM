-- =====================================================
-- PL/SQL Procedures and Functions
-- Project: Intelligent Stock Optimization and Auto Replenishment System
-- Student: ISHEMA MANZI Bernard (ID: 28962, Group D)
-- =====================================================

-- =====================================================
-- PROCEDURE 1: Check Stock Levels and Generate Alerts
-- =====================================================
CREATE OR REPLACE PROCEDURE check_stock_levels_and_alert (
    p_warehouse_id IN NUMBER DEFAULT NULL,
    p_product_id IN NUMBER DEFAULT NULL
) IS
    v_alert_count NUMBER := 0;
    v_product_rec products%ROWTYPE;
    v_stock_rec stock_levels%ROWTYPE;
    v_alert_type VARCHAR2(50);
    
    CURSOR c_stock_check IS
        SELECT s.stock_id, s.product_id, s.warehouse_id, s.current_quantity,
               p.min_stock_level, p.max_stock_level, p.reorder_point, p.product_name
        FROM stock_levels s
        JOIN products p ON s.product_id = p.product_id
        WHERE (p_warehouse_id IS NULL OR s.warehouse_id = p_warehouse_id)
          AND (p_product_id IS NULL OR s.product_id = p_product_id)
          AND p.status = 'ACTIVE'
          AND s.current_quantity <= p.min_stock_level;
    
BEGIN
    DBMS_OUTPUT.PUT_LINE('=== Stock Level Check Started ===');
    DBMS_OUTPUT.PUT_LINE('Timestamp: ' || TO_CHAR(SYSDATE, 'YYYY-MM-DD HH24:MI:SS'));
    
    FOR rec IN c_stock_check LOOP
        -- Determine alert type
        IF rec.current_quantity = 0 THEN
            v_alert_type := 'OUT_OF_STOCK';
        ELSIF rec.current_quantity <= (rec.min_stock_level * 0.3) THEN
            v_alert_type := 'CRITICAL';
        ELSIF rec.current_quantity <= rec.reorder_point THEN
            v_alert_type := 'REORDER_POINT';
        ELSE
            v_alert_type := 'LOW_STOCK';
        END IF;
        
        -- Check if alert already exists for this product/warehouse
        IF NOT EXISTS (
            SELECT 1 FROM restock_alerts 
            WHERE product_id = rec.product_id 
              AND warehouse_id = rec.warehouse_id 
              AND status = 'PENDING'
        ) THEN
            -- Insert new alert
            INSERT INTO restock_alerts (
                alert_id, product_id, warehouse_id, current_quantity,
                min_stock_level, alert_type, alert_date, status
            ) VALUES (
                seq_restock_alerts.NEXTVAL, rec.product_id, rec.warehouse_id,
                rec.current_quantity, rec.min_stock_level, v_alert_type, SYSDATE, 'PENDING'
            );
            
            v_alert_count := v_alert_count + 1;
            DBMS_OUTPUT.PUT_LINE('Alert created: ' || rec.product_name || 
                               ' (Qty: ' || rec.current_quantity || 
                               ', Min: ' || rec.min_stock_level || ')');
        END IF;
    END LOOP;
    
    COMMIT;
    DBMS_OUTPUT.PUT_LINE('=== Stock Check Completed ===');
    DBMS_OUTPUT.PUT_LINE('Total alerts generated: ' || v_alert_count);
    
EXCEPTION
    WHEN OTHERS THEN
        ROLLBACK;
        DBMS_OUTPUT.PUT_LINE('Error in check_stock_levels_and_alert: ' || SQLERRM);
        RAISE;
END check_stock_levels_and_alert;
/

-- =====================================================
-- PROCEDURE 2: Process Sale and Update Stock
-- =====================================================
CREATE OR REPLACE PROCEDURE process_sale (
    p_product_id IN NUMBER,
    p_warehouse_id IN NUMBER,
    p_quantity IN NUMBER,
    p_unit_price IN NUMBER,
    p_customer_name IN VARCHAR2,
    p_payment_method IN VARCHAR2,
    p_sale_id OUT NUMBER,
    p_status OUT VARCHAR2,
    p_message OUT VARCHAR2
) IS
    v_available_qty NUMBER;
    v_product_price NUMBER;
    v_new_quantity NUMBER;
    
BEGIN
    -- Get current stock and product price
    SELECT available_quantity, unit_price
    INTO v_available_qty, v_product_price
    FROM stock_levels s
    JOIN products p ON s.product_id = p.product_id
    WHERE s.product_id = p_product_id
      AND s.warehouse_id = p_warehouse_id
      AND p.status = 'ACTIVE';
    
    -- Check if sufficient stock available
    IF v_available_qty < p_quantity THEN
        p_status := 'FAILED';
        p_message := 'Insufficient stock. Available: ' || v_available_qty || ', Requested: ' || p_quantity;
        RETURN;
    END IF;
    
    -- Use provided price or product price
    IF p_unit_price IS NULL OR p_unit_price <= 0 THEN
        v_product_price := v_product_price;
    ELSE
        v_product_price := p_unit_price;
    END IF;
    
    -- Insert sale record
    INSERT INTO sales (
        sale_id, sale_date, product_id, warehouse_id, quantity_sold,
        unit_price, customer_name, payment_method, sale_status
    ) VALUES (
        seq_sales.NEXTVAL, SYSDATE, p_product_id, p_warehouse_id, p_quantity,
        v_product_price, p_customer_name, p_payment_method, 'COMPLETED'
    )
    RETURNING sale_id INTO p_sale_id;
    
    -- Update stock levels
    UPDATE stock_levels
    SET current_quantity = current_quantity - p_quantity,
        last_updated = SYSDATE
    WHERE product_id = p_product_id
      AND warehouse_id = p_warehouse_id;
    
    -- Get new quantity for check
    SELECT current_quantity INTO v_new_quantity
    FROM stock_levels
    WHERE product_id = p_product_id
      AND warehouse_id = p_warehouse_id;
    
    -- Check if restock alert needed
    DECLARE
        v_min_stock NUMBER;
    BEGIN
        SELECT min_stock_level INTO v_min_stock
        FROM products
        WHERE product_id = p_product_id;
        
        IF v_new_quantity <= v_min_stock THEN
            -- Trigger stock check procedure
            check_stock_levels_and_alert(p_warehouse_id, p_product_id);
        END IF;
    END;
    
    COMMIT;
    p_status := 'SUCCESS';
    p_message := 'Sale processed successfully. Sale ID: ' || p_sale_id;
    
EXCEPTION
    WHEN NO_DATA_FOUND THEN
        ROLLBACK;
        p_status := 'FAILED';
        p_message := 'Product or warehouse not found';
    WHEN OTHERS THEN
        ROLLBACK;
        p_status := 'FAILED';
        p_message := 'Error: ' || SQLERRM;
        RAISE;
END process_sale;
/

-- =====================================================
-- PROCEDURE 3: Create Restock Order
-- =====================================================
CREATE OR REPLACE PROCEDURE create_restock_order (
    p_supplier_id IN NUMBER,
    p_product_id IN NUMBER,
    p_warehouse_id IN NUMBER,
    p_quantity IN NUMBER,
    p_unit_cost IN NUMBER,
    p_expected_delivery_days IN NUMBER DEFAULT 7,
    p_created_by IN VARCHAR2,
    p_order_id OUT NUMBER,
    p_order_number OUT VARCHAR2,
    p_status OUT VARCHAR2,
    p_message OUT VARCHAR2
) IS
    v_order_number VARCHAR2(50);
    v_supplier_exists NUMBER;
    v_product_exists NUMBER;
    v_warehouse_exists NUMBER;
    
BEGIN
    -- Validate supplier
    SELECT COUNT(*) INTO v_supplier_exists
    FROM suppliers
    WHERE supplier_id = p_supplier_id AND status = 'ACTIVE';
    
    IF v_supplier_exists = 0 THEN
        p_status := 'FAILED';
        p_message := 'Invalid or inactive supplier';
        RETURN;
    END IF;
    
    -- Validate product
    SELECT COUNT(*) INTO v_product_exists
    FROM products
    WHERE product_id = p_product_id AND status = 'ACTIVE';
    
    IF v_product_exists = 0 THEN
        p_status := 'FAILED';
        p_message := 'Invalid or inactive product';
        RETURN;
    END IF;
    
    -- Validate warehouse
    SELECT COUNT(*) INTO v_warehouse_exists
    FROM warehouses
    WHERE warehouse_id = p_warehouse_id AND status = 'ACTIVE';
    
    IF v_warehouse_exists = 0 THEN
        p_status := 'FAILED';
        p_message := 'Invalid or inactive warehouse';
        RETURN;
    END IF;
    
    -- Generate order number
    v_order_number := 'RO-' || TO_CHAR(SYSDATE, 'YYYYMMDD') || '-' || LPAD(seq_restock_orders.NEXTVAL, 6, '0');
    
    -- Insert restock order
    INSERT INTO restock_orders (
        order_id, order_number, supplier_id, product_id, warehouse_id,
        quantity_ordered, unit_cost, order_date, expected_delivery_date,
        order_status, created_by
    ) VALUES (
        seq_restock_orders.CURRVAL, v_order_number, p_supplier_id, p_product_id, p_warehouse_id,
        p_quantity, p_unit_cost, SYSDATE, SYSDATE + p_expected_delivery_days,
        'PENDING', p_created_by
    )
    RETURNING order_id INTO p_order_id;
    
    -- Update alert status if exists
    UPDATE restock_alerts
    SET status = 'PROCESSED',
        resolved_date = SYSDATE,
        resolved_by = p_created_by,
        notes = 'Restock order created: ' || v_order_number
    WHERE product_id = p_product_id
      AND warehouse_id = p_warehouse_id
      AND status = 'PENDING';
    
    COMMIT;
    p_order_number := v_order_number;
    p_status := 'SUCCESS';
    p_message := 'Restock order created successfully: ' || v_order_number;
    
EXCEPTION
    WHEN OTHERS THEN
        ROLLBACK;
        p_status := 'FAILED';
        p_message := 'Error: ' || SQLERRM;
        RAISE;
END create_restock_order;
/

-- =====================================================
-- PROCEDURE 4: Receive Restock Order
-- =====================================================
CREATE OR REPLACE PROCEDURE receive_restock_order (
    p_order_id IN NUMBER,
    p_received_by IN VARCHAR2,
    p_status OUT VARCHAR2,
    p_message OUT VARCHAR2
) IS
    v_order_rec restock_orders%ROWTYPE;
    v_current_stock NUMBER;
    
BEGIN
    -- Get order details
    SELECT * INTO v_order_rec
    FROM restock_orders
    WHERE order_id = p_order_id;
    
    IF v_order_rec.order_status = 'DELIVERED' THEN
        p_status := 'FAILED';
        p_message := 'Order already delivered';
        RETURN;
    END IF;
    
    -- Update order status
    UPDATE restock_orders
    SET order_status = 'DELIVERED',
        received_date = SYSDATE
    WHERE order_id = p_order_id;
    
    -- Update stock levels
    SELECT current_quantity INTO v_current_stock
    FROM stock_levels
    WHERE product_id = v_order_rec.product_id
      AND warehouse_id = v_order_rec.warehouse_id;
    
    UPDATE stock_levels
    SET current_quantity = current_quantity + v_order_rec.quantity_ordered,
        last_restocked_date = SYSDATE,
        last_updated = SYSDATE
    WHERE product_id = v_order_rec.product_id
      AND warehouse_id = v_order_rec.warehouse_id;
    
    -- Resolve any pending alerts
    UPDATE restock_alerts
    SET status = 'RESOLVED',
        resolved_date = SYSDATE,
        resolved_by = p_received_by,
        notes = 'Stock replenished via order: ' || v_order_rec.order_number
    WHERE product_id = v_order_rec.product_id
      AND warehouse_id = v_order_rec.warehouse_id
      AND status IN ('PENDING', 'PROCESSED');
    
    COMMIT;
    p_status := 'SUCCESS';
    p_message := 'Order received and stock updated successfully';
    
EXCEPTION
    WHEN NO_DATA_FOUND THEN
        ROLLBACK;
        p_status := 'FAILED';
        p_message := 'Order not found';
    WHEN OTHERS THEN
        ROLLBACK;
        p_status := 'FAILED';
        p_message := 'Error: ' || SQLERRM;
        RAISE;
END receive_restock_order;
/

-- =====================================================
-- PROCEDURE 5: Update Product Price
-- =====================================================
CREATE OR REPLACE PROCEDURE update_product_price (
    p_product_id IN NUMBER,
    p_new_price IN NUMBER,
    p_update_type IN VARCHAR2 DEFAULT 'UNIT',  -- 'UNIT' or 'COST'
    p_updated_by IN VARCHAR2,
    p_status OUT VARCHAR2,
    p_message OUT VARCHAR2
) IS
    v_old_price NUMBER;
    v_product_exists NUMBER;
    
BEGIN
    -- Validate product
    SELECT COUNT(*) INTO v_product_exists
    FROM products
    WHERE product_id = p_product_id;
    
    IF v_product_exists = 0 THEN
        p_status := 'FAILED';
        p_message := 'Product not found';
        RETURN;
    END IF;
    
    IF p_new_price <= 0 THEN
        p_status := 'FAILED';
        p_message := 'Price must be greater than zero';
        RETURN;
    END IF;
    
    -- Get old price
    IF p_update_type = 'UNIT' THEN
        SELECT unit_price INTO v_old_price FROM products WHERE product_id = p_product_id;
        UPDATE products
        SET unit_price = p_new_price,
            last_updated = SYSDATE
        WHERE product_id = p_product_id;
    ELSIF p_update_type = 'COST' THEN
        SELECT cost_price INTO v_old_price FROM products WHERE product_id = p_product_id;
        UPDATE products
        SET cost_price = p_new_price,
            last_updated = SYSDATE
        WHERE product_id = p_product_id;
    ELSE
        p_status := 'FAILED';
        p_message := 'Invalid update type. Use UNIT or COST';
        RETURN;
    END IF;
    
    COMMIT;
    p_status := 'SUCCESS';
    p_message := 'Price updated from ' || v_old_price || ' to ' || p_new_price;
    
EXCEPTION
    WHEN OTHERS THEN
        ROLLBACK;
        p_status := 'FAILED';
        p_message := 'Error: ' || SQLERRM;
        RAISE;
END update_product_price;
/

-- =====================================================
-- FUNCTION 1: Calculate Total Stock Value
-- =====================================================
CREATE OR REPLACE FUNCTION calculate_total_stock_value (
    p_warehouse_id IN NUMBER DEFAULT NULL
) RETURN NUMBER IS
    v_total_value NUMBER := 0;
    
BEGIN
    SELECT NVL(SUM(s.current_quantity * p.cost_price), 0)
    INTO v_total_value
    FROM stock_levels s
    JOIN products p ON s.product_id = p.product_id
    WHERE (p_warehouse_id IS NULL OR s.warehouse_id = p_warehouse_id)
      AND p.status = 'ACTIVE';
    
    RETURN v_total_value;
    
EXCEPTION
    WHEN OTHERS THEN
        RETURN 0;
END calculate_total_stock_value;
/

-- =====================================================
-- FUNCTION 2: Get Product Sales Forecast
-- =====================================================
CREATE OR REPLACE FUNCTION get_sales_forecast (
    p_product_id IN NUMBER,
    p_days_ahead IN NUMBER DEFAULT 30
) RETURN NUMBER IS
    v_avg_daily_sales NUMBER;
    v_forecast NUMBER;
    
BEGIN
    -- Calculate average daily sales for the product in last 90 days
    SELECT NVL(AVG(daily_qty), 0)
    INTO v_avg_daily_sales
    FROM (
        SELECT sale_date, SUM(quantity_sold) AS daily_qty
        FROM sales
        WHERE product_id = p_product_id
          AND sale_date >= SYSDATE - 90
          AND sale_status = 'COMPLETED'
        GROUP BY sale_date
    );
    
    -- Forecast = average daily sales * days ahead
    v_forecast := v_avg_daily_sales * p_days_ahead;
    
    RETURN ROUND(v_forecast, 2);
    
EXCEPTION
    WHEN OTHERS THEN
        RETURN 0;
END get_sales_forecast;
/

-- =====================================================
-- FUNCTION 3: Check if Restock Needed
-- =====================================================
CREATE OR REPLACE FUNCTION is_restock_needed (
    p_product_id IN NUMBER,
    p_warehouse_id IN NUMBER
) RETURN VARCHAR2 IS
    v_current_qty NUMBER;
    v_min_stock NUMBER;
    v_reorder_point NUMBER;
    v_forecast NUMBER;
    
BEGIN
    -- Get current stock and thresholds
    SELECT s.current_quantity, p.min_stock_level, p.reorder_point
    INTO v_current_qty, v_min_stock, v_reorder_point
    FROM stock_levels s
    JOIN products p ON s.product_id = p.product_id
    WHERE s.product_id = p_product_id
      AND s.warehouse_id = p_warehouse_id;
    
    -- Get sales forecast for next 30 days
    v_forecast := get_sales_forecast(p_product_id, 30);
    
    -- Decision logic
    IF v_current_qty = 0 THEN
        RETURN 'CRITICAL';
    ELSIF v_current_qty <= v_min_stock THEN
        RETURN 'URGENT';
    ELSIF v_current_qty <= v_reorder_point OR (v_current_qty - v_forecast) <= v_min_stock THEN
        RETURN 'NEEDED';
    ELSE
        RETURN 'OK';
    END IF;
    
EXCEPTION
    WHEN NO_DATA_FOUND THEN
        RETURN 'ERROR';
    WHEN OTHERS THEN
        RETURN 'ERROR';
END is_restock_needed;
/

-- =====================================================
-- FUNCTION 4: Calculate Profit Margin
-- =====================================================
CREATE OR REPLACE FUNCTION calculate_profit_margin (
    p_product_id IN NUMBER,
    p_start_date IN DATE DEFAULT SYSDATE - 30,
    p_end_date IN DATE DEFAULT SYSDATE
) RETURN NUMBER IS
    v_total_revenue NUMBER;
    v_total_cost NUMBER;
    v_margin NUMBER;
    
BEGIN
    -- Calculate total revenue
    SELECT NVL(SUM(quantity_sold * unit_price), 0)
    INTO v_total_revenue
    FROM sales
    WHERE product_id = p_product_id
      AND sale_date BETWEEN p_start_date AND p_end_date
      AND sale_status = 'COMPLETED';
    
    -- Calculate total cost
    SELECT NVL(SUM(quantity_sold * cost_price), 0)
    INTO v_total_cost
    FROM sales s
    JOIN products p ON s.product_id = p.product_id
    WHERE s.product_id = p_product_id
      AND s.sale_date BETWEEN p_start_date AND p_end_date
      AND s.sale_status = 'COMPLETED';
    
    -- Calculate margin percentage
    IF v_total_revenue > 0 THEN
        v_margin := ((v_total_revenue - v_total_cost) / v_total_revenue) * 100;
    ELSE
        v_margin := 0;
    END IF;
    
    RETURN ROUND(v_margin, 2);
    
EXCEPTION
    WHEN OTHERS THEN
        RETURN 0;
END calculate_profit_margin;
/

-- =====================================================
-- FUNCTION 5: Get Supplier Performance Score
-- =====================================================
CREATE OR REPLACE FUNCTION get_supplier_performance_score (
    p_supplier_id IN NUMBER
) RETURN NUMBER IS
    v_score NUMBER := 0;
    v_total_orders NUMBER;
    v_delivered_orders NUMBER;
    v_avg_delivery_days NUMBER;
    v_on_time_rate NUMBER;
    
BEGIN
    -- Get order statistics
    SELECT COUNT(*),
           SUM(CASE WHEN order_status = 'DELIVERED' THEN 1 ELSE 0 END),
           NVL(AVG(CASE WHEN received_date IS NOT NULL 
                       THEN received_date - order_date 
                       ELSE NULL END), 0)
    INTO v_total_orders, v_delivered_orders, v_avg_delivery_days
    FROM restock_orders
    WHERE supplier_id = p_supplier_id;
    
    IF v_total_orders = 0 THEN
        RETURN 0;
    END IF;
    
    -- Calculate on-time delivery rate (assuming 7 days expected)
    SELECT NVL(SUM(CASE WHEN (received_date - order_date) <= 7 THEN 1 ELSE 0 END) * 100.0 / 
               NULLIF(COUNT(*), 0), 0)
    INTO v_on_time_rate
    FROM restock_orders
    WHERE supplier_id = p_supplier_id
      AND order_status = 'DELIVERED';
    
    -- Calculate composite score (0-100)
    -- 40% delivery rate, 30% on-time rate, 30% based on average delivery time
    v_score := (v_delivered_orders * 100.0 / v_total_orders) * 0.4 +
               v_on_time_rate * 0.3 +
               GREATEST(0, 100 - (v_avg_delivery_days * 10)) * 0.3;
    
    RETURN ROUND(LEAST(100, GREATEST(0, v_score)), 2);
    
EXCEPTION
    WHEN OTHERS THEN
        RETURN 0;
END get_supplier_performance_score;
/

-- =====================================================
-- End of Procedures and Functions
-- =====================================================



