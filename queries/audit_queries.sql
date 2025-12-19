-- =====================================================
-- Audit Log Queries
-- Project: Intelligent Stock Optimization and Auto Replenishment System
-- Student: ISHEMA MANZI Bernard (ID: 28962, Group D)
-- =====================================================

-- =====================================================
-- 1. Basic Audit Log Queries
-- =====================================================

-- View all audit log entries
SELECT 
    audit_id,
    table_name,
    operation_type,
    record_id,
    user_name,
    operation_date,
    operation_status,
    error_message
FROM audit_log
ORDER BY operation_date DESC;

-- Count operations by status
SELECT 
    operation_status,
    COUNT(*) AS operation_count,
    COUNT(DISTINCT table_name) AS tables_affected,
    COUNT(DISTINCT user_name) AS users_involved
FROM audit_log
GROUP BY operation_status
ORDER BY operation_count DESC;

-- =====================================================
-- 2. Denied Operations Analysis
-- =====================================================

-- All denied operations (weekday/holiday restrictions)
SELECT 
    audit_id,
    table_name,
    operation_type,
    record_id,
    user_name,
    operation_date,
    error_message,
    TO_CHAR(operation_date, 'DY') AS day_of_week,
    CASE 
        WHEN TO_NUMBER(TO_CHAR(operation_date, 'D')) BETWEEN 2 AND 6 THEN 'Weekday'
        ELSE 'Weekend'
    END AS day_type
FROM audit_log
WHERE operation_status = 'DENIED'
ORDER BY operation_date DESC;

-- Denied operations by table
SELECT 
    table_name,
    operation_type,
    COUNT(*) AS denied_count,
    MIN(operation_date) AS first_denial,
    MAX(operation_date) AS last_denial
FROM audit_log
WHERE operation_status = 'DENIED'
GROUP BY table_name, operation_type
ORDER BY denied_count DESC;

-- Denied operations by day of week
SELECT 
    TO_CHAR(operation_date, 'DY') AS day_of_week,
    TO_NUMBER(TO_CHAR(operation_date, 'D')) AS day_number,
    COUNT(*) AS denied_count,
    COUNT(DISTINCT user_name) AS unique_users,
    COUNT(DISTINCT table_name) AS tables_affected
FROM audit_log
WHERE operation_status = 'DENIED'
GROUP BY TO_CHAR(operation_date, 'DY'), TO_NUMBER(TO_CHAR(operation_date, 'D'))
ORDER BY day_number;

-- =====================================================
-- 3. Successful Operations Analysis
-- =====================================================

-- Successful operations summary
SELECT 
    table_name,
    operation_type,
    COUNT(*) AS success_count,
    COUNT(DISTINCT user_name) AS unique_users,
    MIN(operation_date) AS first_operation,
    MAX(operation_date) AS last_operation
FROM audit_log
WHERE operation_status = 'SUCCESS'
GROUP BY table_name, operation_type
ORDER BY table_name, operation_type;

-- Operations by user
SELECT 
    user_name,
    COUNT(*) AS total_operations,
    SUM(CASE WHEN operation_status = 'SUCCESS' THEN 1 ELSE 0 END) AS successful_ops,
    SUM(CASE WHEN operation_status = 'DENIED' THEN 1 ELSE 0 END) AS denied_ops,
    ROUND(
        SUM(CASE WHEN operation_status = 'SUCCESS' THEN 1 ELSE 0 END) * 100.0 / 
        NULLIF(COUNT(*), 0),
        2
    ) AS success_rate_pct
FROM audit_log
GROUP BY user_name
ORDER BY total_operations DESC;

-- =====================================================
-- 4. Time-based Analysis
-- =====================================================

-- Operations by hour of day
SELECT 
    TO_CHAR(operation_date, 'HH24') AS hour_of_day,
    COUNT(*) AS operation_count,
    SUM(CASE WHEN operation_status = 'SUCCESS' THEN 1 ELSE 0 END) AS successful,
    SUM(CASE WHEN operation_status = 'DENIED' THEN 1 ELSE 0 END) AS denied
FROM audit_log
GROUP BY TO_CHAR(operation_date, 'HH24')
ORDER BY hour_of_day;

-- Operations by date
SELECT 
    TRUNC(operation_date) AS operation_date,
    COUNT(*) AS total_operations,
    SUM(CASE WHEN operation_status = 'SUCCESS' THEN 1 ELSE 0 END) AS successful,
    SUM(CASE WHEN operation_status = 'DENIED' THEN 1 ELSE 0 END) AS denied,
    COUNT(DISTINCT table_name) AS tables_affected,
    COUNT(DISTINCT user_name) AS unique_users
