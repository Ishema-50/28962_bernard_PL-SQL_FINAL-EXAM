# Dashboard Specifications

## Intelligent Stock Optimization and Auto Replenishment System

**Student:** ISHEMA MANZI Bernard (ID: 28962, Group D)  
**Date:** December 2025

---

## 1. Executive Summary Dashboard

### 1.1 Purpose
Provide high-level business overview for executives and senior management.

### 1.2 Layout

```
┌─────────────────────────────────────────────────────────────┐
│  EXECUTIVE DASHBOARD - Intelligent Stock Optimization      │
│  Last Updated: [Current Date/Time]                         │
└─────────────────────────────────────────────────────────────┘

┌──────────────┐  ┌──────────────┐  ┌──────────────┐  ┌──────────────┐
│ Total Revenue│  │Inventory Value│  │Pending Alerts│  │Active Products│
│  [Amount]    │  │   [Amount]    │  │    [Count]   │  │    [Count]   │
│  ↑ 15% MoM   │  │  [Warehouses] │  │  [Critical]  │  │  [Categories]│
└──────────────┘  └──────────────┘  └──────────────┘  └──────────────┘

┌──────────────────────────────────────┐  ┌──────────────────────────┐
│  Sales Trend (Last 30 Days)           │  │  Top 5 Products by Revenue│
│  [Line Chart]                        │  │  [Bar Chart]              │
│  - Daily Revenue                     │  │  1. Product A - [Amount]  │
│  - 7-Day Moving Average              │  │  2. Product B - [Amount]  │
│                                       │  │  3. Product C - [Amount]  │
│                                       │  │  4. Product D - [Amount]  │
│                                       │  │  5. Product E - [Amount]  │
└──────────────────────────────────────┘  └──────────────────────────┘

┌──────────────────────────────────────┐  ┌──────────────────────────┐
│  Alert Status Summary                 │  │  Warehouse Performance   │
│  [Pie Chart]                          │  │  [Table]                 │
│  - Pending: [Count]                   │  │  Warehouse | Stock Value │
│  - Processed: [Count]                 │  │  WH-001    | [Amount]   │
│  - Resolved: [Count]                 │  │  WH-002    | [Amount]   │
│                                       │  │  ...                     │
└──────────────────────────────────────┘  └──────────────────────────┘
```

### 1.3 Data Sources

- **Total Revenue:** `SELECT SUM(total_amount) FROM sales WHERE sale_date >= TRUNC(SYSDATE, 'MM')`
- **Inventory Value:** `SELECT calculate_total_stock_value() FROM dual`
- **Pending Alerts:** `SELECT COUNT(*) FROM restock_alerts WHERE status = 'PENDING'`
- **Active Products:** `SELECT COUNT(*) FROM products WHERE status = 'ACTIVE'`
- **Sales Trend:** Analytics query with window functions
- **Top Products:** Ranking query with ROW_NUMBER()

### 1.4 Update Frequency
Daily (automated refresh)

---

## 2. Inventory Management Dashboard

### 2.1 Purpose
Monitor stock levels, alerts, and replenishment needs for inventory managers.

### 2.2 Layout

```
┌─────────────────────────────────────────────────────────────┐
│  INVENTORY MANAGEMENT DASHBOARD                            │
│  Warehouse: [All / Select Warehouse]  |  Category: [All]    │
└─────────────────────────────────────────────────────────────┘

┌──────────────┐  ┌──────────────┐  ┌──────────────┐  ┌──────────────┐
│ Low Stock    │  │Out of Stock  │  │Stock Value   │  │Reorder Needs │
│   [Count]    │  │   [Count]    │  │  [Amount]    │  │   [Count]    │
└──────────────┘  └──────────────┘  └──────────────┘  └──────────────┘

┌──────────────────────────────────────┐  ┌──────────────────────────┐
│  Critical Alerts (Top 10)            │  │  Stock Levels by Category│
│  [Table]                             │  │  [Bar Chart]             │
│  Product | Warehouse | Qty | Min    │  │  - Electronics: [Value]   │
│  Prod A  | WH-001    | 5   | 20     │  │  - Food: [Value]         │
│  Prod B  | WH-002    | 0   | 15     │  │  - Textiles: [Value]    │
│  ...                                 │  │  ...                     │
└──────────────────────────────────────┘  └──────────────────────────┘

┌──────────────────────────────────────┐  ┌──────────────────────────┐
│  Stock Movement Trend                 │  │  Reorder Recommendations│
│  [Line Chart]                        │  │  [Table]                 │
│  - Product A: [Trend Line]           │  │  Product | Qty Needed   │
│  - Product B: [Trend Line]           │  │  Prod X  | 100 units      │
│  - Product C: [Trend Line]           │  │  Prod Y  | 50 units      │
│                                       │  │  ...                     │
└──────────────────────────────────────┘  └──────────────────────────┘

┌─────────────────────────────────────────────────────────────┐
│  Stock Turnover Analysis                                      │
│  [Table with RANK()]                                         │
│  Product | Category | Turnover Rate | Rank                   │
│  Prod A  | Elect.   | 2.5          | 1                      │
│  Prod B  | Food     | 1.8          | 2                      │
│  ...                                                         │
└─────────────────────────────────────────────────────────────┘
```

