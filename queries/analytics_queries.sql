-- =====================================================
-- Analytics Queries with Window Functions
-- Project: Intelligent Stock Optimization and Auto Replenishment System
-- Student: ISHEMA MANZI Bernard (ID: 28962, Group D)
-- =====================================================

-- =====================================================
-- 1. Sales Ranking with Window Functions
-- =====================================================

-- Top products by revenue with ranking
SELECT 
    product_id,
    product_name,
    category,
    total_revenue,
    total_quantity,
    ROW_NUMBER() OVER (ORDER BY total_revenue DESC) AS rank_by_revenue,
    RANK() OVER (ORDER BY total_revenue DESC) AS rank_with_ties,
    DENSE_RANK() OVER (ORDER BY total_revenue DESC) AS dense_rank_value,
    PERCENT_RANK() OVER (ORDER BY total_revenue DESC) * 100 AS percentile_rank,
    CUME_DIST() OVER (ORDER BY total_revenue DESC) * 100 AS cumulative_distribution
FROM (
    SELECT 
        p.product_id,
        p.product_name,
        p.category,
        SUM(s.total_amount) AS total_revenue,
        SUM(s.quantity_sold) AS total_quantity
    FROM sales s
    JOIN products p ON s.product_id = p.product_id
    WHERE s.sale_status = 'COMPLETED'
      AND s.sale_date >= SYSDATE - 90
    GROUP BY p.product_id, p.product_name, p.category
)
ORDER BY total_revenue DESC;

-- Sales ranking by category
SELECT 
    product_id,
    product_name,
    category,
    total_revenue,
    ROW_NUMBER() OVER (PARTITION BY category ORDER BY total_revenue DESC) AS rank_in_category,
    SUM(total_revenue) OVER (PARTITION BY category) AS category_total_revenue,
    RATIO_TO_REPORT(total_revenue) OVER (PARTITION BY category) * 100 AS category_percentage
FROM (
    SELECT 
        p.product_id,
        p.product_name,
        p.category,
        SUM(s.total_amount) AS total_revenue
    FROM sales s
    JOIN products p ON s.product_id = p.product_id
    WHERE s.sale_status = 'COMPLETED'
    GROUP BY p.product_id, p.product_name, p.category
)
ORDER BY category, total_revenue DESC;

-- =====================================================
-- 2. Stock Movement Analysis with LAG/LEAD
-- =====================================================

-- Stock level changes over time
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
    last_updated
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
    WHERE p.status = 'ACTIVE'
)
ORDER BY product_id, warehouse_id, last_updated DESC;

-- Daily sales trend with moving averages
SELECT 
    sale_date,
    daily_quantity,
    daily_revenue,
    AVG(daily_quantity) OVER (
        ORDER BY sale_date 
        ROWS BETWEEN 6 PRECEDING AND CURRENT ROW
    ) AS weekly_avg_quantity,
    AVG(daily_revenue) OVER (
        ORDER BY sale_date 
        ROWS BETWEEN 6 PRECEDING AND CURRENT ROW
    ) AS weekly_avg_revenue,
    SUM(daily_quantity) OVER (
        ORDER BY sale_date 
        ROWS BETWEEN 6 PRECEDING AND CURRENT ROW
    ) AS weekly_total_quantity,
    LAG(daily_quantity, 1) OVER (ORDER BY sale_date) AS prev_day_quantity,
    LEAD(daily_quantity, 1) OVER (ORDER BY sale_date) AS next_day_quantity,
    daily_quantity - LAG(daily_quantity, 1) OVER (ORDER BY sale_date) AS day_over_day_change
FROM (
    SELECT 
        sale_date,
        SUM(quantity_sold) AS daily_quantity,
        SUM(total_amount) AS daily_revenue
    FROM sales
    WHERE sale_status = 'COMPLETED'
      AND sale_date >= SYSDATE - 90
    GROUP BY sale_date
)
ORDER BY sale_date;

