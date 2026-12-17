# Kafka Docker Elastic 설정

> English version: [README.md](README.md)

Kafka Connect에 Elasticsearch 관련 커넥터를 넣고 실행하기 위한 간단한 설정입니다.

## 준비

```bash
mkdir -p ./data/kafka-connect/plugins
cp ./elastic-source-connect-1.5.2-jar-with-dependencies.jar ./data/kafka-connect/plugins
```

## 실행

기본 실행:

```bash
docker compose up
```

백그라운드 실행:

```bash
docker compose up -d
```

## 참고

- 커넥터 JAR는 `./data/kafka-connect/plugins`에 넣어야 합니다.
- 개발 중에는 `docker compose up -d`로 백그라운드 실행하면 편합니다.

## 보안 안내

이 스택은 개발·테스트용 샘플이며 Kafka, Kafka Connect, Kafka UI, ksqlDB, MySQL, Elasticsearch, Kibana에 **인증이 없습니다**. 모든 포트는 `127.0.0.1`에만 열립니다. 다른 PC에서 접속해야 하면 방화벽으로 보호되는 신뢰 네트워크에서만 `BIND_ADDR`를 지정하세요(예: `BIND_ADDR=0.0.0.0 docker compose up -d`).

## 커넥터 jar 무결성

`elastic-source-connect-1.5.2-jar-with-dependencies.jar`는 [kafka-connect-elasticsearch-source](https://github.com/DarioBalinzo/kafka-connect-elasticsearch-source) 1.5.2를 서드파티가 빌드한 파일입니다(오래된 jackson-databind 2.14.0-rc1, log4j-api 2.19.0 포함). 저장소 파일의 SHA-256:

```
2475eaeca31282e3d9003b0edbd5eea82b50de4328aa6991583ed1b8da13b2e7
```

Kafka Connect에 복사하기 전에 `shasum -a 256 <파일>`로 확인하고, 운영에서는 upstream 릴리스에서 직접 받거나 빌드한 jar를 쓰세요.
