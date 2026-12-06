# **Apache Pig Practical — Complete Implementation Guide**

This guide covers the complete Apache Pig practical, from environment setup and installation to executing Pig Latin queries and verifying expected outputs.

It is based on the Hadoop Docker environment and Pig version you have been using successfully.

**Environment details**

| Component        | Version / Configuration |
| ---------------- | ----------------------- |
| Operating system | Windows 10/11           |
| Container OS     | Ubuntu 22.04            |
| Hadoop           | 3.4.3                   |
| Apache Pig       | 0.18.0                  |
| Java             | OpenJDK 11              |
| Execution mode   | MapReduce               |
| HDFS address     | `hdfs://localhost:9000` |
| Docker container | `hadoop-single-node`    |

## **1. Practical syllabus**

| No. | Experiment                                   |
| --- | -------------------------------------------- |
| 1   | Introduction to Pig Latin and basic commands |
| 2   | Pig data types                               |
| 3   | Prepare and upload data to HDFS              |
| 4   | Create Pig scripts                           |
| 5   | Save and execute Pig scripts                 |
| 6   | Diagnostic operators                         |
| 7   | Grouping and aggregation                     |
| 8   | Joining datasets                             |
| 9   | Combining datasets                           |
| 10  | Splitting datasets                           |
| 11  | Filtering records                            |

## **2. Start Hadoop Docker container**

**Run in Windows PowerShell:**

```
docker exec -it hadoop-single-node bash
```

Expected prompt:

```
root@hadoop-master:/#
```

Check Java:

```
java -version
```

Check Hadoop:

```
hadoop version
```

Check HDFS:

```
hdfs dfs -ls /
```

Hadoop services and HDFS should already be running.

## **3. Configure Apache Pig**

If Pig is already installed in the container, configure its environment variables.

**Run inside Ubuntu container:**

```
export JAVA_HOME=/usr/lib/jvm/java-11-openjdk-amd64
export HADOOP_HOME=/opt/hadoop
export HADOOP_CONF_DIR=/opt/hadoop/etc/hadoop
export PIG_HOME=/opt/pig-0.18.0

export PATH=$JAVA_HOME/bin:$HADOOP_HOME/bin:$PIG_HOME/bin:$PATH

export PIG_CLASSPATH=/opt/hive/lib/commons-collections-3.2.2.jar
```

Verify Pig:

```
pig -version
```

Expected version:

```
Apache Pig version 0.18.0
```

**Note:** These commands configure the current shell session. If you open a new terminal, configure the environment again.

## **4. Prepare student dataset**

Create a CSV file:

```
cat > /tmp/students.csv <<'EOF'
1,Rahul,Computer,Mumbai,85
2,Priya,IT,Pune,90
3,Amit,Computer,Delhi,75
4,Sneha,IT,Mumbai,95
5,Arjun,Computer,Pune,80
EOF
```

Verify:

```
cat /tmp/students.csv
```

Expected output:

```
1,Rahul,Computer,Mumbai,85
2,Priya,IT,Pune,90
3,Amit,Computer,Delhi,75
4,Sneha,IT,Mumbai,95
5,Arjun,Computer,Pune,80
```

## **5. Upload dataset to HDFS**

Create the HDFS directory:

```
hdfs dfs -mkdir -p /pig/input
```

Upload the dataset:

```
hdfs dfs -put -f /tmp/students.csv /pig/input/students.csv
```

Verify:

```
hdfs dfs -ls /pig/input
```

Expected:

```
/pig/input/students.csv
```

Check file content:

```
hdfs dfs -cat /pig/input/students.csv
```

## **6. Start Apache Pig**

```
pig -x mapreduce
```

Expected prompt:

```
grunt>
```

**Important:** Execute all Pig Latin queries below at the `grunt>` prompt, not in Ubuntu Bash or Windows PowerShell.

## **7. Load student dataset**