### 2.3 Data Sources

- **Low Stock:** `SELECT COUNT(*) FROM restock_alerts WHERE alert_type IN ('LOW_STOCK', 'REORDER_POINT') AND status = 'PENDING'`
- **Out of Stock:** `SELECT COUNT(*) FROM restock_alerts WHERE alert_type = 'OUT_OF_STOCK' AND status = 'PENDING'`
- **Critical Alerts:** Query with ROW_NUMBER() ranking
- **Stock Movement:** Analytics query with LAG() function
- **Stock Turnover:** Package function `pkg_stock_management.get_stock_turnover_rate()`

### 2.4 Update Frequency
Real-time (on-demand refresh)

---

## 3. Sales Performance Dashboard

### 3.1 Purpose
Analyze sales trends, product performance, and revenue metrics.

### 3.2 Layout

```
┌─────────────────────────────────────────────────────────────┐
│  SALES PERFORMANCE DASHBOARD                                │
│  Period: [Last 30 Days / Custom Range]                     │
└─────────────────────────────────────────────────────────────┘

┌──────────────┐  ┌──────────────┐  ┌──────────────┐  ┌──────────────┐
│ Total Revenue│  │Transactions  │  │Avg Trans Value│ │Growth Rate   │
│  [Amount]   │  │    [Count]    │  │   [Amount]   │  │    [%]       │
│  ↑ 12%       │  │  [Daily Avg] │  │  ↑ 5%        │  │  ↑ 8% MoM    │
└──────────────┘  └──────────────┘  └──────────────┘  └──────────────┘

┌──────────────────────────────────────┐  ┌──────────────────────────┐
│  Revenue Trend (Last 90 Days)        │  │  Top 10 Products         │
│  [Line Chart with Moving Avg]        │  │  [Bar Chart]             │
│  - Daily Revenue                     │  │  1. Product A            │
│  - 7-Day Moving Average               │  │  2. Product B            │
│  - 30-Day Moving Average             │  │  ...                     │
│                                       │  │                          │
└──────────────────────────────────────┘  └──────────────────────────┘

┌──────────────────────────────────────┐  ┌──────────────────────────┐
│  Revenue by Category                  │  │  Sales Forecast (30 Days)│
│  [Pie Chart]                          │  │  [Line Chart]             │
│  - Electronics: 45%                  │  │  - Historical            │
│  - Food: 25%                         │  │  - Forecast               │
│  - Textiles: 20%                     │  │  - Confidence Interval  │
│  - Others: 10%                       │  │                          │
└──────────────────────────────────────┘  └──────────────────────────┘

┌─────────────────────────────────────────────────────────────┐
│  Product Performance Ranking                                 │
│  [Table with DENSE_RANK()]                                  │
│  Rank | Product | Category | Revenue | Qty | Margin %       │
│  1    | Prod A  | Elect.   | [Amt]   | [Q] | 35%            │
│  2    | Prod B  | Food    | [Amt]   | [Q] | 28%            │
│  ...                                                         │
└─────────────────────────────────────────────────────────────┘
```

### 3.3 Data Sources

- **Revenue Metrics:** Aggregation queries with window functions
- **Revenue Trend:** Time series query with LAG() and moving averages
- **Top Products:** Ranking query with ROW_NUMBER(), RANK(), DENSE_RANK()
- **Category Revenue:** GROUP BY with RATIO_TO_REPORT()
- **Sales Forecast:** Function `get_sales_forecast()`

### 3.4 Update Frequency
Daily

---

## 4. Supplier Performance Dashboard

### 4.1 Purpose
Monitor supplier performance, delivery metrics, and order status.

### 4.2 Layout

