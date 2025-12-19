-- =====================================================
-- Data Insertion Script
-- Project: Intelligent Stock Optimization and Auto Replenishment System
-- Student: ISHEMA MANZI Bernard (ID: 28962, Group D)
-- =====================================================

-- Connect as bernard user
-- CONNECT bernard/bernard@d_28962_bernard_stockOptimization_db

-- =====================================================
-- 1. INSERT SUPPLIERS (20 suppliers)
-- =====================================================
INSERT INTO suppliers (supplier_id, supplier_name, contact_person, email, phone, address, city, country, registration_date, status, credit_limit, payment_terms)
VALUES (seq_suppliers.NEXTVAL, 'Kigali Electronics Ltd', 'Jean Baptiste', 'jean@kigalielec.rw', '+250788123456', 'KG 123 St', 'Kigali', 'Rwanda', DATE '2024-01-15', 'ACTIVE', 500000, 30);
INSERT INTO suppliers (supplier_id, supplier_name, contact_person, email, phone, address, city, country, registration_date, status, credit_limit, payment_terms)
VALUES (seq_suppliers.NEXTVAL, 'East Africa Foods', 'Marie Claire', 'marie@eafoods.rw', '+250788234567', 'KG 456 St', 'Kigali', 'Rwanda', DATE '2024-02-20', 'ACTIVE', 300000, 45);
INSERT INTO suppliers (supplier_id, supplier_name, contact_person, email, phone, address, city, country, registration_date, status, credit_limit, payment_terms)
VALUES (seq_suppliers.NEXTVAL, 'Rwanda Textiles Co', 'Paul Nkurunziza', 'paul@rwtextiles.rw', '+250788345678', 'KG 789 St', 'Kigali', 'Rwanda', DATE '2024-03-10', 'ACTIVE', 400000, 30);
INSERT INTO suppliers (supplier_id, supplier_name, contact_person, email, phone, address, city, country, registration_date, status, credit_limit, payment_terms)
VALUES (seq_suppliers.NEXTVAL, 'Central Pharmacy', 'Dr. Sarah Mukamana', 'sarah@centralpharm.rw', '+250788456789', 'KG 321 St', 'Kigali', 'Rwanda', DATE '2024-01-25', 'ACTIVE', 250000, 30);
INSERT INTO suppliers (supplier_id, supplier_name, contact_person, email, phone, address, city, country, registration_date, status, credit_limit, payment_terms)
VALUES (seq_suppliers.NEXTVAL, 'Tech Solutions Africa', 'David Niyonshuti', 'david@techafrica.rw', '+250788567890', 'KG 654 St', 'Kigali', 'Rwanda', DATE '2024-04-05', 'ACTIVE', 600000, 60);
INSERT INTO suppliers (supplier_id, supplier_name, contact_person, email, phone, address, city, country, registration_date, status, credit_limit, payment_terms)
VALUES (seq_suppliers.NEXTVAL, 'Rwanda Beverages', 'Grace Uwimana', 'grace@rwbev.rw', '+250788678901', 'KG 987 St', 'Kigali', 'Rwanda', DATE '2024-02-14', 'ACTIVE', 350000, 30);
INSERT INTO suppliers (supplier_id, supplier_name, contact_person, email, phone, address, city, country, registration_date, status, credit_limit, payment_terms)
VALUES (seq_suppliers.NEXTVAL, 'Home & Garden Supplies', 'Peter Habimana', 'peter@homesupply.rw', '+250788789012', 'KG 147 St', 'Kigali', 'Rwanda', DATE '2024-03-22', 'ACTIVE', 200000, 30);
INSERT INTO suppliers (supplier_id, supplier_name, contact_person, email, phone, address, city, country, registration_date, status, credit_limit, payment_terms)
VALUES (seq_suppliers.NEXTVAL, 'Auto Parts Rwanda', 'James Mutabazi', 'james@autoparts.rw', '+250788890123', 'KG 258 St', 'Kigali', 'Rwanda', DATE '2024-01-30', 'ACTIVE', 450000, 45);
INSERT INTO suppliers (supplier_id, supplier_name, contact_person, email, phone, address, city, country, registration_date, status, credit_limit, payment_terms)
VALUES (seq_suppliers.NEXTVAL, 'Office Supplies Pro', 'Alice Nyirahabimana', 'alice@officepro.rw', '+250788901234', 'KG 369 St', 'Kigali', 'Rwanda', DATE '2024-04-12', 'ACTIVE', 150000, 30);
INSERT INTO suppliers (supplier_id, supplier_name, contact_person, email, phone, address, city, country, registration_date, status, credit_limit, payment_terms)
VALUES (seq_suppliers.NEXTVAL, 'Sports & Fitness Equipment', 'Robert Nkurikiye', 'robert@sportsfit.rw', '+250788012345', 'KG 741 St', 'Kigali', 'Rwanda', DATE '2024-02-28', 'ACTIVE', 300000, 30);
INSERT INTO suppliers (supplier_id, supplier_name, contact_person, email, phone, address, city, country, registration_date, status, credit_limit, payment_terms)
VALUES (seq_suppliers.NEXTVAL, 'Beauty & Cosmetics', 'Esther Mukamana', 'esther@beauty.rw', '+250788123450', 'KG 852 St', 'Kigali', 'Rwanda', DATE '2024-03-15', 'ACTIVE', 280000, 30);
INSERT INTO suppliers (supplier_id, supplier_name, contact_person, email, phone, address, city, country, registration_date, status, credit_limit, payment_terms)
VALUES (seq_suppliers.NEXTVAL, 'Books & Stationery', 'John Nkurunziza', 'john@books.rw', '+250788234561', 'KG 963 St', 'Kigali', 'Rwanda', DATE '2024-01-18', 'ACTIVE', 120000, 30);
INSERT INTO suppliers (supplier_id, supplier_name, contact_person, email, phone, address, city, country, registration_date, status, credit_limit, payment_terms)
VALUES (seq_suppliers.NEXTVAL, 'Construction Materials', 'Charles Ntezimana', 'charles@construction.rw', '+250788345672', 'KG 159 St', 'Kigali', 'Rwanda', DATE '2024-04-20', 'ACTIVE', 800000, 60);
INSERT INTO suppliers (supplier_id, supplier_name, contact_person, email, phone, address, city, country, registration_date, status, credit_limit, payment_terms)
VALUES (seq_suppliers.NEXTVAL, 'Agricultural Supplies', 'Francois Nkurunziza', 'francois@agrisupply.rw', '+250788456783', 'KG 357 St', 'Kigali', 'Rwanda', DATE '2024-02-10', 'ACTIVE', 400000, 45);
INSERT INTO suppliers (supplier_id, supplier_name, contact_person, email, phone, address, city, country, registration_date, status, credit_limit, payment_terms)
VALUES (seq_suppliers.NEXTVAL, 'Furniture & Home Decor', 'Claire Uwimana', 'claire@furniture.rw', '+250788567894', 'KG 468 St', 'Kigali', 'Rwanda', DATE '2024-03-05', 'ACTIVE', 350000, 30);
INSERT INTO suppliers (supplier_id, supplier_name, contact_person, email, phone, address, city, country, registration_date, status, credit_limit, payment_terms)
VALUES (seq_suppliers.NEXTVAL, 'Pet Supplies', 'Daniel Niyonshuti', 'daniel@petsupply.rw', '+250788678905', 'KG 579 St', 'Kigali', 'Rwanda', DATE '2024-01-22', 'ACTIVE', 100000, 30);
INSERT INTO suppliers (supplier_id, supplier_name, contact_person, email, phone, address, city, country, registration_date, status, credit_limit, payment_terms)
VALUES (seq_suppliers.NEXTVAL, 'Musical Instruments', 'Joseph Mukamana', 'joseph@music.rw', '+250788789016', 'KG 680 St', 'Kigali', 'Rwanda', DATE '2024-04-08', 'ACTIVE', 180000, 30);
INSERT INTO suppliers (supplier_id, supplier_name, contact_person, email, phone, address, city, country, registration_date, status, credit_limit, payment_terms)
VALUES (seq_suppliers.NEXTVAL, 'Toys & Games', 'Patricia Nyirahabimana', 'patricia@toys.rw', '+250788890127', 'KG 791 St', 'Kigali', 'Rwanda', DATE '2024-02-25', 'ACTIVE', 150000, 30);
INSERT INTO suppliers (supplier_id, supplier_name, contact_person, email, phone, address, city, country, registration_date, status, credit_limit, payment_terms)
VALUES (seq_suppliers.NEXTVAL, 'Jewelry & Accessories', 'Therese Nkurikiye', 'therese@jewelry.rw', '+250788901238', 'KG 802 St', 'Kigali', 'Rwanda', DATE '2024-03-18', 'ACTIVE', 220000, 30);
INSERT INTO suppliers (supplier_id, supplier_name, contact_person, email, phone, address, city, country, registration_date, status, credit_limit, payment_terms)
VALUES (seq_suppliers.NEXTVAL, 'Energy Solutions', 'Emmanuel Ntezimana', 'emmanuel@energy.rw', '+250788012349', 'KG 913 St', 'Kigali', 'Rwanda', DATE '2024-04-25', 'ACTIVE', 500000, 45);

