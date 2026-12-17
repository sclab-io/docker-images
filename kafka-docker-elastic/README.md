# Setup

> Korean version: [README-ko.md](README-ko.md)

~~~bash
$ mkdir -p ./data/kafka-connect/plugins
$ cp ./elastic-source-connect-1.5.2-jar-with-dependencies.jar ./data/kafka-connect/plugins

# start docker compose
$ docker compose up
# or daemon mode
$ docker compose up -d
~~~

## Security note

This stack is a sample for development/testing: Kafka, Kafka Connect, Kafka UI, ksqlDB, MySQL, Elasticsearch, Kibana have **no authentication**. All ports are published on `127.0.0.1` only. To reach them from another machine, set `BIND_ADDR` (e.g. `BIND_ADDR=0.0.0.0 docker compose up -d`) **only on a trusted network behind a firewall**.
