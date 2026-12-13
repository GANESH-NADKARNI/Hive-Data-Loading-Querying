# Hive Data Loading and Querying

A beginner-friendly guide to **creating tables, loading data and running queries in Apache Hive** on Windows 11, using a tiny employees dataset (6 rows) so every result can be checked by hand.

> **Prerequisite:** Hadoop 3.3.6 and Hive 4.0.1 working on Windows, as described in the **Hadoop_setup_win11** and **Apache-Hive-setup-Win11** repositories. This guide uses the `C:\Hive\hive-cli.cmd` helper script from that setup.

## Technologies Used

- Apache Hive 4.0.1 (Derby metastore)
- Apache Hadoop 3.3.6 (HDFS)
- Windows 11

## What You Will Practise

- Create a database and tables (managed and external)
- Load data from a local file (`LOAD DATA LOCAL INPATH`)
- Load data already in HDFS (external table)
- `INSERT`, `CREATE TABLE AS SELECT`
- `SELECT`, `WHERE`, `ORDER BY`, `GROUP BY`, `HAVING`, `JOIN`, `CASE`

## Project Structure

```text
Hive-Data-Loading-Querying/
│
├── data/
│   ├── employees.csv
│   └── departments.csv
│
├── queries/
│   ├── 01_create_and_load.sql
│   ├── 02_queries.sql
│   └── 03_describe_and_cleanup.sql
│
├── README.md
│
└── troubleshoot/
    └── README.md
```

## 1. Dataset

`employees.csv` (no header row): `emp_id, emp_name, dept_id, salary, city`

```csv
1,Arun,10,55000,Bengaluru
2,Bhavana,20,62000,Hubballi
3,Chetan,10,48000,Belagavi
4,Divya,30,71000,Bengaluru
5,Eshwar,20,58000,Mysuru
6,Farah,30,66000,Belagavi
```

`departments.csv`: `dept_id, dept_name`

```csv
10,Engineering
20,Finance
30,Marketing
```

## 2. Start Hadoop and Check Hive

Hive stores its tables in HDFS, so Hadoop must be running first.

```cmd
cd /d C:\Hadoop\hadoop-3.3.6\sbin
start-dfs.cmd
start-yarn.cmd
jps
```

`jps` must show `NameNode`, `DataNode`, `ResourceManager` and `NodeManager`. Check the HDFS address and that HDFS answers:

```cmd
hdfs getconf -confKey fs.defaultFS
hdfs dfs -ls /
```

The first command must print `hdfs://localhost:19000` (the address from the Hadoop setup repo). If a later command says `Name node is in safe mode`, wait about 30 seconds after starting and run `hdfs dfsadmin -safemode get` until it prints `Safe mode is OFF`. Web interfaces: NameNode at http://localhost:9870 and ResourceManager at http://localhost:8088.

Check the Hive warehouse folder in HDFS:

```cmd
hdfs dfs -ls /user/hive
```

If `/user/hive/warehouse` is missing, create it as in the Hive setup repo:

```cmd
hdfs dfs -mkdir -p /tmp
hdfs dfs -mkdir -p /user/hive/warehouse
hdfs dfs -chmod -R 777 /tmp
hdfs dfs -chmod -R 777 /user/hive/warehouse
```

In your Hive setup, queries run as local MapReduce jobs (`hive.execution.engine` is `mr` with `mapreduce.framework.name` set to `local`), so YARN is not needed by Hive itself. The tables and data live in HDFS.

## 3. Create the Data Files

Create the folder Hive will read from. Notepad opens for each command: click **Yes** to create the file, paste the content and save.

```cmd
mkdir C:\data\hive
cd /d C:\data\hive
```

**employees.csv**

```cmd
notepad C:\data\hive\employees.csv
```

```csv
1,Arun,10,55000,Bengaluru
2,Bhavana,20,62000,Hubballi
3,Chetan,10,48000,Belagavi
4,Divya,30,71000,Bengaluru
5,Eshwar,20,58000,Mysuru
6,Farah,30,66000,Belagavi
```