COMMIT;

-- =====================================================
-- 2. INSERT WAREHOUSES (5 warehouses)
-- =====================================================
INSERT INTO warehouses (warehouse_id, warehouse_code, warehouse_name, location, city, capacity, manager_name, phone, status, created_date)
VALUES (seq_warehouses.NEXTVAL, 'WH-KGL-001', 'Kigali Main Warehouse', 'KG 200 St, Nyarugenge', 'Kigali', 10000, 'Jean Paul Nkurunziza', '+250788111111', 'ACTIVE', DATE '2024-01-01');
INSERT INTO warehouses (warehouse_id, warehouse_code, warehouse_name, location, city, capacity, manager_name, phone, status, created_date)
VALUES (seq_warehouses.NEXTVAL, 'WH-KGL-002', 'Kigali North Warehouse', 'KG 300 St, Gasabo', 'Kigali', 8000, 'Marie Uwimana', '+250788222222', 'ACTIVE', DATE '2024-01-15');
INSERT INTO warehouses (warehouse_id, warehouse_code, warehouse_name, location, city, capacity, manager_name, phone, status, created_date)
VALUES (seq_warehouses.NEXTVAL, 'WH-MUS-001', 'Musanze Warehouse', 'Main Road, Musanze', 'Musanze', 5000, 'Peter Habimana', '+250788333333', 'ACTIVE', DATE '2024-02-01');
INSERT INTO warehouses (warehouse_id, warehouse_code, warehouse_name, location, city, capacity, manager_name, phone, status, created_date)
VALUES (seq_warehouses.NEXTVAL, 'WH-HUYE-001', 'Huye Warehouse', 'University Road, Huye', 'Huye', 4000, 'Sarah Mukamana', '+250788444444', 'ACTIVE', DATE '2024-02-15');
INSERT INTO warehouses (warehouse_id, warehouse_code, warehouse_name, location, city, capacity, manager_name, phone, status, created_date)
VALUES (seq_warehouses.NEXTVAL, 'WH-RUS-001', 'Rusizi Warehouse', 'Lake Kivu Road, Rusizi', 'Rusizi', 3500, 'David Niyonshuti', '+250788555555', 'ACTIVE', DATE '2024-03-01');