```
┌─────────────────────────────────────────────────────────────┐
│  SUPPLIER PERFORMANCE DASHBOARD                             │
│  Supplier: [All / Select Supplier]                          │
└─────────────────────────────────────────────────────────────┘

┌──────────────┐  ┌──────────────┐  ┌──────────────┐  ┌──────────────┐
│Avg Delivery  │  │On-Time Rate   │  │Pending Orders│  │Performance    │
│   [Days]    │  │     [%]       │  │   [Count]    │  │  Score        │
│  Target: 7  │  │  Target: 90% │  │  [Urgent]    │  │  [Score/100]  │
└──────────────┘  └──────────────┘  └──────────────┘  └──────────────┘

┌──────────────────────────────────────┐  ┌──────────────────────────┐
│  Supplier Performance Ranking         │  │  Delivery Time Trend      │
│  [Bar Chart]                          │  │  [Line Chart]             │
│  1. Supplier A - [Score]              │  │  - Supplier A: [Trend]   │
│  2. Supplier B - [Score]              │  │  - Supplier B: [Trend]   │
│  3. Supplier C - [Score]              │  │  - Average: [Trend]      │
│  ...                                  │  │                          │
└──────────────────────────────────────┘  └──────────────────────────┘

┌──────────────────────────────────────┐  ┌──────────────────────────┐
│  Order Status Summary                 │  │  Pending Orders Detail   │
│  [Pie Chart]                          │  │  [Table]                 │
│  - Pending: [Count]                   │  │  Order | Supplier | Days│
│  - Confirmed: [Count]                 │  │  RO-001 | Supp A | 3    │
│  - In Transit: [Count]                │  │  RO-002 | Supp B | 5    │
│  - Delivered: [Count]                 │  │  ...                     │
└──────────────────────────────────────┘  └──────────────────────────┘

┌─────────────────────────────────────────────────────────────┐
│  Supplier Details Table                                      │
│  [Table with Window Functions]                              │
│  Supplier | Orders | Delivered | Avg Days | On-Time | Score│
│  Supp A   | 50     | 48       | 6.2      | 92%     | 85   │
│  Supp B   | 35     | 33       | 7.8      | 88%     | 78   │
│  ...                                                         │
└─────────────────────────────────────────────────────────────┘
```

### 4.3 Data Sources

- **Performance Metrics:** Function `get_supplier_performance_score()`
- **Delivery Time:** Aggregation with AVG() and window functions
- **On-Time Rate:** Calculation with CASE statements
- **Order Status:** GROUP BY queries
- **Ranking:** ROW_NUMBER() OVER (ORDER BY performance_score DESC)

### 4.4 Update Frequency
Daily

---

## 5. Audit & Compliance Dashboard

### 5.1 Purpose
Monitor system operations, denied operations, and compliance metrics.

### 5.2 Layout

```
┌─────────────────────────────────────────────────────────────┐
│  AUDIT & COMPLIANCE DASHBOARD                               │
│  Date Range: [Last 7 Days / Custom]                        │
└─────────────────────────────────────────────────────────────┘

┌──────────────┐  ┌──────────────┐  ┌──────────────┐  ┌──────────────┐
│Total Operations│ │Denied Ops   │  │Success Rate  │  │Unique Users  │
│    [Count]    │  │   [Count]    │  │     [%]      │  │   [Count]    │
│  [Today]      │  │  [Today]    │  │  [Target:95%]│  │  [Active]    │
└──────────────┘  └──────────────┘  └──────────────┘  └──────────────┘

┌──────────────────────────────────────┐  ┌──────────────────────────┐
│  Operations by Day (Last 30 Days)    │  │  Denied Operations by Type│
│  [Line Chart]                        │  │  [Bar Chart]             │
│  - Successful: [Line]                │  │  - INSERT: [Count]       │
│  - Denied: [Line]                    │  │  - UPDATE: [Count]       │
│  - Total: [Line]                     │  │  - DELETE: [Count]       │
└──────────────────────────────────────┘  └──────────────────────────┘

┌──────────────────────────────────────┐  ┌──────────────────────────┐
│  Denied Operations by Day of Week    │  │  Recent Denied Operations │
│  [Bar Chart]                          │  │  [Table]                 │
│  Monday: [Count]                      │  │  Date | Table | Type |User│
│  Tuesday: [Count]                     │  │  ...  | ...   | ...  | ...│
│  ...                                  │  │                          │
└──────────────────────────────────────┘  └──────────────────────────┘

┌─────────────────────────────────────────────────────────────┐
│  Operations by Table                                          │
│  [Table with Aggregations]                                    │
│  Table        | Inserts | Updates | Deletes | Denied | Total │
│  STOCK_LEVELS | 150     | 200     | 10      | 45     | 405   │
│  SALES        | 500     | 50      | 5       | 120    | 675   │
│  ...                                                          │
└─────────────────────────────────────────────────────────────┘
```

### 5.3 Data Sources

- **Audit Metrics:** Aggregation queries on audit_log table
- **Operations by Day:** Time series with window functions
- **Denied Operations:** Filtered queries with GROUP BY
- **Day of Week Analysis:** TO_CHAR() with grouping
- **Table Statistics:** Aggregation by table_name

### 5.4 Update Frequency
Real-time (on-demand refresh)

---

## 6. Dashboard Implementation Notes

### 6.1 Technology Stack (Future)

- **BI Tool:** Tableau, Power BI, or Oracle Analytics Cloud
- **Data Source:** Oracle Database via ODBC/JDBC
- **Refresh:** Scheduled or real-time
- **Export:** PDF, Excel, CSV

### 6.2 Current Implementation

- **SQL Queries:** All dashboard queries available in `queries/analytics_queries.sql`
- **Functions:** KPI calculations in PL/SQL packages
- **Window Functions:** Ranking and trend analysis implemented
- **Manual Execution:** Run queries in SQL Developer or similar tool

### 6.3 Future Enhancements

- Interactive filtering
- Drill-down capabilities
- Automated email reports
- Mobile-responsive design
- Real-time data streaming

---

**End of Dashboard Specifications**



