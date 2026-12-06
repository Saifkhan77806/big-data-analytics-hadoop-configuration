Below is your complete **Apache Spark practical implementation guide**, prepared so you can reproduce the same practical on another PC, starting from Docker installation through Spark RDD queries and expected outputs.

# **Apache Spark Practical Guide**



Complete practical

Beginner-friendly



**Practical title:** Implement Spark RDD, Actions and Transformations on RDD.

## **1. Objective**

To install and configure Apache Spark with Hadoop and perform the following operations:

1. Create RDDs.
2. Perform RDD transformations.
3. Perform RDD actions.
4. Read data from Hadoop HDFS.
5. Process CSV data using Spark.

## **2. Software requirements**

| Software         | Version       |
| ---------------- | ------------- |
| Operating system | Windows 10/11 |
| Docker Desktop   | Latest stable |
| Ubuntu container | Ubuntu 22.04  |
| Hadoop           | 3.4.3         |
| Apache Spark     | 3.5.8         |
| Java             | OpenJDK 11    |
| Python           | 3.10.12       |

We use Docker so that Hadoop and Spark can run inside an isolated Ubuntu environment without installing them directly on Windows.

## **3. Start the Hadoop container**

### **Step 3.1: Open Windows PowerShell**

Create a working directory:

```
mkdir C:\hadoop-practical
cd C:\hadoop-practical
```

### **Step 3.2: Start Docker Desktop**

Make sure Docker Desktop is running.

Check Docker:

```
docker --version
```

Check the Hadoop container:

```
docker ps -a
```

If your existing container is present, start it:

```
docker start hadoop-single-node
```

Enter the container:

```
docker exec -it hadoop-single-node bash
```

Expected prompt:

```
root@hadoop-master:/#
```

If you are setting up a completely new PC, first create the Hadoop container using your previously prepared Hadoop Docker image and configuration. The remaining steps assume Hadoop 3.4.3 is already installed at `/opt/hadoop`.

## **4. Verify Java and Hadoop**

**Where:** Ubuntu container Bash.

Check Java:

```
java -version
```

Expected output:

```
openjdk version "11.0.33.1"
```

Check Hadoop:

```
hadoop version
```

Expected output should contain:

```
Hadoop 3.4.3
```

Check HDFS:

```
hdfs dfs -ls /
```

Expected output: HDFS root directory listing without connection errors.

## **5. Install Apache Spark 3.5.8**

### **Step 5.1: Check Python**

```
python3 --version
```

Expected:

```
Python 3.10.12
```

### **Step 5.2: Navigate to&#x20;**`/opt`

```
cd /opt
```

### **Step 5.3: Download Spark**

```
wget https://archive.apache.org/dist/spark/spark-3.5.8/spark-3.5.8-bin-hadoop3.tgz
```

### **Step 5.4: Extract the archive**

```
tar -xzf spark-3.5.8-bin-hadoop3.tgz
```

### **Step 5.5: Rename the directory**

```
mv spark-3.5.8-bin-hadoop3 spark
```

### **Step 5.6: Verify installation**

```
ls /opt/spark/bin
```

Expected files include:

```
pyspark
spark-shell
spark-submit
spark-class
spark-sql
```

## **6. Configure Spark environment variables**

Execute the following commands in Ubuntu Bash:

```
export JAVA_HOME=/usr/lib/jvm/java-11-openjdk-amd64
export HADOOP_HOME=/opt/hadoop
export HADOOP_CONF_DIR=/opt/hadoop/etc/hadoop
export SPARK_HOME=/opt/spark
export PYSPARK_PYTHON=python3

export PATH=$JAVA_HOME/bin:$HADOOP_HOME/bin:$SPARK_HOME/bin:$SPARK_HOME/sbin:$PATH
```

### **Verify Spark installation**

```
spark-submit --version
```

Expected:

```
version 3.5.8
Using Scala version 2.12.18
```

Run:

```
pyspark --version
```

Expected:

```
version 3.5.8
```

## **7. Start the PySpark shell**

Execute:

```
pyspark --master local[2]
```

Expected output:

```
Python 3.10.12

Spark context Web UI available at http://hadoop-master:4040

Spark context available as 'sc'
SparkSession available as 'spark'.

>>>
```

Spark is running

**Important:** All Python queries below must be executed at the `>>>` prompt, not in Ubuntu Bash.

# **8. Create an RDD**

**RDD:** Resilient Distributed Dataset.