COMMIT;

-- =====================================================
-- 3. INSERT PRODUCTS (150 products across different categories)
-- =====================================================
-- Electronics Category (30 products)
INSERT INTO products (product_id, product_code, product_name, category, description, unit_price, cost_price, supplier_id, min_stock_level, max_stock_level, reorder_point, unit_of_measure, status, created_date)
SELECT seq_products.NEXTVAL, 'ELEC-' || LPAD(ROWNUM, 3, '0'), 
       CASE MOD(ROWNUM, 10)
         WHEN 1 THEN 'Smartphone ' || ROWNUM
         WHEN 2 THEN 'Laptop ' || ROWNUM
         WHEN 3 THEN 'Tablet ' || ROWNUM
         WHEN 4 THEN 'Headphones ' || ROWNUM
         WHEN 5 THEN 'Smart Watch ' || ROWNUM
         WHEN 6 THEN 'Bluetooth Speaker ' || ROWNUM
         WHEN 7 THEN 'Power Bank ' || ROWNUM
         WHEN 8 THEN 'USB Cable ' || ROWNUM
         WHEN 9 THEN 'Charger ' || ROWNUM
         ELSE 'Camera ' || ROWNUM
       END,
       'Electronics', 'High quality electronic device', 
       50000 + (ROWNUM * 1000), 30000 + (ROWNUM * 600),
       1 + MOD(ROWNUM, 5), 10 + MOD(ROWNUM, 20), 500 + (ROWNUM * 10), 20 + MOD(ROWNUM, 15),
       'UNIT', 'ACTIVE', SYSDATE - MOD(ROWNUM, 100)
