-- =====================================================
-- PL/SQL Packages, Cursors, and Window Functions
-- Project: Intelligent Stock Optimization and Auto Replenishment System
-- Student: ISHEMA MANZI Bernard (ID: 28962, Group D)
-- =====================================================

-- =====================================================
-- PACKAGE 1: Stock Management Package
-- =====================================================
CREATE OR REPLACE PACKAGE pkg_stock_management IS
    -- Procedure declarations
    PROCEDURE check_all_stock_levels;
    PROCEDURE generate_replenishment_report(p_warehouse_id IN NUMBER DEFAULT NULL);
    PROCEDURE optimize_stock_levels(p_product_id IN NUMBER DEFAULT NULL);
    
    -- Function declarations
    FUNCTION get_stock_turnover_rate(p_product_id IN NUMBER, p_days IN NUMBER DEFAULT 90) RETURN NUMBER;
    FUNCTION calculate_optimal_stock(p_product_id IN NUMBER, p_warehouse_id IN NUMBER) RETURN NUMBER;
    
    -- Constants
    CONSTANT DEFAULT_SAFETY_STOCK NUMBER := 1.5;
    CONSTANT MIN_TURNOVER_RATE NUMBER := 0.1;
END pkg_stock_management;
/

CREATE OR REPLACE PACKAGE BODY pkg_stock_management IS
    
    -- Procedure: Check all stock levels across all warehouses
    PROCEDURE check_all_stock_levels IS
        v_alert_count NUMBER := 0;
        
        CURSOR c_all_stock IS
            SELECT s.stock_id, s.product_id, s.warehouse_id, s.current_quantity,
                   p.product_name, p.min_stock_level, p.reorder_point, p.max_stock_level,
                   w.warehouse_name
            FROM stock_levels s
            JOIN products p ON s.product_id = p.product_id
            JOIN warehouses w ON s.warehouse_id = w.warehouse_id
            WHERE p.status = 'ACTIVE'
              AND w.status = 'ACTIVE'
            ORDER BY s.warehouse_id, s.product_id;
        
    BEGIN
        DBMS_OUTPUT.PUT_LINE('=== Comprehensive Stock Level Check ===');
        DBMS_OUTPUT.PUT_LINE('Started at: ' || TO_CHAR(SYSDATE, 'YYYY-MM-DD HH24:MI:SS'));
        
        FOR rec IN c_all_stock LOOP
            -- Check if restock needed
            IF rec.current_quantity <= rec.min_stock_level THEN
                -- Call the check_stock_levels_and_alert procedure
                check_stock_levels_and_alert(rec.warehouse_id, rec.product_id);
                v_alert_count := v_alert_count + 1;
            END IF;
        END LOOP;
        
        DBMS_OUTPUT.PUT_LINE('Completed at: ' || TO_CHAR(SYSDATE, 'YYYY-MM-DD HH24:MI:SS'));
        DBMS_OUTPUT.PUT_LINE('Total alerts processed: ' || v_alert_count);
        
    EXCEPTION
        WHEN OTHERS THEN
            DBMS_OUTPUT.PUT_LINE('Error in check_all_stock_levels: ' || SQLERRM);
            RAISE;
    END check_all_stock_levels;
    
    -- Procedure: Generate replenishment report
    PROCEDURE generate_replenishment_report(p_warehouse_id IN NUMBER DEFAULT NULL) IS
        v_report_count NUMBER := 0;
        
        CURSOR c_replenishment IS
            SELECT 
                p.product_id,
                p.product_code,
                p.product_name,
                p.category,
                w.warehouse_id,
                w.warehouse_name,
                s.current_quantity,
                p.min_stock_level,
                p.reorder_point,
                p.max_stock_level,
                is_restock_needed(p.product_id, w.warehouse_id) AS restock_status,
                get_sales_forecast(p.product_id, 30) AS forecast_30_days,
                calculate_optimal_stock(p.product_id, w.warehouse_id) AS optimal_stock
            FROM products p
            CROSS JOIN warehouses w
            LEFT JOIN stock_levels s ON p.product_id = s.product_id AND w.warehouse_id = s.warehouse_id
            WHERE p.status = 'ACTIVE'
              AND w.status = 'ACTIVE'
              AND (p_warehouse_id IS NULL OR w.warehouse_id = p_warehouse_id)
            ORDER BY w.warehouse_id, p.product_id;
        
    BEGIN
        DBMS_OUTPUT.PUT_LINE('=== Replenishment Report ===');
        DBMS_OUTPUT.PUT_LINE('Generated: ' || TO_CHAR(SYSDATE, 'YYYY-MM-DD HH24:MI:SS'));
        DBMS_OUTPUT.PUT_LINE('Warehouse Filter: ' || NVL(TO_CHAR(p_warehouse_id), 'ALL'));
        DBMS_OUTPUT.PUT_LINE('----------------------------------------');
        
        FOR rec IN c_replenishment LOOP
            v_report_count := v_report_count + 1;
            
            DBMS_OUTPUT.PUT_LINE('Product: ' || rec.product_name || ' (' || rec.product_code || ')');
            DBMS_OUTPUT.PUT_LINE('  Warehouse: ' || rec.warehouse_name);
            DBMS_OUTPUT.PUT_LINE('  Current Stock: ' || NVL(rec.current_quantity, 0));
            DBMS_OUTPUT.PUT_LINE('  Min Level: ' || rec.min_stock_level);
            DBMS_OUTPUT.PUT_LINE('  Reorder Point: ' || rec.reorder_point);
            DBMS_OUTPUT.PUT_LINE('  Max Level: ' || rec.max_stock_level);
            DBMS_OUTPUT.PUT_LINE('  Restock Status: ' || rec.restock_status);
            DBMS_OUTPUT.PUT_LINE('  30-Day Forecast: ' || rec.forecast_30_days);
            DBMS_OUTPUT.PUT_LINE('  Optimal Stock: ' || rec.optimal_stock);
            DBMS_OUTPUT.PUT_LINE('----------------------------------------');
        END LOOP;
        
        DBMS_OUTPUT.PUT_LINE('Total products analyzed: ' || v_report_count);
        
    EXCEPTION
        WHEN OTHERS THEN
            DBMS_OUTPUT.PUT_LINE('Error in generate_replenishment_report: ' || SQLERRM);
            RAISE;
    END generate_replenishment_report;
    
    -- Procedure: Optimize stock levels
    PROCEDURE optimize_stock_levels(p_product_id IN NUMBER DEFAULT NULL) IS
        v_updated_count NUMBER := 0;
        
        CURSOR c_products IS
            SELECT DISTINCT p.product_id
            FROM products p
            WHERE p.status = 'ACTIVE'
              AND (p_product_id IS NULL OR p.product_id = p_product_id);
        
    BEGIN
        DBMS_OUTPUT.PUT_LINE('=== Stock Level Optimization ===');
        DBMS_OUTPUT.PUT_LINE('Started at: ' || TO_CHAR(SYSDATE, 'YYYY-MM-DD HH24:MI:SS'));
        
        FOR prod_rec IN c_products LOOP
            FOR ware_rec IN (SELECT warehouse_id FROM warehouses WHERE status = 'ACTIVE') LOOP
                DECLARE
                    v_optimal_stock NUMBER;
                    v_current_stock NUMBER;
                    v_forecast NUMBER;
                BEGIN
                    v_optimal_stock := calculate_optimal_stock(prod_rec.product_id, ware_rec.warehouse_id);
                    
                    SELECT NVL(current_quantity, 0) INTO v_current_stock
                    FROM stock_levels
                    WHERE product_id = prod_rec.product_id
                      AND warehouse_id = ware_rec.warehouse_id;
                    
                    -- Update min_stock_level and reorder_point if needed
                    IF v_optimal_stock > 0 AND v_current_stock > 0 THEN
                        UPDATE products
                        SET min_stock_level = ROUND(v_optimal_stock * 0.2),
                            reorder_point = ROUND(v_optimal_stock * 0.4),
                            last_updated = SYSDATE
                        WHERE product_id = prod_rec.product_id
                          AND (min_stock_level <> ROUND(v_optimal_stock * 0.2) OR
                               reorder_point <> ROUND(v_optimal_stock * 0.4));
                        
                        IF SQL%ROWCOUNT > 0 THEN
                            v_updated_count := v_updated_count + 1;
                        END IF;
                    END IF;
                EXCEPTION
                    WHEN OTHERS THEN
                        NULL; -- Continue with next product
                END;
            END LOOP;
        END LOOP;
        
        COMMIT;
        DBMS_OUTPUT.PUT_LINE('Completed at: ' || TO_CHAR(SYSDATE, 'YYYY-MM-DD HH24:MI:SS'));
        DBMS_OUTPUT.PUT_LINE('Products updated: ' || v_updated_count);
        
    EXCEPTION
        WHEN OTHERS THEN
            ROLLBACK;
            DBMS_OUTPUT.PUT_LINE('Error in optimize_stock_levels: ' || SQLERRM);
            RAISE;
    END optimize_stock_levels;
    
    -- Function: Get stock turnover rate
    FUNCTION get_stock_turnover_rate(p_product_id IN NUMBER, p_days IN NUMBER DEFAULT 90) RETURN NUMBER IS
        v_total_sold NUMBER;
        v_avg_stock NUMBER;
        v_turnover_rate NUMBER;
    BEGIN
        -- Total quantity sold in period
        SELECT NVL(SUM(quantity_sold), 0)
        INTO v_total_sold
        FROM sales
        WHERE product_id = p_product_id
          AND sale_date >= SYSDATE - p_days
          AND sale_status = 'COMPLETED';
        
        -- Average stock level in period
        SELECT NVL(AVG(current_quantity), 0)
        INTO v_avg_stock
        FROM stock_levels
        WHERE product_id = p_product_id
          AND last_updated >= SYSDATE - p_days;
        
        -- Calculate turnover rate
        IF v_avg_stock > 0 THEN
            v_turnover_rate := v_total_sold / v_avg_stock;
        ELSE
            v_turnover_rate := 0;
        END IF;
        
        RETURN ROUND(v_turnover_rate, 4);
        
    EXCEPTION
        WHEN OTHERS THEN
            RETURN 0;
    END get_stock_turnover_rate;
    
    -- Function: Calculate optimal stock level
    FUNCTION calculate_optimal_stock(p_product_id IN NUMBER, p_warehouse_id IN NUMBER) RETURN NUMBER IS
        v_avg_daily_sales NUMBER;
        v_lead_time_days NUMBER := 7; -- Default lead time
        v_safety_stock NUMBER;
        v_optimal_stock NUMBER;
        v_forecast NUMBER;
    BEGIN
        -- Get average daily sales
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
        
        -- Get 30-day forecast
        v_forecast := get_sales_forecast(p_product_id, 30);
        
        -- Calculate safety stock (1.5x average daily sales * lead time)
        v_safety_stock := v_avg_daily_sales * v_lead_time_days * DEFAULT_SAFETY_STOCK;
        
        -- Optimal stock = forecast + safety stock
        v_optimal_stock := v_forecast + v_safety_stock;
        
        RETURN ROUND(GREATEST(v_optimal_stock, 10)); -- Minimum 10 units
        
    EXCEPTION
        WHEN OTHERS THEN
            RETURN 0;
    END calculate_optimal_stock;
    
