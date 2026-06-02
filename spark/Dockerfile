FROM jupyter/pyspark-notebook:latest

RUN pip install delta-spark==3.2.0

USER root 

RUN mkdir -p /opt/spark/jars

RUN chmod -R 777 /opt/spark/jars

ADD https://repo1.maven.org/maven2/io/delta/delta-spark_2.12/3.2.0/delta-spark_2.12-3.2.0.jar /opt/spark/jars/

ADD https://repo1.maven.org/maven2/org/apache/hadoop/hadoop-aws/3.3.4/hadoop-aws-3.3.4.jar /opt/spark/jars/

ADD https://repo1.maven.org/maven2/com/amazonaws/aws-java-sdk-bundle/1.12.262/aws-java-sdk-bundle-1.12.262.jar /opt/spark/jars/

ADD https://repo1.maven.org/maven2/io/delta/delta-storage/3.2.0/delta-storage-3.2.0.jar /opt/spark/jars/
RUN chown -R jovyan:users /opt/spark/jars && chmod -R a+r /opt/spark/jars

USER jovyan