FROM dual CONNECT BY ROWNUM <= 30;

-- Food & Beverages Category (30 products)
INSERT INTO products (product_id, product_code, product_name, category, description, unit_price, cost_price, supplier_id, min_stock_level, max_stock_level, reorder_point, unit_of_measure, status, created_date)
SELECT seq_products.NEXTVAL, 'FOOD-' || LPAD(ROWNUM, 3, '0'),
       CASE MOD(ROWNUM, 10)
         WHEN 1 THEN 'Rice ' || ROWNUM || 'kg'
         WHEN 2 THEN 'Beans ' || ROWNUM || 'kg'
         WHEN 3 THEN 'Cooking Oil ' || ROWNUM || 'L'
         WHEN 4 THEN 'Sugar ' || ROWNUM || 'kg'
         WHEN 5 THEN 'Flour ' || ROWNUM || 'kg'
         WHEN 6 THEN 'Tea ' || ROWNUM || 'pack'
         WHEN 7 THEN 'Coffee ' || ROWNUM || 'pack'
         WHEN 8 THEN 'Milk ' || ROWNUM || 'L'
         WHEN 9 THEN 'Juice ' || ROWNUM || 'L'
         ELSE 'Snacks ' || ROWNUM || 'pack'
       END,
       'Food & Beverages', 'Fresh food product', 
       2000 + (ROWNUM * 100), 1200 + (ROWNUM * 60),
       2 + MOD(ROWNUM, 3), 50 + MOD(ROWNUM, 30), 1000 + (ROWNUM * 20), 100 + MOD(ROWNUM, 20),
       'UNIT', 'ACTIVE', SYSDATE - MOD(ROWNUM, 100)
FROM dual CONNECT BY ROWNUM <= 30;

-- Textiles Category (20 products)
INSERT INTO products (product_id, product_code, product_name, category, description, unit_price, cost_price, supplier_id, min_stock_level, max_stock_level, reorder_point, unit_of_measure, status, created_date)
SELECT seq_products.NEXTVAL, 'TEXT-' || LPAD(ROWNUM, 3, '0'),
       CASE MOD(ROWNUM, 8)
         WHEN 1 THEN 'Cotton Shirt ' || ROWNUM
         WHEN 2 THEN 'Jeans ' || ROWNUM
         WHEN 3 THEN 'Dress ' || ROWNUM
         WHEN 4 THEN 'Jacket ' || ROWNUM
         WHEN 5 THEN 'Shoes ' || ROWNUM
         WHEN 6 THEN 'Bag ' || ROWNUM
         WHEN 7 THEN 'Hat ' || ROWNUM
         ELSE 'Scarf ' || ROWNUM
       END,
       'Textiles', 'Quality textile product', 
       15000 + (ROWNUM * 500), 8000 + (ROWNUM * 300),
       3 + MOD(ROWNUM, 2), 20 + MOD(ROWNUM, 15), 200 + (ROWNUM * 5), 30 + MOD(ROWNUM, 10),
       'UNIT', 'ACTIVE', SYSDATE - MOD(ROWNUM, 100)
FROM dual CONNECT BY ROWNUM <= 20;

-- Pharmaceuticals Category (20 products)
INSERT INTO products (product_id, product_code, product_name, category, description, unit_price, cost_price, supplier_id, min_stock_level, max_stock_level, reorder_point, unit_of_measure, status, created_date)
SELECT seq_products.NEXTVAL, 'PHARM-' || LPAD(ROWNUM, 3, '0'),
       CASE MOD(ROWNUM, 7)
         WHEN 1 THEN 'Pain Relief ' || ROWNUM
         WHEN 2 THEN 'Antibiotic ' || ROWNUM
         WHEN 3 THEN 'Vitamin ' || ROWNUM
         WHEN 4 THEN 'Cough Syrup ' || ROWNUM
         WHEN 5 THEN 'Bandage ' || ROWNUM
         WHEN 6 THEN 'First Aid Kit ' || ROWNUM
         ELSE 'Thermometer ' || ROWNUM
       END,
       'Pharmaceuticals', 'Medical product', 
       5000 + (ROWNUM * 200), 3000 + (ROWNUM * 120),
       4 + MOD(ROWNUM, 1), 15 + MOD(ROWNUM, 10), 500 + (ROWNUM * 5), 25 + MOD(ROWNUM, 8),
       'UNIT', 'ACTIVE', SYSDATE - MOD(ROWNUM, 100)