END pkg_stock_management;
/

-- =====================================================
-- PACKAGE 2: Analytics Package (Window Functions)
-- =====================================================
CREATE OR REPLACE PACKAGE pkg_analytics IS
    -- Procedures
    PROCEDURE generate_sales_ranking_report(p_days IN NUMBER DEFAULT 30);
    PROCEDURE generate_stock_movement_report(p_warehouse_id IN NUMBER DEFAULT NULL);
    PROCEDURE generate_product_performance_report(p_category IN VARCHAR2 DEFAULT NULL);
    
    -- Functions
    FUNCTION get_top_products(p_limit IN NUMBER DEFAULT 10, p_days IN NUMBER DEFAULT 30) RETURN SYS_REFCURSOR;
    FUNCTION get_sales_trend(p_product_id IN NUMBER, p_days IN NUMBER DEFAULT 90) RETURN SYS_REFCURSOR;
END pkg_analytics;
/

CREATE OR REPLACE PACKAGE BODY pkg_analytics IS
    
    -- Procedure: Generate sales ranking using window functions
    PROCEDURE generate_sales_ranking_report(p_days IN NUMBER DEFAULT 30) IS
        v_report_text VARCHAR2(4000);
    BEGIN
        DBMS_OUTPUT.PUT_LINE('=== Sales Ranking Report (Last ' || p_days || ' Days) ===');
        DBMS_OUTPUT.PUT_LINE('Generated: ' || TO_CHAR(SYSDATE, 'YYYY-MM-DD HH24:MI:SS'));
        DBMS_OUTPUT.PUT_LINE('----------------------------------------');
        
        FOR rec IN (
            SELECT 
                product_id,
                product_name,
                category,
                total_quantity,
                total_revenue,
                ROW_NUMBER() OVER (ORDER BY total_revenue DESC) AS rank_by_revenue,
                RANK() OVER (ORDER BY total_revenue DESC) AS rank_with_ties,
                DENSE_RANK() OVER (ORDER BY total_revenue DESC) AS dense_rank_value,
                LAG(total_revenue, 1) OVER (ORDER BY total_revenue DESC) AS prev_revenue,
                LEAD(total_revenue, 1) OVER (ORDER BY total_revenue DESC) AS next_revenue,
                PERCENT_RANK() OVER (ORDER BY total_revenue DESC) * 100 AS percentile_rank,
                CUME_DIST() OVER (ORDER BY total_revenue DESC) * 100 AS cumulative_dist
            FROM (
                SELECT 
                    p.product_id,
                    p.product_name,
                    p.category,
                    SUM(s.quantity_sold) AS total_quantity,
                    SUM(s.total_amount) AS total_revenue
                FROM sales s
                JOIN products p ON s.product_id = p.product_id
                WHERE s.sale_date >= SYSDATE - p_days
                  AND s.sale_status = 'COMPLETED'
                GROUP BY p.product_id, p.product_name, p.category
            )
            ORDER BY total_revenue DESC
        ) LOOP
            DBMS_OUTPUT.PUT_LINE('Rank: ' || rec.rank_by_revenue || 
                               ' | Product: ' || rec.product_name ||
                               ' | Category: ' || rec.category ||
                               ' | Revenue: ' || TO_CHAR(rec.total_revenue, '999,999,999.99') ||
                               ' | Qty: ' || rec.total_quantity);
            DBMS_OUTPUT.PUT_LINE('  Percentile: ' || ROUND(rec.percentile_rank, 2) || '%' ||
                               ' | Cumulative Dist: ' || ROUND(rec.cumulative_dist, 2) || '%');
        END LOOP;
        
    EXCEPTION
        WHEN OTHERS THEN
            DBMS_OUTPUT.PUT_LINE('Error in generate_sales_ranking_report: ' || SQLERRM);
            RAISE;
    END generate_sales_ranking_report;
    
    -- Procedure: Generate stock movement report with LAG/LEAD
    PROCEDURE generate_stock_movement_report(p_warehouse_id IN NUMBER DEFAULT NULL) IS
    BEGIN
        DBMS_OUTPUT.PUT_LINE('=== Stock Movement Report ===');
        DBMS_OUTPUT.PUT_LINE('Generated: ' || TO_CHAR(SYSDATE, 'YYYY-MM-DD HH24:MI:SS'));
        DBMS_OUTPUT.PUT_LINE('Warehouse Filter: ' || NVL(TO_CHAR(p_warehouse_id), 'ALL'));
        DBMS_OUTPUT.PUT_LINE('----------------------------------------');
        
        FOR rec IN (
            SELECT 
                product_id,
                product_name,
                warehouse_id,
                warehouse_name,
                current_quantity,
                LAG(current_quantity, 1) OVER (
                    PARTITION BY product_id, warehouse_id 
                    ORDER BY last_updated
                ) AS previous_quantity,
                current_quantity - LAG(current_quantity, 1) OVER (
                    PARTITION BY product_id, warehouse_id 
                    ORDER BY last_updated
                ) AS quantity_change,
                LEAD(current_quantity, 1) OVER (
                    PARTITION BY product_id, warehouse_id 
                    ORDER BY last_updated
                ) AS next_quantity,
                last_updated,
                ROW_NUMBER() OVER (
                    PARTITION BY product_id, warehouse_id 
                    ORDER BY last_updated DESC
                ) AS recency_rank
            FROM (
                SELECT 
                    s.product_id,
                    p.product_name,
                    s.warehouse_id,
                    w.warehouse_name,
                    s.current_quantity,
                    s.last_updated
                FROM stock_levels s
                JOIN products p ON s.product_id = p.product_id
                JOIN warehouses w ON s.warehouse_id = w.warehouse_id
                WHERE (p_warehouse_id IS NULL OR s.warehouse_id = p_warehouse_id)
                  AND p.status = 'ACTIVE'
            )
            ORDER BY product_id, warehouse_id, last_updated DESC
        ) LOOP
            IF rec.recency_rank = 1 THEN -- Only show most recent
                DBMS_OUTPUT.PUT_LINE('Product: ' || rec.product_name);
                DBMS_OUTPUT.PUT_LINE('  Warehouse: ' || rec.warehouse_name);
                DBMS_OUTPUT.PUT_LINE('  Current Qty: ' || rec.current_quantity);
                IF rec.previous_quantity IS NOT NULL THEN
                    DBMS_OUTPUT.PUT_LINE('  Previous Qty: ' || rec.previous_quantity);
                    DBMS_OUTPUT.PUT_LINE('  Change: ' || rec.quantity_change);
                END IF;
                DBMS_OUTPUT.PUT_LINE('  Last Updated: ' || TO_CHAR(rec.last_updated, 'YYYY-MM-DD HH24:MI:SS'));
                DBMS_OUTPUT.PUT_LINE('----------------------------------------');
            END IF;
        END LOOP;
        
    EXCEPTION
        WHEN OTHERS THEN
            DBMS_OUTPUT.PUT_LINE('Error in generate_stock_movement_report: ' || SQLERRM);
            RAISE;
    END generate_stock_movement_report;
    
    -- Procedure: Generate product performance report
    PROCEDURE generate_product_performance_report(p_category IN VARCHAR2 DEFAULT NULL) IS
    BEGIN
        DBMS_OUTPUT.PUT_LINE('=== Product Performance Report ===');
        DBMS_OUTPUT.PUT_LINE('Generated: ' || TO_CHAR(SYSDATE, 'YYYY-MM-DD HH24:MI:SS'));
        DBMS_OUTPUT.PUT_LINE('Category Filter: ' || NVL(p_category, 'ALL'));
        DBMS_OUTPUT.PUT_LINE('----------------------------------------');
        
        FOR rec IN (
            SELECT 
                product_id,
                product_name,
                category,
                total_sales,
                total_revenue,
                avg_daily_sales,
                stock_turnover,
                ROW_NUMBER() OVER (PARTITION BY category ORDER BY total_revenue DESC) AS rank_in_category,
                SUM(total_revenue) OVER (PARTITION BY category) AS category_total,
                RATIO_TO_REPORT(total_revenue) OVER (PARTITION BY category) * 100 AS category_percentage
            FROM (
                SELECT 
                    p.product_id,
                    p.product_name,
                    p.category,
                    SUM(s.quantity_sold) AS total_sales,
                    SUM(s.total_amount) AS total_revenue,
                    AVG(daily_sales.daily_qty) AS avg_daily_sales,
                    pkg_stock_management.get_stock_turnover_rate(p.product_id, 90) AS stock_turnover
                FROM products p
                LEFT JOIN sales s ON p.product_id = s.product_id 
                    AND s.sale_date >= SYSDATE - 90
                    AND s.sale_status = 'COMPLETED'
                LEFT JOIN (
                    SELECT product_id, sale_date, SUM(quantity_sold) AS daily_qty
                    FROM sales
                    WHERE sale_date >= SYSDATE - 90
                      AND sale_status = 'COMPLETED'
                    GROUP BY product_id, sale_date
                ) daily_sales ON p.product_id = daily_sales.product_id
                WHERE p.status = 'ACTIVE'
                  AND (p_category IS NULL OR p.category = p_category)
                GROUP BY p.product_id, p.product_name, p.category
            )
            ORDER BY category, total_revenue DESC
        ) LOOP
            DBMS_OUTPUT.PUT_LINE('Category: ' || rec.category);
            DBMS_OUTPUT.PUT_LINE('  Rank in Category: ' || rec.rank_in_category);
            DBMS_OUTPUT.PUT_LINE('  Product: ' || rec.product_name);
            DBMS_OUTPUT.PUT_LINE('  Total Sales: ' || NVL(rec.total_sales, 0));
            DBMS_OUTPUT.PUT_LINE('  Total Revenue: ' || TO_CHAR(NVL(rec.total_revenue, 0), '999,999,999.99'));
            DBMS_OUTPUT.PUT_LINE('  Category Share: ' || ROUND(rec.category_percentage, 2) || '%');
            DBMS_OUTPUT.PUT_LINE('  Stock Turnover: ' || ROUND(rec.stock_turnover, 2));
            DBMS_OUTPUT.PUT_LINE('----------------------------------------');
        END LOOP;
        
    EXCEPTION
        WHEN OTHERS THEN
            DBMS_OUTPUT.PUT_LINE('Error in generate_product_performance_report: ' || SQLERRM);
            RAISE;
    END generate_product_performance_report;
    
    -- Function: Get top products (returns ref cursor)
    FUNCTION get_top_products(p_limit IN NUMBER DEFAULT 10, p_days IN NUMBER DEFAULT 30) RETURN SYS_REFCURSOR IS
        v_cursor SYS_REFCURSOR;
    BEGIN
        OPEN v_cursor FOR
            SELECT *
            FROM (
                SELECT 
                    p.product_id,
                    p.product_name,
                    p.category,
                    SUM(s.quantity_sold) AS total_quantity,
                    SUM(s.total_amount) AS total_revenue,
                    ROW_NUMBER() OVER (ORDER BY SUM(s.total_amount) DESC) AS rank_position
                FROM products p
                JOIN sales s ON p.product_id = s.product_id
                WHERE s.sale_date >= SYSDATE - p_days
                  AND s.sale_status = 'COMPLETED'
                  AND p.status = 'ACTIVE'
                GROUP BY p.product_id, p.product_name, p.category
                ORDER BY total_revenue DESC
            )
            WHERE rank_position <= p_limit;
        
        RETURN v_cursor;
    END get_top_products;
    
    -- Function: Get sales trend (returns ref cursor)
    FUNCTION get_sales_trend(p_product_id IN NUMBER, p_days IN NUMBER DEFAULT 90) RETURN SYS_REFCURSOR IS
        v_cursor SYS_REFCURSOR;
    BEGIN
        OPEN v_cursor FOR
            SELECT 
                sale_date,
                daily_quantity,
                daily_revenue,
                SUM(daily_quantity) OVER (ORDER BY sale_date ROWS BETWEEN 6 PRECEDING AND CURRENT ROW) AS weekly_avg_qty,
                SUM(daily_revenue) OVER (ORDER BY sale_date ROWS BETWEEN 6 PRECEDING AND CURRENT ROW) AS weekly_avg_revenue,
                LAG(daily_quantity, 1) OVER (ORDER BY sale_date) AS prev_day_qty,
                LEAD(daily_quantity, 1) OVER (ORDER BY sale_date) AS next_day_qty
            FROM (
                SELECT 
                    sale_date,
                    SUM(quantity_sold) AS daily_quantity,
                    SUM(total_amount) AS daily_revenue
                FROM sales
                WHERE product_id = p_product_id
                  AND sale_date >= SYSDATE - p_days
                  AND sale_status = 'COMPLETED'
                GROUP BY sale_date
            )
            ORDER BY sale_date;
        
        RETURN v_cursor;
    END get_sales_trend;
    
END pkg_analytics;
/

-- =====================================================
-- End of Packages, Cursors, and Window Functions
-- =====================================================



