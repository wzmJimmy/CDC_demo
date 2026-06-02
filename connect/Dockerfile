# FROM debezium/connect:2.7.3.Final

# USER root

# # Create plugin directories
# RUN mkdir -p /kafka/connect/confluent \
#     && mkdir -p /kafka/connect/apicurio

# RUN curl -L -o /kafka/connect/confluent/kafka-connect-s3-12.1.3.jar \
#   https://packages.confluent.io/maven/io/confluent/kafka-connect-s3/12.1.3/kafka-connect-s3-12.1.3.jar 


# RUN curl -L -o /tmp/apicurio.zip \
#   https://repo1.maven.org/maven2/io/apicurio/apicurio-registry-distro-connect-converter/2.6.13.Final/apicurio-registry-distro-connect-converter-2.6.13.Final.zip\
#   && unzip /tmp/apicurio.zip -d /kafka/connect/apicurio \
#   && rm /tmp/apicurio.zip

# ENV CONNECT_PLUGIN_PATH="/kafka/connect,/kafka/connect/confluent,/kafka/connect/apicurio"


# Use the specific Debezium Connect version as the base
FROM debezium/connect:2.7.3.Final

# Define versions for the plugins
ARG S3_VERSION=10.5.15
ARG APICURIO_VERSION=2.6.13.Final

USER root


# 1. Add Kafka Connect S3 Sink Plugin
# We download this from Confluent Hub
RUN curl -L -o /tmp/confluentinc-kafka-connect-s3.zip \
    https://api.hub.confluent.io/api/plugins/confluentinc/kafka-connect-s3/versions/${S3_VERSION}/archive && \
    unzip /tmp/confluentinc-kafka-connect-s3.zip -d /kafka/connect/ && \
    rm /tmp/confluentinc-kafka-connect-s3.zip

# 2. Add Apicurio Registry Connect Converter
# This allows Kafka Connect to use Apicurio as a schema registry
RUN curl -L -o /tmp/apicurio-converter.zip \
    https://repo1.maven.org/maven2/io/apicurio/apicurio-registry-distro-connect-converter/${APICURIO_VERSION}/apicurio-registry-distro-connect-converter-${APICURIO_VERSION}.zip && \
    unzip /tmp/apicurio-converter.zip -d /kafka/connect/apicurio-registry-distro-connect-converter && \
    rm /tmp/apicurio-converter.zip