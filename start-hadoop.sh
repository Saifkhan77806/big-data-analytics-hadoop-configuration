#!/bin/bash

#!/bin/bash

set -e

export JAVA_HOME=/usr/lib/jvm/java-11-openjdk-amd64
export HADOOP_HOME=/opt/hadoop
export HADOOP_CONF_DIR=$HADOOP_HOME/etc/hadoop
export PATH=$PATH:$HADOOP_HOME/bin:$HADOOP_HOME/sbin

echo "=================================="
echo " Starting Hadoop Environment"
echo "=================================="

echo "Java version:"
java -version

echo "Hadoop version:"
hadoop version

# Format NameNode only on first startup
if [ ! -f /data/hdfs/namenode/current/VERSION ]; then
    echo "Formatting HDFS NameNode..."
    hdfs namenode -format -force -nonInteractive
fi

echo "Starting HDFS NameNode..."
hdfs --daemon start namenode

sleep 5

echo "Starting HDFS DataNode..."
hdfs --daemon start datanode

sleep 5

echo "Starting YARN ResourceManager..."
yarn --daemon start resourcemanager

sleep 5

echo "Starting YARN NodeManager..."
yarn --daemon start nodemanager

echo "=================================="
echo " Hadoop Services Started"
echo "=================================="

jps

tail -F $HADOOP_HOME/logs/*.log