FROM audit_log
GROUP BY TRUNC(operation_date)
ORDER BY operation_date DESC;

-- Daily operation trends with window functions
SELECT 
    operation_date,
    total_operations,
    successful_ops,
    denied_ops,
    LAG(total_operations, 1) OVER (ORDER BY operation_date) AS prev_day_ops,
    total_operations - LAG(total_operations, 1) OVER (ORDER BY operation_date) AS day_over_day_change,
    AVG(total_operations) OVER (
        ORDER BY operation_date 
        ROWS BETWEEN 6 PRECEDING AND CURRENT ROW
    ) AS weekly_avg_operations
FROM (
    SELECT 
        TRUNC(operation_date) AS operation_date,
        COUNT(*) AS total_operations,
        SUM(CASE WHEN operation_status = 'SUCCESS' THEN 1 ELSE 0 END) AS successful_ops,
        SUM(CASE WHEN operation_status = 'DENIED' THEN 1 ELSE 0 END) AS denied_ops
    FROM audit_log
    GROUP BY TRUNC(operation_date)
)
ORDER BY operation_date DESC;

-- =====================================================
-- 5. Table-specific Audit Analysis
-- =====================================================

-- Audit summary by table
SELECT 
    table_name,
    COUNT(*) AS total_operations,
    SUM(CASE WHEN operation_type = 'INSERT' THEN 1 ELSE 0 END) AS inserts,
    SUM(CASE WHEN operation_type = 'UPDATE' THEN 1 ELSE 0 END) AS updates,
    SUM(CASE WHEN operation_type = 'DELETE' THEN 1 ELSE 0 END) AS deletes,
    SUM(CASE WHEN operation_status = 'SUCCESS' THEN 1 ELSE 0 END) AS successful,
    SUM(CASE WHEN operation_status = 'DENIED' THEN 1 ELSE 0 END) AS denied,
    MIN(operation_date) AS first_operation,
    MAX(operation_date) AS last_operation
FROM audit_log
GROUP BY table_name
ORDER BY total_operations DESC;

-- Recent operations on specific tables
SELECT 
    audit_id,
    table_name,
    operation_type,
    record_id,
    user_name,
    operation_date,
    operation_status,
    CASE 
        WHEN LENGTH(error_message) > 50 THEN SUBSTR(error_message, 1, 50) || '...'
        ELSE error_message
    END AS error_preview
FROM audit_log
WHERE table_name IN ('STOCK_LEVELS', 'SALES', 'RESTOCK_ORDERS', 'PRODUCTS')
ORDER BY operation_date DESC
FETCH FIRST 50 ROWS ONLY;

-- =====================================================
-- 6. Security and Compliance Queries
-- =====================================================

-- All denied operations with full details
SELECT 
    a.audit_id,
    a.table_name,
    a.operation_type,
    a.record_id,
    a.user_name,
    a.operation_date,
    a.error_message,
    a.old_values,
    a.new_values,
    a.session_id
FROM audit_log a
WHERE a.operation_status = 'DENIED'
ORDER BY a.operation_date DESC;

-- Operations outside business hours (if needed)
SELECT 
    audit_id,
    table_name,
    operation_type,
    user_name,
    operation_date,
    TO_CHAR(operation_date, 'HH24:MI:SS') AS operation_time,
    CASE 
        WHEN TO_NUMBER(TO_CHAR(operation_date, 'HH24')) < 8 OR 
             TO_NUMBER(TO_CHAR(operation_date, 'HH24')) >= 18 
        THEN 'Outside Business Hours'
        ELSE 'Business Hours'
    END AS time_category
FROM audit_log
WHERE operation_status = 'SUCCESS'
ORDER BY operation_date DESC;

-- =====================================================
-- 7. Audit Log Statistics
-- =====================================================

-- Overall audit statistics
SELECT 
    'Total Operations' AS metric,
    COUNT(*) AS value
FROM audit_log
UNION ALL
SELECT 
    'Successful Operations',
    SUM(CASE WHEN operation_status = 'SUCCESS' THEN 1 ELSE 0 END)
FROM audit_log
UNION ALL
SELECT 
    'Denied Operations',
    SUM(CASE WHEN operation_status = 'DENIED' THEN 1 ELSE 0 END)
FROM audit_log
UNION ALL
SELECT 
    'Unique Users',
    COUNT(DISTINCT user_name)
FROM audit_log
UNION ALL
SELECT 
    'Tables Monitored',
    COUNT(DISTINCT table_name)
FROM audit_log
UNION ALL
SELECT 
    'Date Range (Days)',
    ROUND(MAX(operation_date) - MIN(operation_date))
FROM audit_log;

-- =====================================================
-- End of Audit Queries
-- =====================================================



