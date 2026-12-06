
FROM ubuntu:22.04

ENV DEBIAN_FRONTEND=noninteractive

RUN apt-get update && apt-get install -y \
    openjdk-11-jdk \
    openssh-server \
    wget \
    curl \
    procps \
    net-tools \
    pdsh \
    rsync \
    && rm -rf /var/lib/apt/lists/*

ENV JAVA_HOME=/usr/lib/jvm/java-11-openjdk-amd64
ENV HADOOP_VERSION=3.4.3
ENV HADOOP_HOME=/opt/hadoop
ENV HADOOP_MAPRED_HOME=/opt/hadoop
ENV HADOOP_CONF_DIR=/opt/hadoop/etc/hadoop
ENV PATH=$PATH:$HADOOP_HOME/bin:$HADOOP_HOME/sbin

RUN wget -q \
    https://archive.apache.org/dist/hadoop/common/hadoop-3.4.3/hadoop-3.4.3.tar.gz \
    -O /tmp/hadoop.tar.gz \
    && tar -xzf /tmp/hadoop.tar.gz -C /opt \
    && mv /opt/hadoop-3.4.3 /opt/hadoop \
    && rm /tmp/hadoop.tar.gz

RUN mkdir -p /data/hdfs/namenode \
    /data/hdfs/datanode \
    /var/run/sshd

COPY config/ $HADOOP_CONF_DIR/
COPY start-hadoop.sh /start-hadoop.sh

RUN chmod +x /start-hadoop.sh \
    && echo "export JAVA_HOME=/usr/lib/jvm/java-11-openjdk-amd64" >> $HADOOP_HOME/etc/hadoop/hadoop-env.sh

EXPOSE 9870 9864 8088 8042 9000

CMD ["/start-hadoop.sh"]
