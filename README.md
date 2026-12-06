I'll prepare this as a **GitHub-ready Hadoop practical project** using the setup we completed:

- Ubuntu 22.04 Linux environment inside Docker
- OpenJDK 11
- Apache Hadoop 3.4.3
- HDFS: NameNode and DataNode
- YARN: ResourceManager and NodeManager
- MapReduce example

**Important:** This is an Apache Hadoop installation, not Cloudera CDH. I'll document that honestly so your GitHub repository and practical journal accurately describe what you installed.

The documentation will include the aim, requirements, architecture, installation steps, configuration explanations, all terminal commands, verification steps, and a practical conclusion. I'll also include the configuration and startup files so you can push the project to GitHub.

GitHub project package created

## **1. Download your complete project**

**hadoop-linux-practical-github.zip**

README, Docker configuration, Hadoop XML files, startup script and command checklist

Download complete GitHub project⁠

The ZIP contains:

| File                     | Purpose                              |
| ------------------------ | ------------------------------------ |
| `README.md`              | Complete practical documentation     |
| `Dockerfile`             | Ubuntu, Java and Hadoop installation |
| `docker-compose.yml`     | Container and port configuration     |
| `start-hadoop.sh`        | Starts Hadoop services               |
| `config/core-site.xml`   | Core Hadoop configuration            |
| `config/hdfs-site.xml`   | HDFS configuration                   |
| `config/mapred-site.xml` | MapReduce configuration              |
| `config/yarn-site.xml`   | YARN configuration                   |
| `COMMANDS.txt`           | All practical commands               |
| `.dockerignore`          | Docker build exclusions              |

## **2. Commands to execute your practical**

These are the main commands in the correct order.

**A. Build and start Hadoop**

```
cd C:\hadoop-practical

docker compose build hadoop

docker compose up -d

docker ps
```

**B. Verify Java, Hadoop and services**

```
docker exec -it hadoop-single-node java -version

docker exec -it hadoop-single-node hadoop version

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

**C. Create an HDFS directory**

```
docker exec -it hadoop-single-node hdfs dfs -mkdir -p /student

docker exec -it hadoop-single-node hdfs dfs -ls /
```

**D. Upload a sample file**

```
docker exec -it hadoop-single-node bash -lc "printf 'hello hadoop hello world\nhadoop mapreduce practical\n' > /tmp/input.txt"

docker exec -it hadoop-single-node hdfs dfs -put -f /tmp/input.txt /student/

docker exec -it hadoop-single-node hdfs dfs -cat /student/input.txt
```

**E. Execute MapReduce WordCount**

```
docker exec -it hadoop-single-node hdfs dfs -mkdir -p /input

docker exec -it hadoop-single-node hdfs dfs -put -f /tmp/input.txt /input/

docker exec -it hadoop-single-node hdfs dfs -rm -r -f /output

docker exec -it hadoop-single-node hadoop jar /opt/hadoop/share/hadoop/mapreduce/hadoop-mapreduce-examples-3.4.3.jar wordcount /input /output

docker exec -it hadoop-single-node hdfs dfs -cat /output/part-r-00000
```

## **3. Push the project to GitHub**

After extracting the ZIP, open PowerShell in the project directory.

```
git init

git add .

git commit -m "Add Hadoop Linux setup and configuration practical"

git branch -M main

git remote add origin https://github.com/YOUR_USERNAME/hadoop-linux-practical.git

git push -u origin main
```

Replace `YOUR_USERNAME` with your GitHub username. Create the empty repository on GitHub first.

## **4. Screenshots for your practical journal**

Capture these screenshots from your actual environment:

1. Java version and Hadoop version.
2. `jps` showing all four Hadoop services.
3. NameNode web interface — `http://localhost:9870`.
4. ResourceManager web interface — `http://localhost:8088`.
5. HDFS directory listing.
6. Sample file uploaded to HDFS.
7. Successful MapReduce WordCount execution.
8. WordCount output.

## **5. One important point before submission**

Your current setup is **Apache Hadoop 3.4.3 on Ubuntu**, not Cloudera. The README explains this distinction.

Also, your Hadoop services are running, but the final HDFS upload and WordCount demonstration still need to be executed. Once those succeed, capture the screenshots and your practical will have a complete working demonstration.

**My suggestion:** Keep this repository public on GitHub. It demonstrates Linux, Docker, Hadoop configuration, HDFS, YARN and MapReduce—not just installation.

1. https://chatgpt.com/share/6b152014-2ae0-83ee-b7c5-7f87e6ed9d60
2. https://chatgpt.com/share/6b152005-f1a0-83ec-8cf3-4cef8b03718f
