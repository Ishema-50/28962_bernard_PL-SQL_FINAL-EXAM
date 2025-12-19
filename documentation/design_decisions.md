# Design Decisions

## Intelligent Stock Optimization and Auto Replenishment System

**Student:** ISHEMA MANZI Bernard (ID: 28962, Group D)  
**Date:** December 2025

---

## 1. Database Design Decisions

### 1.1 Normalization Approach

**Decision:** Implement 3NF (Third Normal Form) normalization

**Rationale:**
- Eliminates data redundancy
- Ensures data integrity
- Reduces update anomalies
- Maintains referential integrity

**Implementation:**
- Separate tables for suppliers, products, warehouses
- Stock levels as fact table with foreign keys
- Sales as transaction table
- No denormalization for performance (can be added later if needed)

### 1.2 Primary Key Strategy

**Decision:** Use NUMBER(10) sequences for all primary keys

**Rationale:**
- Efficient indexing
- Easy to reference in foreign keys
- Oracle-optimized
- No business logic dependency

**Alternative Considered:** Natural keys (e.g., product_code)
- Rejected because: Business keys can change, less efficient

### 1.3 Foreign Key Cascade Strategy

**Decision:** ON DELETE CASCADE for all foreign keys

**Rationale:**
- Maintains referential integrity
- Prevents orphaned records
- Automatic cleanup
- Business rule: If supplier/product deleted, related data should be removed

**Trade-off:** Cannot delete supplier with active products without deleting products first
- Acceptable because: Business rule enforces this

### 1.4 Virtual Columns

**Decision:** Use GENERATED ALWAYS AS VIRTUAL for calculated columns

**Rationale:**
- Data consistency (always accurate)
- No storage overhead
- Automatic calculation
- Examples: total_amount, available_quantity

**Alternative Considered:** Stored calculated columns
- Rejected because: Risk of data inconsistency, storage overhead

---

## 2. PL/SQL Design Decisions

### 2.1 Procedure vs Function

**Decision:** Use procedures for operations with side effects, functions for calculations

**Rationale:**
- Procedures: DML operations, complex logic with multiple outputs
- Functions: Pure calculations, single return value
- Clear separation of concerns

**Examples:**
- `process_sale` → Procedure (updates stock, inserts sale)
- `calculate_total_stock_value` → Function (returns number)

### 2.2 Package Design

**Decision:** Group related procedures/functions into packages

**Rationale:**
- Logical organization
- Namespace management
- Performance (package body loaded once)
- Related functionality grouped together

**Packages:**
- `pkg_stock_management` → Stock operations
- `pkg_analytics` → Analytical functions

### 2.3 Error Handling Strategy

**Decision:** Comprehensive exception handling with custom error messages

**Rationale:**
- User-friendly error messages
- Debugging support
- Audit trail of errors
- Graceful failure handling

**Implementation:**
- Try-catch blocks in all procedures
- Custom error codes (-20001 to -20004)
- Error logging in audit_log
- Rollback on errors

### 2.4 Cursor Usage

**Decision:** Explicit cursors for multi-row processing, ref cursors for package functions

**Rationale:**
- Explicit cursors: Better control, bulk operations
- Ref cursors: Flexible result sets, can be returned to callers
- Performance optimization with bulk operations

---

## 3. Trigger Design Decisions

### 3.1 Compound Trigger vs Simple Trigger

**Decision:** Use compound trigger for stock_levels, simple triggers for others

**Rationale:**
- Compound trigger: Multiple trigger points (BEFORE/AFTER), state management
- Simple triggers: Simpler logic, easier to maintain
- Stock_levels needs both before (restriction) and after (alert) logic

### 3.2 Weekday/Holiday Restriction Implementation

**Decision:** Implement restrictions at trigger level, not application level

**Rationale:**
- Database-level enforcement (cannot be bypassed)
- Consistent across all access methods
- Audit logging at database level
- Security best practice

**Implementation:**
- Helper functions: `is_weekday()`, `is_public_holiday()`, `is_operation_restricted()`
- Triggers check before each row operation
- RAISE_APPLICATION_ERROR on violation

**Alternative Considered:** Application-level checks
- Rejected because: Can be bypassed, not secure

### 3.3 Auto-Alert Generation

**Decision:** Trigger-based automatic alert generation

**Rationale:**
- Real-time alert generation
- No manual intervention needed
- Consistent with business rules
- Immediate notification

**Implementation:**
- AFTER UPDATE trigger on stock_levels
- Checks if current_quantity <= min_stock_level
- Generates alert if no pending alert exists

---

## 4. Audit Logging Decisions

### 4.1 Audit Log Structure

**Decision:** Single audit_log table with JSON columns for old/new values

**Rationale:**
- Centralized audit trail
- Flexible schema (JSON for varying structures)
- Easy querying
- Complete audit history

**Alternative Considered:** Separate audit tables per business table
- Rejected because: More complex, harder to query across tables

### 4.2 Audit Logging Granularity

**Decision:** Log all DML operations on critical tables

**Rationale:**
- Complete audit trail
- Compliance requirements
- Security monitoring
- Debugging support

**Tables Audited:**
- stock_levels
- sales
- restock_orders
- products (UPDATE/DELETE only)

### 4.3 Audit Log Performance

**Decision:** Synchronous audit logging (in same transaction)

**Rationale:**
- Guaranteed audit trail
- No lost audit records
- Transaction consistency

**Trade-off:** Slight performance impact
- Acceptable because: Audit is critical requirement

---

## 5. Business Logic Decisions

### 5.1 Stock Alert Types

