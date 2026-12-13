-- 02_queries.sql
-- Basic querying on the employees and departments tables.
-- Run:  C:\Hive\hive-cli.cmd -f queries\02_queries.sql

USE company_db;

-- 1. All rows
SELECT * FROM employees;

-- 2. Some columns, first 3 rows
SELECT emp_name, salary FROM employees LIMIT 3;

-- 3. Filter with WHERE
SELECT emp_name, city FROM employees WHERE city = 'Bengaluru';

-- 4. Salary above 60000, highest first
SELECT emp_name, salary FROM employees WHERE salary > 60000 ORDER BY salary DESC;

-- 5. Pattern, range and list filters
SELECT emp_name FROM employees WHERE emp_name LIKE 'A%';
SELECT emp_name, salary FROM employees WHERE salary BETWEEN 50000 AND 60000;
SELECT emp_name, city FROM employees WHERE city IN ('Mysuru', 'Hubballi');

-- 6. Distinct values
SELECT DISTINCT city FROM employees;

-- 7. Aggregates
SELECT COUNT(*) AS total_employees,
       SUM(salary) AS total_salary,
       ROUND(AVG(salary), 2) AS avg_salary,
       MAX(salary) AS max_salary,
       MIN(salary) AS min_salary
FROM employees;

-- 8. GROUP BY
SELECT dept_id, COUNT(*) AS employees, ROUND(AVG(salary), 2) AS avg_salary
FROM employees
GROUP BY dept_id
ORDER BY dept_id;

-- 9. GROUP BY with HAVING
SELECT city, COUNT(*) AS employees
FROM employees
GROUP BY city
HAVING COUNT(*) > 1;

-- 10. JOIN with the departments table
-- On Windows, Hive's automatic map join starts a local task that fails with
-- "MapredLocalTask ... return code 1". Turn it off so joins run as normal MapReduce.
SET hive.auto.convert.join=false;
SELECT e.emp_name, d.dept_name, e.salary
FROM employees e
JOIN departments d ON e.dept_id = d.dept_id
ORDER BY d.dept_name, e.emp_name;

-- 11. CASE expression
SELECT emp_name, salary,
       CASE WHEN salary >= 65000 THEN 'High'
            WHEN salary >= 55000 THEN 'Medium'
            ELSE 'Low' END AS salary_band
FROM employees;

-- 12. Read the external table and the CTAS table
SELECT COUNT(*) FROM employees_ext;
SELECT * FROM high_paid;