-- =====================================================
-- 3. Product Performance Analysis
-- =====================================================

-- Product performance with window functions
SELECT 
    product_id,
    product_name,
    category,
    total_sales,
    total_revenue,
    avg_unit_price,
    ROW_NUMBER() OVER (PARTITION BY category ORDER BY total_revenue DESC) AS category_rank,
    SUM(total_revenue) OVER (PARTITION BY category) AS category_total,
    RATIO_TO_REPORT(total_revenue) OVER (PARTITION BY category) * 100 AS category_share_pct,
    SUM(total_revenue) OVER () AS grand_total,
    RATIO_TO_REPORT(total_revenue) OVER () * 100 AS overall_share_pct
FROM (
    SELECT 
        p.product_id,
        p.product_name,
        p.category,
        SUM(s.quantity_sold) AS total_sales,
        SUM(s.total_amount) AS total_revenue,
        AVG(s.unit_price) AS avg_unit_price
    FROM sales s
    JOIN products p ON s.product_id = p.product_id
    WHERE s.sale_status = 'COMPLETED'
    GROUP BY p.product_id, p.product_name, p.category
)
ORDER BY category, total_revenue DESC;

-- Stock turnover analysis
SELECT 
    p.product_id,
    p.product_name,
    p.category,
    s.current_quantity,
    p.min_stock_level,
    p.reorder_point,
    total_sold_90_days,
    CASE 
        WHEN s.current_quantity > 0 THEN 
            ROUND(total_sold_90_days / s.current_quantity, 2)
        ELSE 0 
    END AS turnover_rate,
    ROW_NUMBER() OVER (ORDER BY 
        CASE 
            WHEN s.current_quantity > 0 THEN 
                total_sold_90_days / s.current_quantity
            ELSE 0 
        END DESC
    ) AS turnover_rank
FROM products p
JOIN stock_levels s ON p.product_id = s.product_id
LEFT JOIN (
    SELECT 
        product_id,
        SUM(quantity_sold) AS total_sold_90_days
    FROM sales
    WHERE sale_date >= SYSDATE - 90
      AND sale_status = 'COMPLETED'
    GROUP BY product_id
) sales_data ON p.product_id = sales_data.product_id
WHERE p.status = 'ACTIVE'
ORDER BY turnover_rate DESC NULLS LAST;

-- =====================================================
-- 4. Warehouse Performance Analysis
-- =====================================================

-- Warehouse performance with aggregations
SELECT 
    w.warehouse_id,
    w.warehouse_name,
    w.location,
    total_products,
    total_stock_value,
    total_sales_count,
    total_revenue,
    RANK() OVER (ORDER BY total_revenue DESC) AS revenue_rank,
    DENSE_RANK() OVER (ORDER BY total_stock_value DESC) AS stock_value_rank,
    RATIO_TO_REPORT(total_revenue) OVER () * 100 AS revenue_share_pct
FROM (
    SELECT 
        w.warehouse_id,
        w.warehouse_name,
        w.location,
        COUNT(DISTINCT st.product_id) AS total_products,
        SUM(st.current_quantity * p.cost_price) AS total_stock_value,
        COUNT(DISTINCT s.sale_id) AS total_sales_count,
        SUM(s.total_amount) AS total_revenue
    FROM warehouses w
    LEFT JOIN stock_levels st ON w.warehouse_id = st.warehouse_id
    LEFT JOIN products p ON st.product_id = p.product_id
    LEFT JOIN sales s ON w.warehouse_id = s.warehouse_id 
        AND s.sale_status = 'COMPLETED'
    WHERE w.status = 'ACTIVE'
    GROUP BY w.warehouse_id, w.warehouse_name, w.location
)
ORDER BY total_revenue DESC NULLS LAST;

-- =====================================================
-- 5. Supplier Performance Analysis
-- =====================================================