RDD is Spark's fundamental distributed data structure. It allows data to be processed in parallel across multiple partitions.

### **Query**

```
numbers = sc.parallelize([1, 2, 3, 4, 5])
```

Display the RDD:

```
numbers.collect()
```

Expected output:

```
[1, 2, 3, 4, 5]
```

Explanation:

- `sc`: SparkContext.
- `parallelize()`: Creates an RDD from a Python collection.
- `collect()`: Retrieves all elements from the RDD.

# **9. RDD Transformations**

Transformations create new RDDs from existing RDDs.

### **9.1 Map transformation**

**Objective:** Multiply each number by 2.

Query:

```
doubled = numbers.map(lambda x: x * 2)doubled.collect()
```

Expected output:

```
[2, 4, 6, 8, 10]
```

### **9.2 Filter transformation**

**Objective:** Retrieve even numbers.

Query:

```
even_numbers = numbers.filter(lambda x: x % 2 == 0)even_numbers.collect()
```

Expected output:

```
[2, 4]
```

### **9.3 FlatMap transformation**

**Objective:** Split sentences into individual words.

Query:

```
words = sc.parallelize(["Hello Spark", "Big Data", "Hadoop"])result = words.flatMap(lambda x: x.split(" "))result.collect()
```

Expected output:

```
['Hello', 'Spark', 'Big', 'Data', 'Hadoop']
```

### **9.4 Distinct transformation**

**Objective:** Remove duplicate elements.

Query:

```
duplicate_numbers = sc.parallelize([1, 2, 2, 3, 3, 4, 5, 5])unique_numbers = duplicate_numbers.distinct()unique_numbers.collect()
```

Expected output (order may vary):

```
[1, 2, 3, 4, 5]
```

### **9.5 SortBy transformation**

**Objective:** Sort numbers in ascending order.

Query:

```
unsorted = sc.parallelize([50, 10, 40, 20, 30])sorted_numbers = unsorted.sortBy(lambda x: x)sorted_numbers.collect()
```

Expected output:

```
[10, 20, 30, 40, 50]
```

# **10. RDD Actions**

Actions execute RDD computations and return results to the driver.

Use the previously created `numbers` RDD.

### **10.1 Collect()**

Returns all elements.

```
numbers.collect()
```

Expected:

```
[1, 2, 3, 4, 5]
```

### **10.2 Count()**

Returns the number of elements.

```
numbers.count()
```

Expected:

```
5
```

### **10.3 First()**

Returns the first element.

```
numbers.first()
```

Expected:

```
1
```

### **10.4 Take()**

Returns the first specified number of elements.

```
numbers.take(3)
```

Expected:

```
[1, 2, 3]
```

### **10.5 Reduce()**

Combines all elements using a function.

```
numbers.reduce(lambda a, b: a + b)
```

Expected:

```
15
```

### **10.6 TakeOrdered()**

Returns the smallest specified number of elements.

```
unsorted.takeOrdered(3)
```

Expected:

```
[10, 20, 30]
```

## **11. Prepare CSV data in HDFS**

Now we will use an actual CSV file instead of manually creating RDD data.

### **Step 11.1: Exit PySpark**

```
exit()
```

You should return to Ubuntu Bash.

### **Step 11.2: Create a CSV file**

```
cat > /tmp/students.csv <<'EOF'
1,Rahul,Computer,Mumbai,85
2,Priya,IT,Pune,90
3,Amit,Computer,Delhi,75
4,Sneha,IT,Mumbai,95
5,Arjun,Computer,Pune,80
EOF
```

### **Step 11.3: Create an HDFS directory**

```
hdfs dfs -mkdir -p /spark/input
```

### **Step 11.4: Upload CSV file to HDFS**

```
hdfs dfs -put -f /tmp/students.csv /spark/input/students.csv
```

### **Step 11.5: Verify the uploaded file**

```
hdfs dfs -ls /spark/input
```

Expected output:

```
/spark/input/students.csv
```

Display the file:

```
hdfs dfs -cat /spark/input/students.csv
```

Expected output:

```
1,Rahul,Computer,Mumbai,85
2,Priya,IT,Pune,90
3,Amit,Computer,Delhi,75
4,Sneha,IT,Mumbai,95
5,Arjun,Computer,Pune,80
```

# **12. Read HDFS data using Spark**

Start PySpark again:

```
pyspark --master local[2]
```

### **Step 12.1: Read the CSV file**

At the `>>>` prompt:

```
students = sc.textFile("hdfs://localhost:9000/spark/input/students.csv")
```

Display the records:

```
students.collect()
```

Expected output:

```
[ '1,Rahul,Computer,Mumbai,85', '2,Priya,IT,Pune,90', '3,Amit,Computer,Delhi,75', '4,Sneha,IT,Mumbai,95', '5,Arjun,Computer,Pune,80']
```

Explanation:

`sc.textFile()` reads a text file from HDFS and creates an RDD.

# **13. Perform operations on HDFS data**

### **13.1 Display all student records**

```
students.collect()
```

Expected: All five student records.

### **13.2 Filter students scoring more than 80**

```
high_scorers = students.filter(lambda x: int(x.split(",")[4]) > 80)high_scorers.collect()
```

Expected output:

```
[ '1,Rahul,Computer,Mumbai,85', '2,Priya,IT,Pune,90', '4,Sneha,IT,Mumbai,95']
```

### **13.3 Extract student names**

```
student_names = students.map(lambda x: x.split(",")[1])student_names.collect()
```

Expected output:

```
['Rahul', 'Priya', 'Amit', 'Sneha', 'Arjun']
```

### **13.4 Count total students**

```
students.count()
```

Expected output:

```
5
```

### **13.5 Calculate average marks**

```
marks = students.map(lambda x: int(x.split(",")[4]))total_marks = marks.reduce(lambda a, b: a + b)average_marks = total_marks / marks.count()average_marks
```

Expected output:

```
85.0
```

# **14. Final verification exercise**

Execute this complete program in PySpark:

```
data = sc.parallelize([10, 20, 30, 40, 50, 60, 70, 80, 90, 100])# Transformation: Multiply by 2doubled = data.map(lambda x: x * 2)# Transformation: Filter values greater than 100filtered = doubled.filter(lambda x: x > 100)# Action: Display valuesfiltered.collect()# Action: Count recordsfiltered.count()# Action: Calculate sumfiltered.reduce(lambda a, b: a + b)
```

Expected outputs:

```
[120, 140, 160, 180, 200]5800
```

If all outputs match, your practical is successfully completed.

# **15. Important viva questions**

| Question                                    | Answer                                                                                                     |
| ------------------------------------------- | ---------------------------------------------------------------------------------------------------------- |
| What is Apache Spark?                       | An open-source distributed data processing engine.                                                         |
| What is RDD?                                | Resilient Distributed Dataset.                                                                             |
| What is SparkContext?                       | The entry point for creating RDDs and connecting to Spark.                                                 |
| What is `parallelize()`?                    | Creates an RDD from a local collection.                                                                    |
| What is `textFile()`?                       | Reads a text file into an RDD.                                                                             |
| What is a transformation?                   | An operation that creates a new RDD.                                                                       |
| What is an action?                          | An operation that triggers execution and returns a result or writes output.                                |
| What is lazy evaluation?                    | Spark delays executing transformations until an action is called.                                          |
| Difference between `map()` and `flatMap()`? | `map()` produces one result per input element; `flatMap()` can produce multiple results and flattens them. |
| What does `filter()` do?                    | Selects elements satisfying a condition.                                                                   |
| What does `reduce()` do?                    | Aggregates elements using a function.                                                                      |
| Can Spark read HDFS data?                   | Yes, Spark can read and process files stored in HDFS.                                                      |

## **16. Practical completion checklist**

**Practical checklist**

Reference guide

Check items as you complete them on another PC.

**13/13**

Docker container started

Java and Hadoop verified

Spark 3.5.8 installed

Environment variables configured

PySpark shell started

RDD created using parallelize()

map() and filter() executed

flatMap(), distinct() and sortBy() executed

RDD actions executed

CSV file uploaded to HDFS

Spark read data from HDFS

HDFS data processed

Final verification completed

## **17. Conclusion (for practical journal)**

The Apache Spark environment was successfully installed and configured with Hadoop. RDDs were created and various transformations and actions were performed. Data was read from Hadoop Distributed File System (HDFS), and operations such as filtering, extracting student names, counting records and calculating average marks were successfully executed using PySpark.

**Result:** Successfully implemented Apache Spark RDD, transformations and actions with HDFS integration.

**Important setup note:** The environment-variable exports in this guide apply to the current Bash session. If you close the container terminal and open a new session, execute the exports again before starting PySpark. Also, preserve your existing Docker volume and HDFS data when restarting the environment.