```
students = LOAD '/pig/input/students.csv'
USING PigStorage(',')
AS (
    id:int,
    name:chararray,
    department:chararray,
    city:chararray,
    marks:double
);
```

Check records:

```
DUMP students;
```

Expected output:

```
(1,Rahul,Computer,Mumbai,85.0)
(2,Priya,IT,Pune,90.0)
(3,Amit,Computer,Delhi,75.0)
(4,Sneha,IT,Mumbai,95.0)
(5,Arjun,Computer,Pune,80.0)
```

## **8. Pig Latin basic operations**

### **8.1 Display records — DUMP**

```
DUMP students;
```

Displays all records in the dataset.

### **8.2 View schema — DESCRIBE**

```
DESCRIBE students;
```

Expected output:

```
students: {
    id: int,
    name: chararray,
    department: chararray,
    city: chararray,
    marks: double
}
```

### **8.3 Display selected columns — FOREACH and GENERATE**

```
student_names = FOREACH students GENERATE name, marks;
DUMP student_names;
```

Expected output:

```
(Rahul,85.0)
(Priya,90.0)
(Amit,75.0)
(Sneha,95.0)
(Arjun,80.0)
```

### **8.4 Filter records**

```
high_scorers = FILTER students BY marks >= 85;
DUMP high_scorers;
```

Expected output:

```
(1,Rahul,Computer,Mumbai,85.0)
(2,Priya,IT,Pune,90.0)
(4,Sneha,IT,Mumbai,95.0)
```

## **9. Pig data types**

Pig supports simple and complex data types.

| Data type | Description              | Example                 |
| --------- | ------------------------ | ----------------------- |
| int       | Integer number           | 10                      |
| long      | Large integer            | 100000                  |
| float     | Decimal number           | 10.5                    |
| double    | Double-precision decimal | 85.5                    |
| chararray | String                   | Rahul                   |
| bytearray | Raw bytes                | Binary data             |
| boolean   | True or false            | true                    |
| tuple     | Ordered collection       | `(1,Rahul,85)`          |
| bag       | Collection of tuples     | `{(1,Rahul),(2,Priya)}` |
| map       | Key-value pairs          | \`[name#Rahul]          |

### **9.1 Tuple example**

```
student_tuple = FOREACH students GENERATE
    TOTUPLE(id, name, marks);

DUMP student_tuple;
```

Expected:

```
((1,Rahul,85.0))
((2,Priya,90.0))
((3,Amit,75.0))
((4,Sneha,95.0))
((5,Arjun,80.0))
```

### **9.2 Map example**

```
student_map = FOREACH students GENERATE
    TOMAP('name', name, 'city', city);

