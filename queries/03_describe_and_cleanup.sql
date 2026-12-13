-- 03_describe_and_cleanup.sql
USE company_db;

SHOW TABLES;
DESCRIBE employees;
DESCRIBE FORMATTED employees;

-- Dropping a MANAGED table deletes its data too.
DROP TABLE IF EXISTS high_paid;
DROP TABLE IF EXISTS employees;
DROP TABLE IF EXISTS departments;

-- Dropping an EXTERNAL table removes only the metadata. The HDFS file stays.
DROP TABLE IF EXISTS employees_ext;

DROP DATABASE IF EXISTS company_db;
