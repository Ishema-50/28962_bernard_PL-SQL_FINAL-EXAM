-- =====================================================
-- Database Setup Script
-- Project: Intelligent Stock Optimization and Auto Replenishment System
-- Student: ISHEMA MANZI Bernard (ID: 28962, Group D)
-- Database Name: d_28962_bernard_stockOptimization_db
-- =====================================================

-- Connect as SYSDBA to create PDB
-- Note: This script should be run by a DBA user with CREATE PLUGGABLE DATABASE privilege

-- Step 1: Create Pluggable Database
CREATE PLUGGABLE DATABASE d_28962_bernard_stockOptimization_db
ADMIN USER bernard IDENTIFIED BY bernard
FILE_NAME_CONVERT = ('/opt/oracle/oradata/XE/pdbseed/', '/opt/oracle/oradata/XE/d_28962_bernard_stockOptimization_db/');

-- Step 2: Open the PDB
ALTER PLUGGABLE DATABASE d_28962_bernard_stockOptimization_db OPEN;

-- Step 3: Connect to the PDB
ALTER SESSION SET CONTAINER = d_28962_bernard_stockOptimization_db;

-- Step 4: Create Tablespaces
-- Data Tablespace
CREATE TABLESPACE stock_data
DATAFILE '/opt/oracle/oradata/XE/d_28962_bernard_stockOptimization_db/stock_data01.dbf'
SIZE 100M
AUTOEXTEND ON
NEXT 50M
MAXSIZE 500M
EXTENT MANAGEMENT LOCAL
SEGMENT SPACE MANAGEMENT AUTO;

-- Index Tablespace
CREATE TABLESPACE stock_index
DATAFILE '/opt/oracle/oradata/XE/d_28962_bernard_stockOptimization_db/stock_index01.dbf'
SIZE 50M
AUTOEXTEND ON
NEXT 25M
MAXSIZE 250M
EXTENT MANAGEMENT LOCAL
SEGMENT SPACE MANAGEMENT AUTO;

-- Temporary Tablespace
CREATE TEMPORARY TABLESPACE stock_temp
TEMPFILE '/opt/oracle/oradata/XE/d_28962_bernard_stockOptimization_db/stock_temp01.dbf'
SIZE 50M
AUTOEXTEND ON
NEXT 25M
MAXSIZE 200M;

-- Step 5: Grant privileges to admin user
GRANT CONNECT, RESOURCE, DBA TO bernard;
GRANT UNLIMITED TABLESPACE TO bernard;

-- Step 6: Set default tablespaces for user
ALTER USER bernard DEFAULT TABLESPACE stock_data;
ALTER USER bernard TEMPORARY TABLESPACE stock_temp;

-- Step 7: Enable Archive Logging (if not already enabled at CDB level)
-- Note: This may require CDB-level configuration

-- Step 8: Set Memory Parameters (SGA and PGA)
-- Note: These are typically set at instance level, but can be adjusted per PDB
-- ALTER SYSTEM SET SGA_TARGET = 256M SCOPE = SPFILE;
-- ALTER SYSTEM SET PGA_AGGREGATE_TARGET = 128M SCOPE = SPFILE;

-- Verification Queries
SELECT tablespace_name, status, contents 
FROM dba_tablespaces 
WHERE tablespace_name LIKE 'STOCK%';

SELECT username, default_tablespace, temporary_tablespace 
FROM dba_users 
WHERE username = 'BERNARD';

-- =====================================================
-- End of Database Setup Script
-- =====================================================