-- Supplier performance with window functions
SELECT 
    s.supplier_id,
    s.supplier_name,
    total_products,
    total_orders,
    delivered_orders,
    avg_delivery_days,
    on_time_rate,
    ROW_NUMBER() OVER (ORDER BY on_time_rate DESC, delivered_orders DESC) AS performance_rank,
    RANK() OVER (ORDER BY total_orders DESC) AS order_volume_rank
FROM (
    SELECT 
        s.supplier_id,
        s.supplier_name,
        COUNT(DISTINCT p.product_id) AS total_products,
        COUNT(DISTINCT ro.order_id) AS total_orders,
        COUNT(DISTINCT CASE WHEN ro.order_status = 'DELIVERED' THEN ro.order_id END) AS delivered_orders,
        AVG(CASE 
            WHEN ro.received_date IS NOT NULL 
            THEN ro.received_date - ro.order_date 
            ELSE NULL 
        END) AS avg_delivery_days,
        CASE 
            WHEN COUNT(DISTINCT CASE WHEN ro.order_status = 'DELIVERED' THEN ro.order_id END) > 0
            THEN ROUND(
                COUNT(DISTINCT CASE 
                    WHEN ro.order_status = 'DELIVERED' 
                    AND (ro.received_date - ro.order_date) <= 7 
                    THEN ro.order_id 
                END) * 100.0 / 
                COUNT(DISTINCT CASE WHEN ro.order_status = 'DELIVERED' THEN ro.order_id END),
                2
            )
            ELSE 0 
        END AS on_time_rate
    FROM suppliers s
    LEFT JOIN products p ON s.supplier_id = p.supplier_id
    LEFT JOIN restock_orders ro ON s.supplier_id = ro.supplier_id
    WHERE s.status = 'ACTIVE'
    GROUP BY s.supplier_id, s.supplier_name
)
ORDER BY performance_rank;

-- =====================================================
-- 6. Time Series Analysis
-- =====================================================

-- Monthly sales trend with year-over-year comparison
SELECT 
    sale_month,
    total_revenue,
    total_quantity,
    LAG(total_revenue, 1) OVER (ORDER BY sale_month) AS prev_month_revenue,
    total_revenue - LAG(total_revenue, 1) OVER (ORDER BY sale_month) AS month_over_month_change,
    ROUND(
        ((total_revenue - LAG(total_revenue, 1) OVER (ORDER BY sale_month)) / 
         NULLIF(LAG(total_revenue, 1) OVER (ORDER BY sale_month), 0)) * 100,
        2
    ) AS mom_growth_pct,
    AVG(total_revenue) OVER (
        ORDER BY sale_month 
        ROWS BETWEEN 2 PRECEDING AND CURRENT ROW
    ) AS three_month_avg_revenue
FROM (
    SELECT 
        TO_CHAR(sale_date, 'YYYY-MM') AS sale_month,
        SUM(total_amount) AS total_revenue,
        SUM(quantity_sold) AS total_quantity
    FROM sales
    WHERE sale_status = 'COMPLETED'
    GROUP BY TO_CHAR(sale_date, 'YYYY-MM')
)
ORDER BY sale_month;

-- =====================================================
-- 7. Alert Analysis
-- =====================================================

-- Alert trends with window functions
SELECT 
    alert_type,
    alert_date,
    COUNT(*) AS alert_count,
    SUM(COUNT(*)) OVER (PARTITION BY alert_type ORDER BY alert_date) AS cumulative_alerts,
    AVG(COUNT(*)) OVER (
        PARTITION BY alert_type 
        ORDER BY alert_date 
        ROWS BETWEEN 6 PRECEDING AND CURRENT ROW
    ) AS weekly_avg_alerts,
    LAG(COUNT(*), 1) OVER (PARTITION BY alert_type ORDER BY alert_date) AS prev_day_count
FROM restock_alerts
WHERE alert_date >= SYSDATE - 90
GROUP BY alert_type, alert_date
ORDER BY alert_type, alert_date;

-- =====================================================
-- End of Analytics Queries
-- =====================================================



