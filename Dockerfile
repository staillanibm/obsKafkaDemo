ARG BASE_IMAGE

FROM $BASE_IMAGE AS builder

ARG WPM_TOKEN

RUN /opt/softwareag/wpm/bin/wpm.sh install -ws https://packages.webmethods.io -wr supported -j $WPM_TOKEN -d /opt/softwareag/IntegrationServer WmStreaming:latest
RUN mkdir -p /opt/softwareag/IntegrationServer/packages/WmStreaming/code/jars/static
RUN curl -o /opt/softwareag/IntegrationServer/packages/WmStreaming/code/jars/static/kafka-clients-3.9.0.jar "https://repo1.maven.org/maven2/org/apache/kafka/kafka-clients/3.9.0/kafka-clients-3.9.0.jar"
RUN curl -o /opt/softwareag/IntegrationServer/packages/WmStreaming/code/jars/static/lz4-java-1.8.0.jar "https://repo1.maven.org/maven2/org/lz4/lz4-java/1.8.0/lz4-java-1.8.0.jar"
RUN curl -o /opt/softwareag/IntegrationServer/packages/WmStreaming/code/jars/static/snappy-java-1.1.10.7.jar "https://repo1.maven.org/maven2/org/xerial/snappy/snappy-java/1.1.10.7/snappy-java-1.1.10.7.jar"

ADD --chown=1724:0 . /opt/softwareag/IntegrationServer/packages/sttContactManagement

USER 0
RUN chgrp -R 0 /opt/softwareag && chmod -R g=u /opt/softwareag

FROM $BASE_IMAGE

USER 1724

COPY --from=builder /opt/softwareag/IntegrationServer /opt/softwareag/IntegrationServer