FROM dual CONNECT BY ROWNUM <= 20;

-- Home & Garden Category (20 products)
INSERT INTO products (product_id, product_code, product_name, category, description, unit_price, cost_price, supplier_id, min_stock_level, max_stock_level, reorder_point, unit_of_measure, status, created_date)
SELECT seq_products.NEXTVAL, 'HOME-' || LPAD(ROWNUM, 3, '0'),
       CASE MOD(ROWNUM, 8)
         WHEN 1 THEN 'Garden Tool ' || ROWNUM
         WHEN 2 THEN 'Plant Pot ' || ROWNUM
         WHEN 3 THEN 'Fertilizer ' || ROWNUM || 'kg'
         WHEN 4 THEN 'Seeds ' || ROWNUM || 'pack'
         WHEN 5 THEN 'Watering Can ' || ROWNUM
         WHEN 6 THEN 'Garden Hose ' || ROWNUM
         WHEN 7 THEN 'Lawn Mower ' || ROWNUM
         ELSE 'Pruning Shears ' || ROWNUM
       END,
       'Home & Garden', 'Home and garden supply', 
       8000 + (ROWNUM * 300), 5000 + (ROWNUM * 180),
       7 + MOD(ROWNUM, 2), 25 + MOD(ROWNUM, 20), 300 + (ROWNUM * 8), 40 + MOD(ROWNUM, 12),
       'UNIT', 'ACTIVE', SYSDATE - MOD(ROWNUM, 100)
FROM dual CONNECT BY ROWNUM <= 20;

-- Office Supplies Category (15 products)
INSERT INTO products (product_id, product_code, product_name, category, description, unit_price, cost_price, supplier_id, min_stock_level, max_stock_level, reorder_point, unit_of_measure, status, created_date)
SELECT seq_products.NEXTVAL, 'OFFICE-' || LPAD(ROWNUM, 3, '0'),
       CASE MOD(ROWNUM, 6)
         WHEN 1 THEN 'Notebook ' || ROWNUM
         WHEN 2 THEN 'Pen Set ' || ROWNUM
         WHEN 3 THEN 'Folder ' || ROWNUM
         WHEN 4 THEN 'Stapler ' || ROWNUM
         WHEN 5 THEN 'Paper ' || ROWNUM || ' ream'
         ELSE 'Calculator ' || ROWNUM
       END,
       'Office Supplies', 'Office supply item', 
       3000 + (ROWNUM * 150), 1800 + (ROWNUM * 90),
       9 + MOD(ROWNUM, 1), 30 + MOD(ROWNUM, 25), 500 + (ROWNUM * 10), 50 + MOD(ROWNUM, 15),
       'UNIT', 'ACTIVE', SYSDATE - MOD(ROWNUM, 100)
FROM dual CONNECT BY ROWNUM <= 15;

-- Sports & Fitness Category (15 products)
INSERT INTO products (product_id, product_code, product_name, category, description, unit_price, cost_price, supplier_id, min_stock_level, max_stock_level, reorder_point, unit_of_measure, status, created_date)
SELECT seq_products.NEXTVAL, 'SPORTS-' || LPAD(ROWNUM, 3, '0'),
       CASE MOD(ROWNUM, 6)
         WHEN 1 THEN 'Football ' || ROWNUM
         WHEN 2 THEN 'Basketball ' || ROWNUM
         WHEN 3 THEN 'Tennis Racket ' || ROWNUM
         WHEN 4 THEN 'Yoga Mat ' || ROWNUM
         WHEN 5 THEN 'Dumbbells ' || ROWNUM || 'kg'
         ELSE 'Running Shoes ' || ROWNUM
       END,
       'Sports & Fitness', 'Sports and fitness equipment', 
       12000 + (ROWNUM * 400), 7000 + (ROWNUM * 240),
       10 + MOD(ROWNUM, 1), 20 + MOD(ROWNUM, 15), 200 + (ROWNUM * 5), 30 + MOD(ROWNUM, 10),
       'UNIT', 'ACTIVE', SYSDATE - MOD(ROWNUM, 100)
