# Hive Data Loading and Querying – Troubleshooting

| Error or symptom | Cause and fix |
|---|---|
| `'hive-cli.cmd' is not recognized` | Run it with the full path `C:\Hive\hive-cli.cmd`, and check the file is not named `hive-cli.cmd.txt`. See the Hive setup repo, Section 9. |
| `Another instance of Derby may have already booted the database` | Another Hive window is open. Close it, or delete `C:\Hive\metastore_db\*.lck` after closing all Hive processes. |
| `FAILED: ... Connection refused` or HDFS errors | HDFS is not running. Run `start-dfs.cmd` from `C:\Hadoop\hadoop-3.3.6\sbin` and check `jps`. HDFS must answer at `hdfs://localhost:19000` (`hdfs getconf -confKey fs.defaultFS`). |
| `Invalid path ''C:\data\hive\employees.csv''` or `No files matching path` | Use forward slashes in the path: `'C:/data/hive/employees.csv'`. Check the file exists with `dir C:\data\hive`. |
| `Table already exists` | The table was created in an earlier run. Run `queries\03_describe_and_cleanup.sql`, or `DROP TABLE <name>;`. |
| `Table not found` | You forgot `USE company_db;`, or the database was dropped. Run `SHOW DATABASES;` and `USE company_db;`. |
| Every column except the first shows `NULL` | The delimiter is wrong. The table must have `FIELDS TERMINATED BY ','` and the file must use commas. |
| A numeric column shows `NULL` | The file has a header row or stray spaces, so `INT` cannot be parsed. The CSV files here have no header; do not add one. |
| `SELECT COUNT(*) FROM employees_ext` returns 0 | The file is not in the external `LOCATION` folder. Check `hdfs dfs -ls /hive_lab/employees_ext`. |
| Duplicate rows after repeating the lab | `LOAD DATA` and `INSERT` append. Run the cleanup script (`03`) first. |
| `Permission denied` on `/user/hive/warehouse` or `/tmp` | `hdfs dfs -chmod -R 777 /tmp` and `hdfs dfs -chmod -R 777 /user/hive/warehouse`. |
| `FAILED: Execution Error, return code 1 from org.apache.hadoop.hive.ql.exec.mr.MapredLocalTask` on a `JOIN` | Hive's automatic map join starts a local task that fails on Windows. Run `SET hive.auto.convert.join=false;` before the query (the script `02_queries.sql` already does). |
| `Hive-on-MR is deprecated` / `SLF4J` messages | Harmless. Ignore them. |
| `INSERT` or `COUNT` seems stuck | They start a local MapReduce job. Wait 20 to 60 seconds. |
