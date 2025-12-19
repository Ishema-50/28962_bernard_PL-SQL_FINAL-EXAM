-- =====================================================
-- Data Retrieval Queries
-- Project: Intelligent Stock Optimization and Auto Replenishment System
-- Student: ISHEMA MANZI Bernard (ID: 28962, Group D)
-- =====================================================

-- =====================================================
-- 1. Basic Retrieval Queries
-- =====================================================

-- Get all active products with current stock levels
SELECT 
    p.product_id,
    p.product_code,
    p.product_name,
    p.category,
    p.unit_price,
    p.min_stock_level,
    p.reorder_point,
    w.warehouse_name,
    s.current_quantity,
    s.available_quantity,
    s.last_updated
FROM products p
JOIN stock_levels s ON p.product_id = s.product_id
JOIN warehouses w ON s.warehouse_id = w.warehouse_id
WHERE p.status = 'ACTIVE'
  AND w.status = 'ACTIVE'
ORDER BY p.product_name, w.warehouse_name;

-- Get all pending restock alerts
SELECT 
    ra.alert_id,
    p.product_name,
    p.product_code,
    w.warehouse_name,
    ra.current_quantity,
    ra.min_stock_level,
    ra.alert_type,
    ra.alert_date,
    ra.status
FROM restock_alerts ra
JOIN products p ON ra.product_id = p.product_id
JOIN warehouses w ON ra.warehouse_id = w.warehouse_id
WHERE ra.status = 'PENDING'
ORDER BY ra.alert_date DESC;

-- Get supplier information with product count
SELECT 
    s.supplier_id,
    s.supplier_name,
    s.contact_person,
    s.email,
    s.phone,
    s.status,
    COUNT(p.product_id) AS product_count,
    SUM(CASE WHEN p.status = 'ACTIVE' THEN 1 ELSE 0 END) AS active_products
FROM suppliers s
LEFT JOIN products p ON s.supplier_id = p.supplier_id
GROUP BY s.supplier_id, s.supplier_name, s.contact_person, s.email, s.phone, s.status
ORDER BY s.supplier_name;

-- =====================================================
-- 2. Join Queries
-- =====================================================

-- Get sales with product and warehouse details
SELECT 
    s.sale_id,
    s.sale_date,
    p.product_name,
    p.category,
    w.warehouse_name,
    s.quantity_sold,
    s.unit_price,
    s.total_amount,
    s.customer_name,
    s.payment_method,
    s.sale_status
FROM sales s
JOIN products p ON s.product_id = p.product_id
JOIN warehouses w ON s.warehouse_id = w.warehouse_id
WHERE s.sale_status = 'COMPLETED'
ORDER BY s.sale_date DESC;

-- Get restock orders with supplier and product details
SELECT 
    ro.order_id,
    ro.order_number,
    s.supplier_name,
    p.product_name,
    w.warehouse_name,
    ro.quantity_ordered,
    ro.unit_cost,
    ro.total_cost,
    ro.order_date,
    ro.expected_delivery_date,
    ro.received_date,
    ro.order_status,
    ro.created_by
FROM restock_orders ro
JOIN suppliers s ON ro.supplier_id = s.supplier_id
JOIN products p ON ro.product_id = p.product_id
JOIN warehouses w ON ro.warehouse_id = w.warehouse_id
ORDER BY ro.order_date DESC;

-- Get low stock products with supplier information
SELECT 
    p.product_id,
    p.product_name,
    p.product_code,
    p.category,
    s.supplier_name,
    s.contact_person,
    s.email,
    s.phone,
    w.warehouse_name,
    st.current_quantity,
    p.min_stock_level,
    p.reorder_point,
    (p.min_stock_level - st.current_quantity) AS shortage
FROM products p
JOIN suppliers s ON p.supplier_id = s.supplier_id
JOIN stock_levels st ON p.product_id = st.product_id
JOIN warehouses w ON st.warehouse_id = w.warehouse_id
WHERE st.current_quantity <= p.min_stock_level
  AND p.status = 'ACTIVE'
ORDER BY shortage DESC;

-- =====================================================
-- 3. Aggregation Queries
-- =====================================================

-- Total sales by product category
SELECT 
    p.category,
    COUNT(DISTINCT s.sale_id) AS total_sales,
    SUM(s.quantity_sold) AS total_quantity_sold,
    SUM(s.total_amount) AS total_revenue,
    AVG(s.unit_price) AS avg_unit_price
FROM sales s
JOIN products p ON s.product_id = p.product_id
WHERE s.sale_status = 'COMPLETED'
GROUP BY p.category
ORDER BY total_revenue DESC;

-- Total stock value by warehouse
SELECT 
    w.warehouse_name,
    w.location,
    COUNT(DISTINCT s.product_id) AS product_count,
    SUM(s.current_quantity) AS total_quantity,
    SUM(s.current_quantity * p.cost_price) AS total_stock_value
FROM stock_levels s
JOIN warehouses w ON s.warehouse_id = w.warehouse_id
JOIN products p ON s.product_id = p.product_id
WHERE w.status = 'ACTIVE'
  AND p.status = 'ACTIVE'