FROM dual CONNECT BY ROWNUM <= 15;

COMMIT;

-- =====================================================
-- 4. INSERT STOCK_LEVELS (Initial stock for all products in all warehouses)
-- =====================================================
INSERT INTO stock_levels (stock_id, product_id, warehouse_id, current_quantity, reserved_quantity, last_restocked_date, last_updated)
SELECT seq_stock_levels.NEXTVAL, p.product_id, w.warehouse_id,
       CASE 
         WHEN MOD(p.product_id, 3) = 0 THEN 5 + MOD(p.product_id + w.warehouse_id, 50)  -- Low stock
         WHEN MOD(p.product_id, 5) = 0 THEN 200 + MOD(p.product_id + w.warehouse_id, 300)  -- High stock
         ELSE 50 + MOD(p.product_id + w.warehouse_id, 150)  -- Medium stock
       END,
       MOD(p.product_id + w.warehouse_id, 10),  -- Reserved quantity
       SYSDATE - MOD(p.product_id + w.warehouse_id, 30),
       SYSDATE - MOD(p.product_id + w.warehouse_id, 7)
FROM products p
CROSS JOIN warehouses w
WHERE w.status = 'ACTIVE';

COMMIT;

-- =====================================================
-- 5. INSERT SALES (500 sales records)
-- =====================================================
INSERT INTO sales (sale_id, sale_date, product_id, warehouse_id, quantity_sold, unit_price, customer_name, payment_method, sale_status)
SELECT seq_sales.NEXTVAL,
       SYSDATE - MOD(ROWNUM, 180),  -- Sales from last 6 months
       (SELECT product_id FROM (SELECT product_id FROM products ORDER BY DBMS_RANDOM.VALUE) WHERE ROWNUM = 1),
       (SELECT warehouse_id FROM (SELECT warehouse_id FROM warehouses ORDER BY DBMS_RANDOM.VALUE) WHERE ROWNUM = 1),
       1 + MOD(ROWNUM, 10),  -- Quantity 1-10
       (SELECT unit_price FROM products WHERE product_id = (SELECT product_id FROM (SELECT product_id FROM products ORDER BY DBMS_RANDOM.VALUE) WHERE ROWNUM = 1)),
       CASE MOD(ROWNUM, 20)
         WHEN 0 THEN 'John Mukamana'
         WHEN 1 THEN 'Marie Uwimana'
         WHEN 2 THEN 'Paul Nkurunziza'
         WHEN 3 THEN 'Sarah Nyirahabimana'
         WHEN 4 THEN 'David Niyonshuti'
         WHEN 5 THEN 'Grace Habimana'
         WHEN 6 THEN 'Peter Mutabazi'
         WHEN 7 THEN 'Alice Nkurikiye'
         WHEN 8 THEN 'Robert Ntezimana'
         WHEN 9 THEN 'Esther Mukamana'
         WHEN 10 THEN 'Charles Nkurunziza'
         WHEN 11 THEN 'Claire Uwimana'
         WHEN 12 THEN 'Daniel Niyonshuti'
         WHEN 13 THEN 'Joseph Mukamana'
         WHEN 14 THEN 'Patricia Nyirahabimana'
         WHEN 15 THEN 'Therese Nkurikiye'
         WHEN 16 THEN 'Emmanuel Ntezimana'
         WHEN 17 THEN 'Francois Nkurunziza'
         WHEN 18 THEN 'Jean Baptiste'
         ELSE 'Anonymous Customer'
       END,
       CASE MOD(ROWNUM, 4)
         WHEN 0 THEN 'CASH'
         WHEN 1 THEN 'CARD'
         WHEN 2 THEN 'MOBILE_MONEY'
         ELSE 'BANK_TRANSFER'
       END,
       CASE MOD(ROWNUM, 20)
         WHEN 19 THEN 'CANCELLED'
         WHEN 18 THEN 'PENDING'
         ELSE 'COMPLETED'
       END
FROM dual CONNECT BY ROWNUM <= 500;

COMMIT;

