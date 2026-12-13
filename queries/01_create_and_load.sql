-- 01_create_and_load.sql
-- Creates the database, a managed table, an external table and loads the data.
-- Run:  C:\Hive\hive-cli.cmd -f queries\01_create_and_load.sql

CREATE DATABASE IF NOT EXISTS company_db;
USE company_db;

-- ---------- Managed table loaded from a LOCAL file ----------
CREATE TABLE IF NOT EXISTS employees (
    emp_id   INT,
    emp_name STRING,
    dept_id  INT,
    salary   INT,
    city     STRING
)
ROW FORMAT DELIMITED
FIELDS TERMINATED BY ','
STORED AS TEXTFILE;

LOAD DATA LOCAL INPATH 'C:/data/hive/employees.csv' INTO TABLE employees;

CREATE TABLE IF NOT EXISTS departments (
    dept_id   INT,
    dept_name STRING
)
ROW FORMAT DELIMITED
FIELDS TERMINATED BY ','
STORED AS TEXTFILE;

LOAD DATA LOCAL INPATH 'C:/data/hive/departments.csv' INTO TABLE departments;

-- ---------- External table over a folder that already sits in HDFS ----------
-- Before running this, put the file in HDFS:
--   hdfs dfs -mkdir -p /hive_lab/employees_ext
--   hdfs dfs -put C:\data\hive\employees.csv /hive_lab/employees_ext
CREATE EXTERNAL TABLE IF NOT EXISTS employees_ext (
    emp_id   INT,
    emp_name STRING,
    dept_id  INT,
    salary   INT,
    city     STRING
)
ROW FORMAT DELIMITED
FIELDS TERMINATED BY ','
STORED AS TEXTFILE
LOCATION '/hive_lab/employees_ext';

-- ---------- Insert rows and create a table from a query ----------
INSERT INTO TABLE employees VALUES (7, 'Girish', 10, 52000, 'Hubballi');

CREATE TABLE IF NOT EXISTS high_paid AS
SELECT emp_id, emp_name, salary
FROM employees
WHERE salary > 60000;

SHOW TABLES;
