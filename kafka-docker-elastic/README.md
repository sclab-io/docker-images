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

## Connector jar integrity

`elastic-source-connect-1.5.2-jar-with-dependencies.jar` is a third-party build of [kafka-connect-elasticsearch-source](https://github.com/DarioBalinzo/kafka-connect-elasticsearch-source) 1.5.2 (bundles older jackson-databind 2.14.0-rc1 and log4j-api 2.19.0). SHA-256 of the committed file:

```
2475eaeca31282e3d9003b0edbd5eea82b50de4328aa6991583ed1b8da13b2e7
```

Check it before copying it into Kafka Connect (`shasum -a 256 <file>`), and prefer building/downloading the jar from the upstream release for production.