**Decision:** Four alert types (LOW_STOCK, REORDER_POINT, CRITICAL, OUT_OF_STOCK)

**Rationale:**
- Granular alerting
- Priority-based handling
- Business rule clarity
- Actionable alerts

**Alert Logic:**
- OUT_OF_STOCK: quantity = 0
- CRITICAL: quantity <= 30% of min_stock_level
- REORDER_POINT: quantity <= reorder_point
- LOW_STOCK: quantity <= min_stock_level

### 5.2 Sales Forecast Algorithm

**Decision:** Simple moving average based on last 90 days

**Rationale:**
- Simple to implement
- Reasonable accuracy for short-term
- Easy to understand
- Can be enhanced later

**Formula:**
```
Forecast = Average Daily Sales (last 90 days) × Days Ahead
```

**Future Enhancement:** Exponential smoothing, seasonal adjustments

### 5.3 Optimal Stock Calculation

**Decision:** Forecast + Safety Stock (1.5× lead time × daily sales)

**Rationale:**
- Accounts for demand variability
- Safety stock buffer
- Lead time consideration
- Industry standard approach

**Formula:**
```
Optimal Stock = Forecast + (Daily Sales × Lead Time × 1.5)
```

---

## 6. Data Type Decisions

### 6.1 Monetary Values

**Decision:** NUMBER(10,2) for prices, NUMBER(12,2) for totals

**Rationale:**
- Sufficient precision (2 decimal places)
- Large enough range
- Standard accounting practice
- No currency type needed (single currency)

### 6.2 Date/Time Handling

**Decision:** DATE type for all dates, SYSDATE for defaults

**Rationale:**
- Oracle DATE includes time component
- SYSDATE provides server time
- Simple and efficient
- No timezone complexity needed (single location)

### 6.3 Text Fields

**Decision:** VARCHAR2 with appropriate sizes

**Rationale:**
- Efficient storage
- Appropriate limits prevent data issues
- Standard Oracle practice

**Sizes:**
- Names: 100-200 characters
- Codes: 20-50 characters
- Descriptions: 500 characters
- Notes: 500 characters

---

## 7. Indexing Decisions

### 7.1 Index Strategy

**Decision:** Index foreign keys, frequently queried columns, and unique constraints

**Rationale:**
- Foreign key indexes: Join performance
- Status columns: Filter performance
- Date columns: Range query performance
- Unique constraints: Automatic indexes

**Indexes Created:**
- All foreign keys
- Status columns
- Date columns (sale_date, alert_date, operation_date)
- Category columns

### 7.2 Composite Indexes

**Decision:** Unique composite index on (product_id, warehouse_id) in stock_levels

**Rationale:**
- Enforces business rule (one stock record per product per warehouse)
- Query performance for product+warehouse lookups
- Prevents duplicate records

---

## 8. Sequence Decisions

### 8.1 Sequence Configuration

**Decision:** All sequences start at 1, increment by 1, NOCACHE

**Rationale:**
- Simple and predictable
- NOCACHE: No gaps in sequence (important for audit)
- Start at 1: Standard practice

**Alternative Considered:** CACHE 20
- Rejected because: Gaps in sequence numbers (not acceptable for audit)

---

## 9. Constraint Decisions

### 9.1 CHECK Constraints

**Decision:** Extensive CHECK constraints for data validation

**Rationale:**
- Database-level validation
- Cannot be bypassed
- Data integrity
- Clear business rules

**Examples:**
- Prices > 0
- Quantities >= 0
- Status values in predefined list
- Credit limits >= 0

### 9.2 NOT NULL Constraints

**Decision:** NOT NULL on all critical columns

**Rationale:**
- Prevents incomplete data
- Enforces business rules
- Query performance (no NULL handling needed)

**Critical Columns:**
- All primary keys
- Foreign keys
- Business-critical fields (names, codes, dates)

---

## 10. Testing Strategy Decisions

### 10.1 Test Data Volume

**Decision:** 100-500+ rows per main table

**Rationale:**
- Realistic testing
- Performance validation
- Edge case coverage
- Representative data distribution

**Data Volumes:**
- Suppliers: 20
- Products: 150
- Warehouses: 5
- Stock Levels: ~750
- Sales: 500+

### 10.2 Test Scenarios

**Decision:** Test both allowed and denied operations

**Rationale:**
- Verify restrictions work
- Verify audit logging
- Verify business rules
- Comprehensive coverage

**Test Cases:**
- Weekday INSERT (should be denied)
- Weekend INSERT (should be allowed)
- Holiday INSERT (should be denied)
- Stock alert generation
- Sales processing
- Order receiving

---

## 11. Documentation Decisions

### 11.1 Documentation Structure

**Decision:** Comprehensive documentation in markdown format

**Rationale:**
- Easy to read and maintain
- Version control friendly
- Professional presentation
- Complete project documentation

**Documents:**
- README.md: Overview and quick start
- data_dictionary.md: Complete table documentation
- architecture.md: System architecture
- design_decisions.md: This document
- BI documentation: Requirements, dashboards, KPIs

---

## 12. Future Enhancement Considerations

### 12.1 Scalability

**Decisions Made for Future:**
- Table partitioning ready
- Index strategy supports growth
- Package design allows extension
- Modular architecture

### 12.2 Performance

**Future Optimizations:**
- Materialized views for reporting
- Advanced indexing (bitmap, function-based)
- Query result caching
- Bulk operation optimization

### 12.3 Integration

**Future Integration Points:**
- REST API layer
- BI tool connectors
- Email notification system
- Mobile app backend

---

**End of Design Decisions Documentation**