GROUP BY w.warehouse_id, w.warehouse_name, w.location
ORDER BY total_stock_value DESC;

-- Sales summary by month
SELECT 
    TO_CHAR(s.sale_date, 'YYYY-MM') AS sale_month,
    COUNT(DISTINCT s.sale_id) AS total_transactions,
    SUM(s.quantity_sold) AS total_quantity,
    SUM(s.total_amount) AS total_revenue,
    AVG(s.total_amount) AS avg_transaction_value
FROM sales s
WHERE s.sale_status = 'COMPLETED'
GROUP BY TO_CHAR(s.sale_date, 'YYYY-MM')
ORDER BY sale_month DESC;

-- =====================================================
-- 4. Subquery Queries
-- =====================================================

-- Products that have never been sold
SELECT 
    p.product_id,
    p.product_name,
    p.category,
    p.unit_price,
    s.current_quantity
FROM products p
LEFT JOIN stock_levels s ON p.product_id = s.product_id
WHERE p.product_id NOT IN (
    SELECT DISTINCT product_id 
    FROM sales 
    WHERE sale_status = 'COMPLETED'
)
AND p.status = 'ACTIVE'
ORDER BY p.product_name;

-- Suppliers with no active orders
SELECT 
    s.supplier_id,
    s.supplier_name,
    s.contact_person,
    s.email,
    COUNT(p.product_id) AS product_count
FROM suppliers s
LEFT JOIN products p ON s.supplier_id = p.supplier_id
WHERE s.supplier_id NOT IN (
    SELECT DISTINCT supplier_id 
    FROM restock_orders 
    WHERE order_status IN ('PENDING', 'CONFIRMED', 'IN_TRANSIT')
)
AND s.status = 'ACTIVE'
GROUP BY s.supplier_id, s.supplier_name, s.contact_person, s.email
ORDER BY s.supplier_name;

-- Products with stock below reorder point
SELECT 
    p.product_id,
    p.product_name,
    p.category,
    w.warehouse_name,
    s.current_quantity,
    p.reorder_point,
    (p.reorder_point - s.current_quantity) AS reorder_quantity
FROM products p
JOIN stock_levels s ON p.product_id = s.product_id
JOIN warehouses w ON s.warehouse_id = w.warehouse_id
WHERE s.current_quantity <= p.reorder_point
  AND p.status = 'ACTIVE'
  AND s.current_quantity > 0  -- Exclude out of stock
ORDER BY reorder_quantity DESC;

-- =====================================================
-- 5. Complex Queries with Multiple Joins
-- =====================================================

-- Complete product information with all related data
SELECT 
    p.product_id,
    p.product_code,
    p.product_name,
    p.category,
    p.unit_price,
    p.cost_price,
    (p.unit_price - p.cost_price) AS profit_margin,
    s.supplier_name,
    s.contact_person AS supplier_contact,
    w.warehouse_name,
    st.current_quantity,
    st.available_quantity,
    p.min_stock_level,
    p.reorder_point,
    (SELECT COUNT(*) FROM sales WHERE product_id = p.product_id AND sale_status = 'COMPLETED') AS total_sales_count,
    (SELECT SUM(quantity_sold) FROM sales WHERE product_id = p.product_id AND sale_status = 'COMPLETED') AS total_quantity_sold,
    (SELECT COUNT(*) FROM restock_alerts WHERE product_id = p.product_id AND status = 'PENDING') AS pending_alerts
FROM products p
JOIN suppliers s ON p.supplier_id = s.supplier_id
JOIN stock_levels st ON p.product_id = st.product_id
JOIN warehouses w ON st.warehouse_id = w.warehouse_id
WHERE p.status = 'ACTIVE'
ORDER BY p.product_name, w.warehouse_name;

-- Warehouse performance summary
SELECT 
    w.warehouse_id,
    w.warehouse_name,
    w.location,
    w.manager_name,
    COUNT(DISTINCT st.product_id) AS products_in_stock,
    SUM(st.current_quantity) AS total_units,
    SUM(st.current_quantity * p.cost_price) AS total_stock_value,
    COUNT(DISTINCT s.sale_id) AS total_sales,
    SUM(s.total_amount) AS total_revenue,
    COUNT(DISTINCT ra.alert_id) AS total_alerts,
    COUNT(DISTINCT CASE WHEN ra.status = 'PENDING' THEN ra.alert_id END) AS pending_alerts
FROM warehouses w
LEFT JOIN stock_levels st ON w.warehouse_id = st.warehouse_id
LEFT JOIN products p ON st.product_id = p.product_id
LEFT JOIN sales s ON w.warehouse_id = s.warehouse_id AND s.sale_status = 'COMPLETED'
LEFT JOIN restock_alerts ra ON w.warehouse_id = ra.warehouse_id
WHERE w.status = 'ACTIVE'
GROUP BY w.warehouse_id, w.warehouse_name, w.location, w.manager_name
ORDER BY total_revenue DESC NULLS LAST;

-- =====================================================
-- End of Data Retrieval Queries
-- =====================================================



