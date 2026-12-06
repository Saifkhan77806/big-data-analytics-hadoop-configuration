# **Complete Hadoop + Hive Practical Implementation Guide**

This guide brings together the setup, installation, configuration, errors we encountered, their solutions, and the practical queries we have implemented.

It is designed so you can repeat the practical on another Windows PC using Docker Desktop.

**Your current progress:** Hadoop WordCount is complete, and 4 of the 8 Hive practical topics are complete. The next topic is Hive Built-in Functions.

## **1. Practical environment**

| Component          | Version / Configuration |
| ------------------ | ----------------------- |
| Operating system   | Windows 10/11           |
| Container platform | Docker Desktop          |
| Container OS       | Ubuntu 22.04            |
| Hadoop             | 3.4.3                   |
| Hive               | 4.1.0                   |
| Java for Hadoop    | OpenJDK 11              |
| Java for Hive      | OpenJDK 17              |
| Metastore          | Apache Derby            |
| SQL client         | Beeline                 |
| Execution engine   | MapReduce               |
| Container name     | `hadoop-single-node`    |

**Important:** We use Java 11 for Hadoop's existing daemons and Java 17 for Hive 4.1.0 and the Hive MapReduce task environment. Do not replace Hadoop's original Java configuration blindly.

## **2. Installation and setup**

### **Step 1: Install prerequisites on Windows**

Install:

1. Docker Desktop
2. Enable WSL 2 integration in Docker Desktop.
3. Install Windows Terminal or use PowerShell.

Verify Docker:

**Windows PowerShell:**

```
docker --version
docker compose version
```

### **Step 2: Prepare the Hadoop project**

Our working directory is:

```
mkdir C:\hadoop-practical
cd C:\hadoop-practical
```

The project uses a Dockerfile and Docker Compose configuration to build the Hadoop image.

Start the environment:

```
docker compose up -d --build
```

Check the container:

```
docker ps
```

Expected container:

```
hadoop-single-node
```

Open the Ubuntu container:

```
docker exec -it hadoop-single-node bash
```

You should see a prompt similar to:

```
root@hadoop-master:/#
```

Note: The exact original Dockerfile and Compose YAML contents are not present in the retrieved setup history, so I am not inventing replacement files here. Reuse those files from your working C:\hadoop-practical project.

### **Step 3: Verify Hadoop**

**Ubuntu container:**

```
java -version
hadoop version
```

Expected Hadoop version:

```
Hadoop 3.4.3
```

Check Java 11:

```
/usr/lib/jvm/java-11-openjdk-amd64/bin/java -version
```

Check Hadoop services:

```
jps
```

You should see the Hadoop daemons, including:

- NameNode
- DataNode
- ResourceManager
- NodeManager

### **Step 4: Hadoop web interfaces**

Open these in your Windows browser if the ports are mapped by Docker:

| Service         | URL                                                                   |
| --------------- | --------------------------------------------------------------------- |
| NameNode        | [http://localhost:9870](http://localhost:9870?utm_source=chatgpt.com) |
| DataNode        | [http://localhost:9864](http://localhost:9864?utm_source=chatgpt.com) |
| ResourceManager | [http://localhost:8088](http://localhost:8088?utm_source=chatgpt.com) |
| NodeManager     | [http://localhost:8042](http://localhost:8042?utm_source=chatgpt.com) |

### **Step 5: Create HDFS directories**

**Ubuntu container:**

```
hdfs dfs -mkdir -p /user
hdfs dfs -mkdir -p /tmp
hdfs dfs -chmod 1777 /tmp
```

Verify:

```
hdfs dfs -ls /
```

## **3. Hadoop MapReduce practical – WordCount**

### **Step 1: Create the Java program**

**Ubuntu container:**

```
cd /tmp
nano WordCount.java
```

Paste:

```
import java.io.IOException;
import java.util.StringTokenizer;

import org.apache.hadoop.conf.Configuration;
import org.apache.hadoop.fs.Path;
import org.apache.hadoop.io.IntWritable;
import org.apache.hadoop.io.Text;
import org.apache.hadoop.mapreduce.Job;
import org.apache.hadoop.mapreduce.Mapper;
import org.apache.hadoop.mapreduce.Reducer;
import org.apache.hadoop.mapreduce.lib.input.FileInputFormat;
import org.apache.hadoop.mapreduce.lib.output.FileOutputFormat;

public class WordCount {

    public static class TokenizerMapper
        extends Mapper<Object, Text, Text, IntWritable> {

        private final static IntWritable one =
            new IntWritable(1);

        private Text word = new Text();

        public void map(Object key, Text value,
                        Context context)
                        throws IOException, InterruptedException {

            StringTokenizer itr =
                new StringTokenizer(value.toString());

            while (itr.hasMoreTokens()) {
                word.set(itr.nextToken());
                context.write(word, one);
            }
        }
    }

    public static class IntSumReducer
        extends Reducer<Text, IntWritable, Text, IntWritable> {

        private IntWritable result = new IntWritable();

        public void reduce(Text key, Iterable<IntWritable> values,
                           Context context)
                           throws IOException, InterruptedException {

            int sum = 0;

            for (IntWritable val : values) {
                sum += val.get();
            }

            result.set(sum);
            context.write(key, result);
        }
    }

    public static void main(String[] args) throws Exception {

        Configuration conf = new Configuration();

        Job job = Job.getInstance(conf, "word count");

        job.setJarByClass(WordCount.class);
        job.setMapperClass(TokenizerMapper.class);
        job.setCombinerClass(IntSumReducer.class);
        job.setReducerClass(IntSumReducer.class);

        job.setOutputKeyClass(Text.class);
        job.setOutputValueClass(IntWritable.class);

        FileInputFormat.addInputPath(job, new Path(args[0]));
        FileOutputFormat.setOutputPath(job, new Path(args[1]));

        System.exit(job.waitForCompletion(true) ? 0 : 1);
    }
}
```

### **Step 2: Compile and create JAR**

```
javac -classpath "$(hadoop classpath)" -d . WordCount.java
```

```
jar cf wordcount.jar WordCount*.class
```

### **Step 3: Prepare input**

```
echo "hello hadoop hello world hadoop practical" > /tmp/input.txt
```

Upload to HDFS:

```
hdfs dfs -mkdir -p /wordcount/input
hdfs dfs -put -f /tmp/input.txt /wordcount/input/
```

### **Step 4: Run MapReduce**

```
hdfs dfs -rm -r -f /wordcount/output
```

```
hadoop jar /tmp/wordcount.jar WordCount \
/wordcount/input /wordcount/output
```

### **Step 5: View output**

```
hdfs dfs -cat /wordcount/output/part-r-00000
```

Expected:

```
hadoop 2
hello 2
practical 1
world 1
```

WordCount completed

## **4. Install Hive 4.1.0**

This is where we needed a separate Java 17 installation.

### **Step 1: Install Java 17**

**Ubuntu container:**

```
apt-get update
apt-get install -y openjdk-17-jdk wget
```

Verify:

```
/usr/lib/jvm/java-17-openjdk-amd64/bin/java -version
```

### **Step 2: Download Hive**

```
cd /opt
wget https://archive.apache.org/dist/hive/hive-4.1.0/apache-hive-4.1.0-bin.tar.gz
```

Extract:

```
tar -xzf apache-hive-4.1.0-bin.tar.gz
```

Rename:

```
mv apache-hive-4.1.0-bin hive
```

Verify:

```
ls /opt/hive
```

### **Step 3: Configure Hive environment**

Create a separate Hadoop configuration for Hive:

```
mkdir -p /opt/hive/hadoop-conf
cp -a /opt/hadoop/etc/hadoop/. /opt/hive/hadoop-conf/
```

Change the Java version only in this copied configuration:

```
sed -i 's|export JAVA_HOME=.*|export JAVA_HOME=/usr/lib/jvm/java-17-openjdk-amd64|' \
/opt/hive/hadoop-conf/hadoop-env.sh
```

Set environment variables:

```
export JAVA_HOME=/usr/lib/jvm/java-17-openjdk-amd64
export HADOOP_HOME=/opt/hadoop
export HIVE_HOME=/opt/hive
export HADOOP_CONF_DIR=/opt/hive/hadoop-conf
export PATH=$JAVA_HOME/bin:$HADOOP_HOME/bin:$HIVE_HOME/bin:$PATH
```

Verify:

```
hive --version
```

Expected:

```
Hive 4.1.0
```

### **Step 4: Configure hive-site.xml**

Open the file:

```
nano /opt/hive/conf/hive-site.xml
```

Paste:

```
<?xml version="1.0"?>
<configuration>

    <property>
        <name>javax.jdo.option.ConnectionURL</name>
        <value>jdbc:derby:;databaseName=/opt/hive/metastore_db;create=true</value>
    </property>

    <property>
        <name>javax.jdo.option.ConnectionDriverName</name>
        <value>org.apache.derby.jdbc.EmbeddedDriver</value>
    </property>

    <property>
        <name>hive.metastore.warehouse.dir</name>
        <value>/user/hive/warehouse</value>
    </property>

    <property>
        <name>hive.exec.scratchdir</name>
        <value>/tmp/hive</value>
    </property>

    <property>
        <name>hive.server2.enable.doAs</name>
        <value>false</value>
    </property>

</configuration>
```

Save the file.

### **Step 5: Create HDFS directories for Hive**

```
hdfs dfs -mkdir -p /tmp
hdfs dfs -mkdir -p /user/hive/warehouse
```

Set permissions:

```
hdfs dfs -chmod 1777 /tmp
hdfs dfs -chmod 777 /user/hive/warehouse
```

### **Step 6: Initialize Hive Metastore**

```
schematool -dbType derby -initSchema
```

Expected:

```
Initializing the schema to: 4.1.0
Initialization script completed
```

This initializes Derby, which stores Hive metadata such as databases, tables and columns.

### **Step 7: Start HiveServer2**

```
nohup hiveserver2 > /opt/hive/hiveserver2.log 2>&1 &
```

Wait for the service to initialize. HiveServer2 can take some time on a single-node Docker environment.

Check its process:

```
ps -ef | grep '[H]iveServer2'
```

If connection is refused, inspect:

```
tail -100 /opt/hive/hiveserver2.log
```

Do not start multiple HiveServer2 instances just because the first connection attempt was too early.

### **Step 8: Connect using Beeline**

```
beeline -u jdbc:hive2://localhost:10000/default -n root
```

Expected:

```
Connected to: Apache Hive (version 4.1.0)
```

You should now see:

```
0: jdbc:hive2://localhost:10000/default>
```

This is the Beeline SQL prompt.

## **5. Important error fixes encountered during installation**

These are the actual issues we encountered and resolved during your practical.

### **Error 1: Hive uses the wrong Java version**

**Error:**

```
UnsupportedClassVersionError
class file version 61.0
this version only recognizes class file versions up to 55.0
```

**Reason:**

- Java 11 supports class file version 55.
- Java 17 supports class file version 61.
- Hive 4.1.0 needs Java 17.

**Solution:**

Use Java 17 for Hive:

```
export JAVA_HOME=/usr/lib/jvm/java-17-openjdk-amd64
```

Keep the original Hadoop Java 11 configuration intact. We created `/opt/hive/hadoop-conf` as a separate configuration.

For MapReduce task processes, we also configured Java 17 in both MapReduce configuration files.

Back up the files first:

```
cp /opt/hadoop/etc/hadoop/mapred-site.xml \
/opt/hadoop/etc/hadoop/mapred-site.xml.backup

cp /opt/hive/hadoop-conf/mapred-site.xml \
/opt/hive/hadoop-conf/mapred-site.xml.backup
```

The three properties added to both configuration files were:

```
<property>
    <name>yarn.app.mapreduce.am.env</name>
    <value>JAVA_HOME=/usr/lib/jvm/java-17-openjdk-amd64</value>
</property>

<property>
    <name>mapreduce.map.env</name>
    <value>JAVA_HOME=/usr/lib/jvm/java-17-openjdk-amd64</value>
</property>

<property>
    <name>mapreduce.reduce.env</name>
    <value>JAVA_HOME=/usr/lib/jvm/java-17-openjdk-amd64</value>
</property>
```

The NodeManager also needs to launch task containers with Java 17. Verify the actual process before assuming this is configured:

```
ps -ef | grep '[N]odeManager'
```

### **Error 2: Commons Collections ClassNotFoundException**

**Error:**

```
java.lang.ClassNotFoundException:
org.apache.commons.collections.CollectionUtils
```

**Reason:**

Hive MapReduce tasks needed Commons Collections 3.x, but the required library was missing from the task runtime classpath.

We found:

```
/opt/hive/lib/commons-collections-3.2.2.jar
```

We also found Commons Collections 4.x JARs, but they use a different Java package:

```
org.apache.commons.collections4
```

They cannot replace the required 3.x library.

**Solution:**

Inside Beeline:

```
ADD JAR /opt/hive/lib/commons-collections-3.2.2.jar;
```

Expected:

```
Added resources:
[/opt/hive/lib/commons-collections-3.2.2.jar]
```

**Important:** `ADD JAR` is session-scoped. Run it again after reconnecting to Beeline. We verified that this fixed the missing-class error and that the INSERT MapReduce job then succeeded.

### **Error 3: Connection refused on port 10000**

**Error:**

```
Could not open connection
java.net.ConnectException: Connection refused
```

**Reason:**

HiveServer2 had not finished starting or had stopped.

**Check:**

```
ps -ef | grep '[H]iveServer2'
```

Inspect logs:

```
tail -100 /opt/hive/hiveserver2.log
```

Only start or restart the server after checking whether an existing instance is running.

### **Error 4:&#x20;**`clear`**&#x20;gives ParseException**

**Error:**

```
cannot recognize input near 'clear' 'INSERT' 'INTO'
```

**Reason:**

`clear` was interpreted as SQL by Beeline.

Do not use:

```
clear
```

Use Beeline commands such as:

```
!help
!quit
```

Or simply continue without clearing the screen.

### **Error 5: SLF4J multiple bindings and Log4j warnings**

Examples:

```
Class path contains multiple SLF4J bindings
```

```
The use of package scanning to locate Log4j plugins is deprecated
```

These warnings did not prevent our Hive connection or successful query execution. Do not confuse them with the Java class-version or missing-JAR errors.

### **Error 6: Hive-on-MR deprecated warning**

Example:

```
Hive-on-MR is deprecated
```

This is a warning about the MapReduce execution engine in newer Hive versions. We used MapReduce because it was part of this practical environment.

For this lab, continue with:

```
SET hive.execution.engine=mr;
```

## **6. Hive practical queries completed so far**

We use one consistent student dataset:

| Student ID | Name  | Department | City   | Marks |
| ---------- | ----- | ---------- | ------ | ----- |
| 1          | Rahul | Computer   | Mumbai | 85    |
| 2          | Priya | IT         | Pune   | 90    |
| 3          | Amit  | Computer   | Delhi  | 75    |
| 4          | Sneha | IT         | Mumbai | 95    |
| 5          | Arjun | Computer   | Pune   | 80    |

### **Practical 1: Data types**

Create database:

```
CREATE DATABASE IF NOT EXISTS college;
USE college;
```

Create table:

```
CREATE TABLE datatype_demo (
    id INT,
    student_name STRING,
    age TINYINT,
    percentage DOUBLE,
    fee DECIMAL(10,2),
    is_active BOOLEAN,
    admission_date DATE
);
```

Insert:

```
INSERT INTO datatype_demo VALUES
(1, 'Rahul', 22, 85.75, 25000.50, TRUE, DATE '2026-06-01');
```

View:

```
SELECT * FROM datatype_demo;
DESCRIBE datatype_demo;
```

Other important Hive types:

| Type      | Meaning                 |
| --------- | ----------------------- |
| TINYINT   | Small integer           |
| SMALLINT  | Short integer           |
| INT       | Integer                 |
| BIGINT    | Large integer           |
| FLOAT     | Floating-point number   |
| DOUBLE    | Double-precision number |
| DECIMAL   | Exact decimal number    |
| STRING    | Text                    |
| VARCHAR   | Variable-length text    |
| CHAR      | Fixed-length text       |
| BOOLEAN   | TRUE or FALSE           |
| DATE      | Date                    |
| TIMESTAMP | Date and time           |
| ARRAY     | Collection of values    |
| MAP       | Key-value collection    |
| STRUCT    | Group of named fields   |

### **Practical 2: Database and table operations**

```
CREATE DATABASE IF NOT EXISTS company;
SHOW DATABASES;
USE company;
```

Create table:

```
CREATE TABLE employees (
    emp_id INT,
    emp_name STRING,
    department STRING,
    salary DOUBLE
);
```

Show and describe:

```
SHOW TABLES;
DESCRIBE employees;
```

Insert:

```
INSERT INTO employees VALUES
(101, 'Rahul', 'IT', 45000),
(102, 'Priya', 'HR', 40000),
(103, 'Amit', 'IT', 55000);
```

View:

```
SELECT * FROM employees;
```

Add column:

```
ALTER TABLE employees ADD COLUMNS (
    city STRING
);
```

Rename:

```
ALTER TABLE employees RENAME TO staff;
```

Drop:

```
DROP TABLE staff;
DROP DATABASE company;
```

Only run DROP when you intend to delete those objects.

### **Practical 3: Hive partitioning**

Create a partitioned table:

```
USE college;

CREATE TABLE students_partitioned (
    student_id INT,
    name STRING,
    city STRING,
    marks INT
)
PARTITIONED BY (department STRING);
```

Enable dynamic partitioning:

```
SET hive.exec.dynamic.partition=true;
SET hive.exec.dynamic.partition.mode=nonstrict;
SET hive.execution.engine=mr;
```

Insert from the existing table:

```
INSERT INTO TABLE students_partitioned
PARTITION (department)
SELECT
    student_id,
    name,
    city,
    marks,
    department
FROM students;
```

Show partitions:

```
SHOW PARTITIONS students_partitioned;
```

Expected:

```
department=Computer
department=IT
```

Read a specific partition:

```
SELECT *
FROM students_partitioned
WHERE department='Computer';
```

### **Practical 4: Hive built-in operations**

Distinct:

```
SELECT DISTINCT department FROM students;
```

Limit:

```
SELECT * FROM students LIMIT 2;
```

Union:

```
SELECT name FROM students
WHERE department='IT'

UNION ALL

SELECT name FROM students
WHERE department='Computer';
```

CASE WHEN:

```
SELECT
    name,
    marks,
    CASE
        WHEN marks >= 90 THEN 'Excellent'
        WHEN marks >= 80 THEN 'Very Good'
        WHEN marks >= 70 THEN 'Good'
        ELSE 'Needs Improvement'
    END AS performance
FROM students;
```

BETWEEN:

```
SELECT *
FROM students
WHERE marks BETWEEN 80 AND 90;
```

IN:

```
SELECT *
FROM students
WHERE city IN ('Mumbai', 'Pune');
```

LIKE:

```
SELECT *
FROM students
WHERE name LIKE 'A%';
```

IS NULL:

```
SELECT *
FROM students
WHERE city IS NULL;
```

These four Hive practical topics have been completed successfully.

## **7. Remaining Hive practicals**

The following are the remaining practicals to complete your syllabus.

### **Practical 5: Hive Built-in Functions**

Next practical

Built-in functions are predefined operations used to manipulate data.

**A. String functions**

```
-- Convert to uppercase
SELECT UPPER(name) FROM students;

-- Convert to lowercase
SELECT LOWER(name) FROM students;

-- Find length of names
SELECT name, LENGTH(name) FROM students;

-- Extract part of a string
SELECT SUBSTR(name, 1, 3) FROM students;

-- Remove extra spaces
SELECT TRIM('  Rahul  ');

-- Concatenate strings
SELECT CONCAT(name, '-', department) FROM students;
```

**B. Mathematical functions**

```
SELECT ABS(-25);

SELECT ROUND(85.756, 2);

SELECT CEIL(85.2);

SELECT FLOOR(85.9);

SELECT POWER(2, 3);

SELECT SQRT(64);
```

**C. Aggregate functions**

```
SELECT COUNT(*) FROM students;

SELECT SUM(marks) FROM students;

SELECT AVG(marks) FROM students;

SELECT MIN(marks) FROM students;

SELECT MAX(marks) FROM students;
```

**D. Date functions**

```
SELECT CURRENT_DATE;

SELECT CURRENT_TIMESTAMP;

SELECT YEAR(DATE '2026-12-06');

SELECT MONTH(DATE '2026-12-06');

SELECT DAY(DATE '2026-12-06');

SELECT DATEDIFF(
    DATE '2026-12-06',
    DATE '2026-01-01'
);
```

**E. Complex data types**

Create a table with ARRAY, MAP and STRUCT:

```
CREATE TABLE complex_demo (
    student_id INT,
    subjects ARRAY<STRING>,
    marks MAP<STRING, INT>,
    address STRUCT<city:STRING, state:STRING>
);
```

Insert:

```
INSERT INTO complex_demo VALUES (
    1,
    ARRAY('Java', 'Python', 'Hadoop'),
    MAP('Java', 85, 'Python', 90),
    NAMED_STRUCT('city', 'Mumbai', 'state', 'Maharashtra')
);
```

Retrieve:

```
SELECT * FROM complex_demo;
```

Access individual elements:

```
SELECT subjects[0] FROM complex_demo;

SELECT marks['Java'] FROM complex_demo;

SELECT address.city FROM complex_demo;
```

### **Practical 6: Hive Views and Indexes**

**A. Create a view**

```
CREATE VIEW high_marks AS
SELECT student_id, name, department, marks
FROM students
WHERE marks >= 85;
```

Display views:

```
SHOW VIEWS;
```

Read view:

```
SELECT * FROM high_marks;
```

Describe:

```
DESCRIBE high_marks;
```

Drop:

```
DROP VIEW high_marks;
```

**B. Indexes – important version difference**

Apache Hive removed its traditional index feature in Hive 3.0. Therefore, Hive 4.1.0 does not support the old `CREATE INDEX` practical.

For your examination, understand the historical syntax:

```
CREATE INDEX index_name
ON TABLE table_name (column_name)
AS 'COMPACT'
WITH DEFERRED REBUILD;
```

This is legacy syntax, not a runnable Hive 4.1.0 command.

Modern alternatives include:

- Partitioning – separates data by column values.
- Bucketing – distributes records into a fixed number of files based on a column.
- ORC/Parquet columnar storage and their supported indexing/statistics mechanisms.

**C. Bucketing practical**

```
CREATE TABLE students_bucketed (
    student_id INT,
    name STRING,
    department STRING,
    city STRING,
    marks INT
)
CLUSTERED BY (student_id)
INTO 4 BUCKETS;
```

Enable bucketing:

```
SET hive.enforce.bucketing=true;
```

Insert:

```
INSERT INTO students_bucketed
SELECT * FROM students;
```

### **Practical 7: HiveQL – SELECT, WHERE, ORDER BY and GROUP BY**

**A. SELECT**

```
SELECT * FROM students;

SELECT name, marks FROM students;
```

**B. WHERE**

```
SELECT * FROM students
WHERE marks > 80;
```

**C. ORDER BY**

```
SELECT * FROM students
ORDER BY marks DESC;
```

**D. GROUP BY**

```
SELECT department, COUNT(*)
FROM students
GROUP BY department;
```

**E. GROUP BY with aggregate functions**

```
SELECT
    department,
    AVG(marks) AS average_marks,
    MAX(marks) AS highest_marks,
    MIN(marks) AS lowest_marks
FROM students
GROUP BY department;
```

**F. HAVING**

```
SELECT department, AVG(marks) AS average_marks
FROM students
GROUP BY department
HAVING AVG(marks) > 80;
```

**G. Combined query**

```
SELECT department, AVG(marks) AS average_marks
FROM students
WHERE city IN ('Mumbai', 'Pune')
GROUP BY department
HAVING AVG(marks) > 80
ORDER BY average_marks DESC;
```

### **Practical 8: HiveQL Joins**

For join practicals, create another table:

```
CREATE TABLE departments (
    department STRING,
    hod STRING
);
```

Insert:

```
INSERT INTO departments VALUES
('Computer', 'Mr. Sharma'),
('IT', 'Mrs. Patil');
```

**A. INNER JOIN**

Returns matching records from both tables.

```
SELECT
    s.name,
    s.department,
    d.hod
FROM students s
INNER JOIN departments d
ON s.department = d.department;
```

**B. LEFT JOIN**

Returns all records from the left table and matching records from the right table.

```
SELECT
    s.name,
    s.department,
    d.hod
FROM students s
LEFT JOIN departments d
ON s.department = d.department;
```

**C. RIGHT JOIN**

```
SELECT
    s.name,
    s.department,
    d.hod
FROM students s
RIGHT JOIN departments d
ON s.department = d.department;
```

**D. FULL OUTER JOIN**

```
SELECT
    s.name,
    s.department,
    d.hod
FROM students s
FULL OUTER JOIN departments d
ON s.department = d.department;
```

**E. CROSS JOIN**

```
SELECT
    s.name,
    d.hod
FROM students s
CROSS JOIN departments d;
```

## **8. Final practical completion tracker**

**Hive practical syllabus**

4 / 8 completed

# **50%**

Completed

**4 topics**

Remaining

**4 topics**

- 1\. Data Types
- 2\. Create Database and Table
- 3\. Hive Partitioning
- 4\. Hive Built-in Operations
- 5\. Hive Built-in Functions
- 6\. Hive Views and Indexes
- 7\. HiveQL SELECT, WHERE, ORDER BY, GROUP BY
- 8\. HiveQL Joins

**Separate Hadoop practical**

WordCount MapReduce – Completed

## **9. Important commands for another PC**

Keep this quick-reference section:

| Task                     | Command                                                   |
| ------------------------ | --------------------------------------------------------- |
| Start Docker environment | `docker compose up -d --build`                            |
| Enter container          | `docker exec -it hadoop-single-node bash`                 |
| Check Hadoop             | `hadoop version`                                          |
| Check Java               | `java -version`                                           |
| Check daemons            | `jps`                                                     |
| Check HDFS               | `hdfs dfs -ls /`                                          |
| Check YARN nodes         | `yarn node -list -all`                                    |
| Start HiveServer2        | `nohup hiveserver2 > /opt/hive/hiveserver2.log 2>&1 &`    |
| Connect Beeline          | `beeline -u jdbc:hive2://localhost:10000/default -n root` |
| Add required JAR         | `ADD JAR /opt/hive/lib/commons-collections-3.2.2.jar;`    |
| Select database          | `USE college;`                                            |
| Read table               | `SELECT * FROM students;`                                 |

**Data safety:** Do not use `docker compose down -v` when you want to preserve your HDFS data. The named Docker volume `hadoop_data` stores persistent HDFS data.

**Our next lesson will be Practical 5: Hive Built-in Functions.** We'll implement each function step by step, check its output, and update your completion percentage after you finish.