DUMP student_map;
```

Expected:

```
([name#Rahul,city#Mumbai])
([name#Priya,city#Pune])
([name#Amit,city#Delhi])
([name#Sneha,city#Mumbai])
([name#Arjun,city#Pune])
```

## **10. Diagnostic operators**

Diagnostic operators help developers understand data, schemas and execution plans.

### **10.1 DUMP**

```
DUMP students;
```

Displays actual records.

### **10.2 DESCRIBE**

```
DESCRIBE students;
```

Displays the schema.

### **10.3 EXPLAIN**

```
EXPLAIN students;
```

Displays the logical plan, physical plan and MapReduce execution plan.

### **10.4 ILLUSTRATE**

```
ILLUSTRATE students;
```

Displays sample data flow and how records move through the Pig execution pipeline.

## **11. Grouping and aggregation**

### **11.1 GROUP BY department**

```
grouped_students = GROUP students BY department;

DUMP grouped_students;
```

Expected output (record order may vary):

```
(IT,{(2,Priya,IT,Pune,90.0),(4,Sneha,IT,Mumbai,95.0)})
(Computer,{(1,Rahul,Computer,Mumbai,85.0),(3,Amit,Computer,Delhi,75.0),(5,Arjun,Computer,Pune,80.0)})
```

### **11.2 Count students per department**

```
department_count = FOREACH grouped_students GENERATE
    group AS department,
    COUNT(students) AS total_students;

DUMP department_count;
```

Expected:

```
(IT,2)
(Computer,3)
```

### **11.3 GROUP ALL**

```
all_students = GROUP students ALL;
DUMP all_students;
```

This groups every student into one global group.

### **11.4 Calculate average marks**

```
average_marks = FOREACH all_students GENERATE
    AVG(students.marks);

DUMP average_marks;
```

Expected:

```
(85.0)
```

## **12. Joining datasets**

JOIN combines records from two datasets using a common column.

### **12.1 Prepare department dataset**

**Run inside Ubuntu container:**

```
cat > /tmp/departments.csv <<'EOF'
Computer,Dr Sharma,Block A
IT,Dr Mehta,Block B
EOF
```

Upload to HDFS:

```
hdfs dfs -put -f /tmp/departments.csv /pig/input/departments.csv
```

Verify:

```
hdfs dfs -cat /pig/input/departments.csv
```

Expected:

```
Computer,Dr Sharma,Block A
IT,Dr Mehta,Block B
```

### **12.2 Load department data in Pig**

At `grunt>`:

```
departments = LOAD '/pig/input/departments.csv'
USING PigStorage(',')
AS (
    department:chararray,
    hod:chararray,
    building:chararray
);
```

### **12.3 INNER JOIN**

```
joined_data = JOIN students BY department,
departments BY department;

DUMP joined_data;
```

Expected output (order may vary):

```
(1,Rahul,Computer,Mumbai,85.0,Computer,Dr Sharma,Block A)
(2,Priya,IT,Pune,90.0,IT,Dr Mehta,Block B)
(3,Amit,Computer,Delhi,75.0,Computer,Dr Sharma,Block A)
(4,Sneha,IT,Mumbai,95.0,IT,Dr Mehta,Block B)
(5,Arjun,Computer,Pune,80.0,Computer,Dr Sharma,Block A)
```

### **12.4 LEFT OUTER JOIN**

```
left_joined = JOIN students BY department
LEFT OUTER, departments BY department;

DUMP left_joined;
```

Expected: All 5 students appear with matching department details. If a student has no matching department, the right-side fields will be `null`.

### **Other JOIN types**

Pig also supports:

- `RIGHT OUTER JOIN` — retains all records from the right relation.
- `FULL OUTER JOIN` — retains all records from both relations, including unmatched records.

## **13. Combining datasets**

The UNION operator combines two relations with compatible schemas.

### **13.1 Create two student relations**

At `grunt>`:

```
computer_students = FILTER students BY department == 'Computer';

it_students = FILTER students BY department == 'IT';
```

### **13.2 UNION**

```
all_students = UNION computer_students, it_students;

DUMP all_students;
```

Expected output (order may vary):

```
(1,Rahul,Computer,Mumbai,85.0)
(2,Priya,IT,Pune,90.0)
(3,Amit,Computer,Delhi,75.0)
(4,Sneha,IT,Mumbai,95.0)
(5,Arjun,Computer,Pune,80.0)
```

**Explanation:** UNION combines the records from both relations. Unlike DISTINCT, UNION does not automatically remove duplicate records.

## **14. Splitting datasets**

SPLIT divides one relation into multiple relations based on conditions.

### **14.1 SPLIT students by marks**

```
SPLIT students INTO
    high_marks IF marks >= 85,
    low_marks IF marks < 85;
```

### **14.2 Display high marks**

```
DUMP high_marks;
```

Expected:

```
(1,Rahul,Computer,Mumbai,85.0)
(2,Priya,IT,Pune,90.0)
(4,Sneha,IT,Mumbai,95.0)
```

### **14.3 Display low marks**

```
DUMP low_marks;
```

Expected:

```
(3,Amit,Computer,Delhi,75.0)
(5,Arjun,Computer,Pune,80.0)
```

**Explanation:** SPLIT creates separate relations based on conditions. Here, students scoring at least 85 go into `high_marks`, and the remaining students go into `low_marks`.

## **15. LIMIT operator**

LIMIT restricts the number of records in the output.

```
first_three = LIMIT students 3;

DUMP first_three;
```

Expected:

```
(1,Rahul,Computer,Mumbai,85.0)
(2,Priya,IT,Pune,90.0)
(3,Amit,Computer,Delhi,75.0)
```

The first three records are returned. In a distributed dataset, the records selected by LIMIT are not necessarily guaranteed to be in a particular order unless you sort first.

## **16. DISTINCT operator**

DISTINCT removes duplicate records.

```
unique_departments = FOREACH students GENERATE department;

unique_departments = DISTINCT unique_departments;

DUMP unique_departments;
```

Expected:

```
(IT)
(Computer)
```

## **17. STORE operator — Save output in HDFS**

STORE permanently saves a Pig relation to HDFS.

For example, save high-scoring students:

```
STORE high_scorers INTO '/pig/output/high_scorers'
USING PigStorage(',');
```

Expected message:

```
Successfully stored 3 records
Success!
```

Verify from Ubuntu Bash (open another terminal if Pig is still running):

```
hdfs dfs -ls /pig/output/high_scorers
```

Read the saved file:

```
hdfs dfs -cat /pig/output/high_scorers/part-*
```

Expected records:

```
1,Rahul,Computer,Mumbai,85.0
2,Priya,IT,Pune,90.0
4,Sneha,IT,Mumbai,95.0
```

**Important:** Pig's STORE normally fails if the destination directory already exists. Before repeating the experiment, remove the old output directory:

```
hdfs dfs -rm -r -f /pig/output/high_scorers
```

Then execute the STORE command again.

## **18. Create a complete Pig script**

You can save all your practical queries in a `.pig` file and execute them together.

### **Step 1: Create a directory**

**Run inside Ubuntu Bash:**

```
mkdir -p /opt/pig-practical
```

### **Step 2: Create the script**

```
cat > /opt/pig-practical/pig-practical.pig <<'EOF'

-- 1. Load student dataset

students = LOAD '/pig/input/students.csv'
USING PigStorage(',')
AS (
    id:int,
    name:chararray,
    department:chararray,
    city:chararray,
    marks:double
);

-- 2. Display all records

DUMP students;

-- 3. Display schema

DESCRIBE students;

-- 4. Select columns

student_names = FOREACH students GENERATE name, marks;
DUMP student_names;

-- 5. Filter students

high_scorers = FILTER students BY marks >= 85;
DUMP high_scorers;

-- 6. Unique departments

unique_departments = FOREACH students GENERATE department;
unique_departments = DISTINCT unique_departments;
DUMP unique_departments;

-- 7. Group by department

grouped_students = GROUP students BY department;
DUMP grouped_students;

-- 8. Count students per department

department_count = FOREACH grouped_students GENERATE
    group AS department,
    COUNT(students) AS total_students;
DUMP department_count;

-- 9. Load department dataset

departments = LOAD '/pig/input/departments.csv'
USING PigStorage(',')
AS (
    department:chararray,
    hod:chararray,
    building:chararray
);

-- 10. Inner join

joined_data = JOIN students BY department,
departments BY department;
DUMP joined_data;

-- 11. Left outer join

left_joined = JOIN students BY department
LEFT OUTER, departments BY department;
DUMP left_joined;

-- 12. Combining datasets using UNION

computer_students = FILTER students BY department == 'Computer';
it_students = FILTER students BY department == 'IT';

all_students = UNION computer_students, it_students;
DUMP all_students;

-- 13. Splitting datasets

SPLIT students INTO
    high_marks IF marks >= 85,
    low_marks IF marks < 85;

DUMP high_marks;
DUMP low_marks;

-- 14. Limit records

first_three = LIMIT students 3;
DUMP first_three;

-- 15. Store output in HDFS

STORE high_scorers INTO '/pig/output/high_scorers'
USING PigStorage(',');

EOF
```

### **Step 3: Remove previous output, if it exists**

```
hdfs dfs -rm -r -f /pig/output/high_scorers
```

### **Step 4: Execute the complete script**

```
pig -x mapreduce /opt/pig-practical/pig-practical.pig
```

Expected final message:

```
Successfully stored 3 records
Success!
```

The script runs all the operations and saves the high-scoring students in HDFS.

## **19. Installation procedure for another computer**

If you want to reproduce this practical on another PC, follow these steps.

**Prerequisites:**

- Windows 10/11
- Docker Desktop
- Your Hadoop Docker image or an equivalent Hadoop environment
- Java 11 inside the container

Your existing Docker image already contains Pig, so you do not need to install it again on your current machine.

If Pig is not installed in a new Ubuntu Hadoop container, you can install it with:

```
cd /opt

wget https://archive.apache.org/dist/pig/pig-0.18.0/pig-0.18.0.tar.gz

tar -xzf pig-0.18.0.tar.gz

mv pig-0.18.0 pig-0.18.0
```

If the archive extracts directly to `/opt/pig-0.18.0`, the `mv` command is unnecessary.

Configure:

```
export JAVA_HOME=/usr/lib/jvm/java-11-openjdk-amd64
export HADOOP_HOME=/opt/hadoop
export HADOOP_CONF_DIR=/opt/hadoop/etc/hadoop
export PIG_HOME=/opt/pig-0.18.0

export PATH=$JAVA_HOME/bin:$HADOOP_HOME/bin:$PIG_HOME/bin:$PATH

export PIG_CLASSPATH=/opt/hive/lib/commons-collections-3.2.2.jar
```

Verify:

```
pig -version
```

Then prepare HDFS input files using Sections 4 and 5 and execute the script from Section 18.

## **20. Final practical completion checklist**

{@body const tasks = ["Start Docker Hadoop container","Verify Java and Hadoop","Configure Apache Pig","Prepare student CSV dataset","Upload dataset to HDFS","Load data using PigStorage","Execute DUMP and DESCRIBE","Practice Pig data types","Execute EXPLAIN and ILLUSTRATE","Perform GROUP BY and COUNT","Perform INNER JOIN","Perform LEFT OUTER JOIN","Perform FILTER","Perform DISTINCT","Perform LIMIT","Perform UNION","Perform SPLIT","Save output using STORE","Create and execute complete Pig script"]}\
{@body const [done,setDone] = DIL.useState([true,true,true,true,true,true,true,true,true,true,true,true,true,true,false,false,false,false,false])}\
\<box border radius="lg" padding={3} gap={3}>\
\<row align="center" justify="between">\
**Practical completion tracker**\
\<badge color={done.every(Boolean) ? "success" : "info"}>{done.filter(Boolean).length}/{tasks.length} completed\</badge>\
\</row>\
\<box background="surface-tertiary" radius="full" height="8px" clip>\
\<box background="#16A34A" height="8px" radius="full" width={`$DIL1%`} />

Reset checklist

**Your actual progress:** You have already successfully executed the setup, data loading, Pig data types, script execution, diagnostic operators, grouping, aggregation, both joins, FILTER and DISTINCT. LIMIT, UNION, SPLIT, STORE and the complete combined script remain to be verified.

**Practical conclusion:** Apache Pig is used to process large datasets stored in HDFS through a high-level language called Pig Latin. Pig converts Pig Latin statements into execution jobs that Hadoop can run.

You can use this guide as your complete lab reference, including commands, explanations and expected outputs.


tableau practical:- 
https://chatgpt.com/share/6b159d9b-d148-83ee-b393-9f7cb280ad23