**departments.csv**

```cmd
notepad C:\data\hive\departments.csv
```

```csv
10,Engineering
20,Finance
30,Marketing
```

Check the files (Notepad can add a hidden `.txt`, so the names must be exact):

```cmd
dir C:\data\hive
type C:\data\hive\employees.csv
```

> The same files are also in the `data` folder of this repo if you prefer to copy them.

## 4. Put the File in HDFS (for the external table)

```cmd
hdfs dfs -mkdir -p /hive_lab/employees_ext
hdfs dfs -put -f C:\data\hive\employees.csv /hive_lab/employees_ext
hdfs dfs -ls /hive_lab/employees_ext
```

## 5. Start the Hive CLI

```cmd
C:\Hive\hive-cli.cmd
```

Wait for `hive>`. Every statement ends with `;`. Embedded Derby allows **one** Hive session at a time, so close other Hive windows first.

You can type the statements below one by one, or run a whole file (Section 9).

## 6. Create Tables and Load Data

```sql
CREATE DATABASE IF NOT EXISTS company_db;
USE company_db;
```

### Managed table + local file

```sql
CREATE TABLE employees (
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
SELECT * FROM employees;
```

Use **forward slashes** in the path, as shown. `LOAD DATA LOCAL` copies the file into the table folder under `/user/hive/warehouse`.

### Second table for the join

```sql
CREATE TABLE departments (
    dept_id   INT,
    dept_name STRING
)
ROW FORMAT DELIMITED
FIELDS TERMINATED BY ','
STORED AS TEXTFILE;

LOAD DATA LOCAL INPATH 'C:/data/hive/departments.csv' INTO TABLE departments;
```

### External table over the HDFS folder

```sql
CREATE EXTERNAL TABLE employees_ext (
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

SELECT COUNT(*) FROM employees_ext;
```

| | Managed table | External table |
|---|---|---|
| Data location | `/user/hive/warehouse/...` | Any HDFS folder you choose |
| `DROP TABLE` | Deletes data and metadata | Deletes only metadata |

> **Hive 4 note:** a plain text table such as `employees` is shown by `DESCRIBE FORMATTED` as `EXTERNAL_TABLE` with `TRANSLATED_TO_EXTERNAL` and `external.table.purge = TRUE`. Hive 4 converts it automatically. The purge setting means `DROP TABLE` still deletes its data, so it behaves like a managed table. The table you create with `CREATE EXTERNAL TABLE` has no purge setting, so dropping it keeps the HDFS file.

### INSERT and CREATE TABLE AS SELECT

```sql
INSERT INTO TABLE employees VALUES (7, 'Girish', 10, 52000, 'Hubballi');

CREATE TABLE high_paid AS
SELECT emp_id, emp_name, salary FROM employees WHERE salary > 60000;

SELECT * FROM high_paid;
```

`INSERT` launches a local MapReduce job and can take 20 to 60 seconds. `employees` now has **7 rows** (`employees_ext` still has 6, because it reads the original file).

`high_paid` returns Bhavana (62000), Divya (71000) and Farah (66000).

### Check where the data is in HDFS

Open a second Command Prompt (Hive keeps the first one busy) and look at the warehouse:

```cmd
hdfs dfs -ls -R /user/hive/warehouse
```

You should see the `employees`, `departments` and `high_paid` table folders, each holding data files, inside the `company_db` database folder. The external table's file is where you put it:

```cmd
hdfs dfs -ls /hive_lab/employees_ext
```

A managed table's data is stored by Hive in the warehouse folder; an external table's data stays in your own HDFS folder. The names of the folders under `/user/hive/warehouse` depend on your Hive version, so use `-ls -R` to find them.

## 7. Query the Data

The results below are for the 7-row `employees` table.

**Filter and sort**

```sql
SELECT emp_name, salary FROM employees WHERE salary > 60000 ORDER BY salary DESC;
```

```text
Divya    71000
Farah    66000
Bhavana  62000
```

**Pattern, range and list filters**

