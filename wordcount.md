# **Hadoop WordCount Practical – Complete Setup Guide for Another PC**

You have successfully completed the Java MapReduce WordCount practical on your current PC. Now let's prepare a **reusable, step-by-step guide** so you can perform the same practical on another Windows 10/11 computer.

We'll use the same setup:

- Windows 10/11
- Docker Desktop
- Ubuntu 22.04 container
- OpenJDK 11
- Apache Hadoop 3.4.3
- HDFS
- YARN
- Java MapReduce WordCount

The advantage of this approach is that you don't need to install Hadoop directly on Windows. Docker runs the Hadoop environment for you.

## **1. Software requirements**

Install these on the new PC:

| Software            | Purpose                                           |
| ------------------- | ------------------------------------------------- |
| Docker Desktop      | Runs Hadoop inside a container                    |
| Windows PowerShell  | Executes Docker commands                          |
| Java 11             | Runs Java MapReduce programs inside the container |
| Apache Hadoop 3.4.3 | HDFS and MapReduce                                |

You do not need to separately install Java or Hadoop on Windows if the Docker image already contains them.

### **Install Docker Desktop**

[Docker Desktop Review 2026: Container Development Made Simple](https://images.openai.com/static-rsc-4/WUvbItBSu5-VKimWTjpPD-zxX33IHx_jTVc3RpgxFaR8ZmnDw5PZ0pBc4Fk3tcpHsNHYMOxK6waFpKEZ0_BEoazN5XFRnBIQrGFmEENP4bb9WNdl9ASIPb5UKr7Hru8oJeyNfP8ZZ7uFbsPRW16rzi2HhlK6VM74Lhp-bZt1jRE?purpose=inline)

**Docker Desktop**

[Download Docker Desktop](https://www.docker.com/products/docker-desktop/?utm_source=chatgpt.com)

1. Download Docker Desktop.
2. Install it using the WSL 2 backend.
3. Restart your computer if requested.
4. Open Docker Desktop and wait until it shows that Docker is running.

Verify in PowerShell:

```
docker --version
docker info
```

## **2. Copy your Hadoop practical project from the old PC**

On your current PC, open PowerShell:

```
cd C:\hadoop-practical
```

Check the project files:

```
Get-ChildItem
```

Your folder should contain the Docker build/configuration files, such as:

```
hadoop-practical/
│
├── Dockerfile
├── docker-compose.yml
├── WordCount.java
└── other Hadoop configuration files
```

The exact filenames may differ in your setup.

**Important:** Copy the complete `hadoop-practical` folder to the new PC using a USB drive, external drive, or network transfer.

You do not need to copy the existing container's HDFS data. We will create a fresh HDFS environment and upload the input file again.

## **3. Start Hadoop on the new PC**

On the new PC, open PowerShell and navigate to the copied folder:

```
cd C:\hadoop-practical
```

If your folder contains `docker-compose.yml`, run:

```
docker compose up -d --build
```

This will:

1. Build the Hadoop Docker image.
2. Create the Hadoop container.
3. Start the Hadoop environment.

Check the container:

```
docker ps
```

You should see:

```
hadoop-single-node
```

If the container already exists but is stopped:

```
docker start hadoop-single-node
```

## **4. Verify Java and Hadoop**

Run these commands in PowerShell:

**Check Java:**

```
docker exec -it hadoop-single-node java -version
```

Expected: OpenJDK 11.

**Check Hadoop:**

```
docker exec -it hadoop-single-node hadoop version
```

Expected: Hadoop 3.4.3.

## **5. Verify Hadoop daemons**

Run:

```
docker exec -it hadoop-single-node jps
```

Expected processes:

```
NameNode
DataNode
ResourceManager
NodeManager
Jps
```

Check YARN:

```
docker exec -it hadoop-single-node yarn node -list -all
```

Expected:

```
Total Nodes:1
hadoop-master:44521    RUNNING
```

The exact port number can differ.

## **6. Create the WordCount Java program**

Open Notepad on the new PC:

```
notepad WordCount.java
```

Paste the same Java source code you used on your original PC.

Use your existing WordCount.java file from the copied project folder rather than rewriting the program.

Copy the Java file into the container:

```
docker cp .\WordCount.java hadoop-single-node:/tmp/WordCount.java
```

## **7. Compile the Java program**

Enter the Hadoop container:

```
docker exec -it hadoop-single-node bash
```

You are now inside Ubuntu.

Run:

```
cd /tmp
```

Compile:

```
javac -classpath "$(hadoop classpath)" -d . WordCount.java
```

Verify the class files:

```
ls -l WordCount*.class
```

Expected:

```
WordCount.class
WordCount$WordMapper.class
WordCount$WordReducer.class
```

Create the JAR:

```
jar cf wordcount.jar WordCount*.class
```

Verify:

```
ls -lh wordcount.jar
```

Exit the container:

```
exit
```

## **8. Create the HDFS input directory**

Create an input text file inside the container:

```
docker exec -it hadoop-single-node bash -c "echo 'hello hadoop hello world hadoop practical' > /tmp/input.txt"
```

Create the HDFS directory:

```
docker exec -it hadoop-single-node hdfs dfs -mkdir -p /wordcount/input
```

Upload the file:

```
docker exec -it hadoop-single-node hdfs dfs -put -f /tmp/input.txt /wordcount/input/
```

Verify:

```
docker exec -it hadoop-single-node hdfs dfs -ls /wordcount/input
```

Read the input:

```
docker exec -it hadoop-single-node hdfs dfs -cat /wordcount/input/input.txt
```

Expected:

```
hello hadoop hello world hadoop practical
```

## **9. Execute the WordCount MapReduce program**

First, make sure the output directory does not already exist:

```
docker exec -it hadoop-single-node hdfs dfs -rm -r -f /wordcount/output
```

Now execute:

```
docker exec -it hadoop-single-node hadoop jar /tmp/wordcount.jar WordCount /wordcount/input /wordcount/output
```

Important

&#x20;Let the command finish. Do not press `Ctrl + C`.

You should eventually see:

```
Job job_... completed successfully
```

## **10. Verify the final output**

Run:

```
docker exec -it hadoop-single-node hdfs dfs -cat /wordcount/output/part-r-00000
```

Expected output:

## **WordCount Result**

| Word      | Frequency |
| --------- | --------- |
| hadoop    | 2         |
| hello     | 2         |
| practical | 1         |
| world     | 1         |

Practical successful

Check the success marker:

```
docker exec -it hadoop-single-node hdfs dfs -ls /wordcount/output
```

You should see `_SUCCESS` and `part-r-00000`.

## **11. Hadoop Web Interfaces**

Once Hadoop is running, open these URLs on the new PC:

| Service         | URL                                                                   |
| --------------- | --------------------------------------------------------------------- |
| NameNode        | [http://localhost:9870](http://localhost:9870?utm_source=chatgpt.com) |
| DataNode        | [http://localhost:9864](http://localhost:9864?utm_source=chatgpt.com) |
| ResourceManager | [http://localhost:8088](http://localhost:8088?utm_source=chatgpt.com) |
| NodeManager     | [http://localhost:8042](http://localhost:8042?utm_source=chatgpt.com) |

These addresses assume the Docker ports are mapped as they were on your original PC.

## **12. Practical command reference**

Keep this table for your lab practical or examination.

| Operation        | Command                                                                           |
| ---------------- | --------------------------------------------------------------------------------- |
| Start container  | `docker start hadoop-single-node`                                                 |
| Stop container   | `docker stop hadoop-single-node`                                                  |
| Enter container  | `docker exec -it hadoop-single-node bash`                                         |
| Check Java       | `docker exec -it hadoop-single-node java -version`                                |
| Check Hadoop     | `docker exec -it hadoop-single-node hadoop version`                               |
| Check daemons    | `docker exec -it hadoop-single-node jps`                                          |
| List HDFS files  | `docker exec -it hadoop-single-node hdfs dfs -ls /`                               |
| Read HDFS output | `docker exec -it hadoop-single-node hdfs dfs -cat /wordcount/output/part-r-00000` |

**Warning:** Do not run `docker compose down -v` unless you intentionally want to delete the persistent HDFS volume.

## **One important thing before you transfer the project**

I want to make sure the guide works exactly with your existing Docker setup, not a different Hadoop configuration.

On your **current PC**, run these two commands:

```
cd C:\hadoop-practical
Get-ChildItem
```

```
docker inspect hadoop-single-node --format '{{.Config.Image}}'
```

Share the output. I can then give you the exact transfer and startup instructions for your existing Docker project, including the files you must carry to another PC.