-- =====================================================
-- 6. INSERT PUBLIC_HOLIDAYS (Rwanda holidays for next month)
-- =====================================================
INSERT INTO public_holidays (holiday_id, holiday_date, holiday_name, country, is_recurring, created_date)
VALUES (seq_public_holidays.NEXTVAL, DATE '2025-12-25', 'Christmas Day', 'Rwanda', 'Y', SYSDATE);
INSERT INTO public_holidays (holiday_id, holiday_date, holiday_name, country, is_recurring, created_date)
VALUES (seq_public_holidays.NEXTVAL, DATE '2025-12-26', 'Boxing Day', 'Rwanda', 'Y', SYSDATE);
INSERT INTO public_holidays (holiday_id, holiday_date, holiday_name, country, is_recurring, created_date)
VALUES (seq_public_holidays.NEXTVAL, DATE '2026-01-01', 'New Year Day', 'Rwanda', 'Y', SYSDATE);
INSERT INTO public_holidays (holiday_id, holiday_date, holiday_name, country, is_recurring, created_date)
VALUES (seq_public_holidays.NEXTVAL, DATE '2026-01-02', 'Day after New Year', 'Rwanda', 'N', SYSDATE);
INSERT INTO public_holidays (holiday_id, holiday_date, holiday_name, country, is_recurring, created_date)
VALUES (seq_public_holidays.NEXTVAL, DATE '2026-01-04', 'Liberation Day', 'Rwanda', 'Y', SYSDATE);
INSERT INTO public_holidays (holiday_id, holiday_date, holiday_name, country, is_recurring, created_date)
VALUES (seq_public_holidays.NEXTVAL, DATE '2026-02-01', 'National Heroes Day', 'Rwanda', 'Y', SYSDATE);
INSERT INTO public_holidays (holiday_id, holiday_date, holiday_name, country, is_recurring, created_date)
VALUES (seq_public_holidays.NEXTVAL, DATE '2026-04-07', 'Genocide Memorial Day', 'Rwanda', 'Y', SYSDATE);
INSERT INTO public_holidays (holiday_id, holiday_date, holiday_name, country, is_recurring, created_date)
VALUES (seq_public_holidays.NEXTVAL, DATE '2026-05-01', 'Labour Day', 'Rwanda', 'Y', SYSDATE);
INSERT INTO public_holidays (holiday_id, holiday_date, holiday_name, country, is_recurring, created_date)
VALUES (seq_public_holidays.NEXTVAL, DATE '2026-07-01', 'Independence Day', 'Rwanda', 'Y', SYSDATE);
INSERT INTO public_holidays (holiday_id, holiday_date, holiday_name, country, is_recurring, created_date)
VALUES (seq_public_holidays.NEXTVAL, DATE '2026-07-04', 'Liberation Day', 'Rwanda', 'Y', SYSDATE);
INSERT INTO public_holidays (holiday_id, holiday_date, holiday_name, country, is_recurring, created_date)
VALUES (seq_public_holidays.NEXTVAL, DATE '2026-08-15', 'Assumption Day', 'Rwanda', 'Y', SYSDATE);
INSERT INTO public_holidays (holiday_id, holiday_date, holiday_name, country, is_recurring, created_date)
VALUES (seq_public_holidays.NEXTVAL, DATE '2026-09-25', 'Umuganura Day', 'Rwanda', 'Y', SYSDATE);
INSERT INTO public_holidays (holiday_id, holiday_date, holiday_name, country, is_recurring, created_date)
VALUES (seq_public_holidays.NEXTVAL, DATE '2026-10-01', 'Patriotism Day', 'Rwanda', 'Y', SYSDATE);
INSERT INTO public_holidays (holiday_id, holiday_date, holiday_name, country, is_recurring, created_date)
VALUES (seq_public_holidays.NEXTVAL, DATE '2026-12-25', 'Christmas Day', 'Rwanda', 'Y', SYSDATE);

COMMIT;

-- =====================================================
-- Verification Queries
-- =====================================================
SELECT 'Suppliers' AS table_name, COUNT(*) AS row_count FROM suppliers
UNION ALL
SELECT 'Warehouses', COUNT(*) FROM warehouses
UNION ALL
SELECT 'Products', COUNT(*) FROM products
UNION ALL
SELECT 'Stock Levels', COUNT(*) FROM stock_levels
UNION ALL
SELECT 'Sales', COUNT(*) FROM sales
UNION ALL
SELECT 'Public Holidays', COUNT(*) FROM public_holidays;

-- =====================================================
-- End of Data Insertion Script
-- =====================================================