```sql
SELECT emp_name FROM employees WHERE emp_name LIKE 'A%';
SELECT emp_name, salary FROM employees WHERE salary BETWEEN 50000 AND 60000;
SELECT emp_name, city FROM employees WHERE city IN ('Mysuru', 'Hubballi');
SELECT DISTINCT city FROM employees;
```

`LIKE 'A%'` returns Arun. The `BETWEEN` query returns Arun, Eshwar and Girish. `DISTINCT` returns 4 cities.

**Aggregates**

```sql
SELECT COUNT(*) AS total_employees, SUM(salary) AS total_salary,
       ROUND(AVG(salary), 2) AS avg_salary, MAX(salary) AS max_salary, MIN(salary) AS min_salary
FROM employees;
```

```text
7    412000    58857.14    71000    48000
```

**GROUP BY**

```sql
SELECT dept_id, COUNT(*) AS employees, ROUND(AVG(salary), 2) AS avg_salary
FROM employees GROUP BY dept_id ORDER BY dept_id;
```

```text
10    3    51666.67
20    2    60000.0
30    2    68500.0
```

**GROUP BY with HAVING**

```sql
SELECT city, COUNT(*) AS employees FROM employees GROUP BY city HAVING COUNT(*) > 1;
```

Bengaluru, Belagavi and Hubballi each have 2 employees.

**JOIN**

On Windows, turn off the automatic map join first. Without this line Hive fails with `FAILED: Execution Error, return code 1 from org.apache.hadoop.hive.ql.exec.mr.MapredLocalTask`. The setting lasts until you leave the Hive CLI, so you need it once per session.

```sql
SET hive.auto.convert.join=false;
SELECT e.emp_name, d.dept_name, e.salary
FROM employees e
JOIN departments d ON e.dept_id = d.dept_id
ORDER BY d.dept_name, e.emp_name;
```

```text
Arun     Engineering  55000
Chetan   Engineering  48000
Girish   Engineering  52000
Bhavana  Finance      62000
Eshwar   Finance      58000
Divya    Marketing    71000
Farah    Marketing    66000
```

**CASE**

```sql
SELECT emp_name, salary,
       CASE WHEN salary >= 65000 THEN 'High'
            WHEN salary >= 55000 THEN 'Medium'
            ELSE 'Low' END AS salary_band
FROM employees;
```

Divya and Farah are `High`; Arun, Bhavana and Eshwar are `Medium`; Chetan and Girish are `Low`.

## 8. Inspect and Clean Up

```sql
SHOW TABLES;
DESCRIBE employees;
DESCRIBE FORMATTED employees;
```

`DESCRIBE FORMATTED` shows the table type, its HDFS location (for example `hdfs://localhost:19000/user/hive/warehouse/company_db.db/employees`) and the `external.table.purge` setting. Compare `employees` and `employees_ext` to see the difference.

To remove everything (run this before repeating the lab):

```sql
DROP TABLE IF EXISTS high_paid;
DROP TABLE IF EXISTS employees;
DROP TABLE IF EXISTS departments;
DROP TABLE IF EXISTS employees_ext;
DROP DATABASE IF EXISTS company_db;
```

Leave the Hive CLI with `exit;`.

## 9. Run the Whole Lab from Script Files

Open Command Prompt in the repo folder (the `queries` folder is there), after Sections 3 and 4:

```cmd
C:\Hive\hive-cli.cmd -f queries\01_create_and_load.sql
C:\Hive\hive-cli.cmd -f queries\02_queries.sql
C:\Hive\hive-cli.cmd -f queries\03_describe_and_cleanup.sql
```

Each query that needs MapReduce (aggregates, `GROUP BY`, `JOIN`) takes about 45 to 60 seconds on a single machine, so file `02` takes around 10 minutes in total. Queries that only read a table (`SELECT *`, `WHERE`, `LIMIT`) answer in a second or two.

Run file `03` before running `01` a second time. `LOAD DATA` and `INSERT` add rows each time, so repeating the lab without cleaning up gives duplicate rows.

If a step fails, see [troubleshoot/README.md](troubleshoot/README.md).
