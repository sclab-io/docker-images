SCLAB Docker images
===================

> Korean version: [README-ko.md](README-ko.md)

> **Air-gapped (offline) server?** See the step-by-step guide: [Offline installation guide](docs/offline-install.md) ([한국어](docs/offline-install-ko.md))

# Quick reference

- **Maintained by**:  
  [SCLAB](https://github.com/sclab-io/docker-images)
- **Where to get help**:  
  [SCLAB Discord](https://discord.gg/KJqMvvR7dE) or Send email to <support@sclab.io>
- **Where to file issues**:  
  [https://github.com/sclab-io/docker-images/issues](https://github.com/sclab-io/docker-images/issues)
- **Source of this description**:  
  [docs repo's `sclab/` directory](https://github.com/sclab-io/docker-images/blob/master/README.md) ([history](https://docs.sclab.io/docs/history/SCLAB%20Studio%20OnPremise))
- **Developer documents**:
  [docs.sclab.io](https://docs.sclab.io)

# What is SCLAB?

SCLAB provides a platform to quickly build data visualizations by integrating all data into an all-in-one solution

> [www.sclab.io](https://www.sclab.io/)

![logo](https://avatars.githubusercontent.com/u/84428855?s=200&v=4)

# About this image

## SCLAB image list

- sclabio/webapp
- sclabio/gis-process
- sclabio/mqtt-client
- sclabio/mqtt-broker
- sclabio/kafka-client
- sclabio/background-worker (background jobs, e.g. server-side threshold evaluation)
- sclabio/node-vm-service
- sclabio/ai-service
- sclabio/onpremise-tileserver (basemap tile server, includes map data)
- sclabio/gotenberg (HTML to PDF conversion, optional)
- sclabio/vision-aio
- sclabio/vision-aio-gpu
- sclabio/vision-console
- [sclabio/sclab-agent](https://hub.docker.com/r/sclabio/sclab-agent)

## Other image list for running SCLAB images

* [mongo](https://hub.docker.com/_/mongo)
- [boky/postfix](https://hub.docker.com/r/boky/postfix)
- [bitnami/redis](https://hub.docker.com/r/bitnami/redis)
- [qdrant/qdrant](https://hub.docker.com/r/qdrant/qdrant)
- [nginx](https://hub.docker.com/_/nginx)

# Installation

## Pre-requirements

### License code

You cannot use this image without a LICENSE KEY.
If you want to get one, please contact us. [support@sclab.io](mailto://support@sclab.io)

### AWS Credentials

AWS credentials are required to download SCLAB docker images.
These will be provided by SCLAB support along with your license key.
The installation script will prompt you to configure them.

### System Requirements

#### Hardware
- Memory: 8GB minimum
- Storage: 40GB free space minimum
- Architecture: x86_64 (AMD64) or aarch64 (ARM64); GPU services (e.g. `vision-gpu`) and some optional third-party images are x86_64 only

#### Software
- Linux OS (see compatibility below)
- sudo/root access
- Basic Unix tools (automatically installed if missing)
- Docker (automatically installed if missing)
- AWS CLI (automatically installed if missing)

### Compatibility

The installation script is compatible with all major Linux distributions:

- **Ubuntu/Debian** and derivatives (Mint, Pop!_OS, etc.)
- **RHEL/CentOS/Fedora** and derivatives (Rocky Linux, AlmaLinux)
- **Amazon Linux 2 / Amazon Linux 2023** (AWS Docker package; Compose v2.40.3 plugin installed separately)
- **SUSE/openSUSE**
- **Arch Linux/Manjaro**
- **Alpine Linux**
- Other Linux distributions

## Step 1. Download files

```bash
git clone https://github.com/sclab-io/docker-images.git
cd docker-images
```

## Step 2. Run installation script

```bash
sudo ./install.sh
```

The installation script will:

1. **Check system compatibility** and requirements
   - Automatically installs Docker if not present (with your permission)
   - Installs missing dependencies (curl, sed, grep)
2. **Prompt for configuration**:
   - License key (required)
   - Database passwords (auto-generated if not provided)
   - OpenAI / Gemini / DeepSeek API keys (optional - leave empty to use local Ollama models)
   - Editor subdomain prefix (optional - for hosting editor on separate subdomain)
   - Domain name (optional - leave empty for localhost)
   - Administrator email and password
3. **Configure all services** by updating configuration files
4. **Generate security keys** (JWT tokens and SSL certificates)
5. **Install dependencies** (AWS CLI for AWS ECR)
6. **Configure AWS credentials** (required for downloading SCLAB docker images)
7. **Create Docker network** for container communication

### Offline (air-gapped) installation

For servers without internet access, build a bundle on a machine that has internet with `./make-offline-zip.sh`
(pick the target OS, the architecture - x86_64 or aarch64 - and the services; the images, Docker Engine, Compose, this repository and the
license key are packed into 1 GB split files by default, or one single file, with `SHA256SUMS`), copy the files to the server and run
`sudo bash ./install-offline.sh`. Full guide: [docs/offline-install.md](docs/offline-install.md) ([한국어](docs/offline-install-ko.md)).

To update only some images later (e.g. `webapp`) without rebuilding the full bundle, see [Update only some images](docs/offline-install.md#8-update-only-some-images-offline-update) (`make-offline-update-zip.sh` + `update-offline-images.sh`; [한국어](docs/offline-install-ko.md#8-일부-이미지만-업데이트-오프라인-업데이트)).

### Security Notes

- Auto-generated passwords are 32 characters, alphanumeric
- Admin password is stored in plain text in settings.json
- **⚠️ IMPORTANT: Change your admin password after first login!**

### Troubleshooting

If you encounter issues:
- Ensure you're running with sudo: `sudo ./install.sh`
- Make script executable if needed: `chmod +x install.sh`
- Check Docker is properly installed: `docker --version`
- For package manager issues, the script automatically detects and uses the appropriate one

# SCLAB Vision

This repository provides two Vision deployment modes.

- `vision/`: shares MongoDB, Redis, and Qdrant with the root SCLAB Studio stack
- `vision-stand-alone/`: runs Vision as a fully independent stack

For installation details, data paths, ports, and environment variables, see the mode-specific documentation:

- [vision/README.md](vision/README.md)
- [vision-stand-alone/README.md](vision-stand-alone/README.md)

Both modes support GPU mode and DVR recording. The detailed environment variable descriptions, defaults, and roles are documented in the subfolder READMEs.

### File list
| File Name              | Description                                |
|:-----------------------|:-------------------------------------------|
| common.env             | Common Environment                         |
| webapp.env             | Environment for webapp                     |
| gis-process.env        | Environment for GIS Process                |
| mqtt-client.env        | Environment for MQTT Client                |
| mqtt-broker.env        | Environment for MQTT Broker                |
| kafka-client.env       | Environment for Kafka Client               |
| background-worker.env  | Environment for Background Worker (threshold evaluation) |
| ai-service.env         | Environment for AI service                 |
| node-vm-service.env    | Environment for Node VM service            |
| db-agent.env           | Environment for SCLAB Agent                |
| tileserver.env         | Environment for the map tile server edge (allowed domains, cache) |
| tileserver/            | Nginx templates for the map tile server edge (`tileserver-edge`) |
| tileserver/docker-compose.tileserver.yml | Tile server service definitions, appended to `docker-compose.yml` only when the tile server is installed |
| tileserver/enable.sh   | Appends the tile server services to `docker-compose.yml` (used by `install.sh`, or run it later) |
| gotenberg.env          | Environment for the HTML to PDF service (site domain mapping) |
| gotenberg/docker-compose.gotenberg.yml | HTML to PDF service definition, appended to `docker-compose.yml` only when the service is installed |
| gotenberg/enable.sh    | Adds the HTML to PDF service and its settings (`docker-compose.yml`, `gotenberg.env`, `ai-service.env`); used by `install.sh`, or run it later |
| service-manage.sh      | Turns optional services (gis-process, mqtt-client, mqtt-broker, kafka-client, mail, ai-service, node-vm-service, sclab-agent, mongo, redis, qdrant, tileserver, sclab-vision) on/off in `docker-compose.yml`. `install.sh` asks about each: gis-process, mqtt-client, mqtt-broker, kafka-client, mail default to not installed, the others to installed; answering n for mongo/redis/qdrant asks for the external connection info. Run `./service-manage.sh` (menu), `list`, `enable <svc>` or `disable <svc>`, then `./run.sh` |
| optional-services/     | Service definitions used by `service-manage.sh` to re-add a service to `docker-compose.yml` |
| update-docker-images.sh | Updates an installed directory to the latest scripts without `git pull` conflicts: your edited files (`docker-compose.yml`, `common.env`, `settings.json`, ...) are backed up and three-way merged so your values are kept. `--check` previews, `-y` skips the prompt; files that cannot be merged are left as is and the new version is saved as `<file>.upstream`. Then run `./update.sh` |
| docker-compose.yml     | Docker Compose YAML                        |
| gen.yml                | Docker Compose YAML for key generation     |
| nginx.conf             | Nginx config                               |
| _tls.sh                | Creates fallback TLS certificates for the root `sclab-proxy` |
| mongod.conf            | MongoDB configuration                      |
| settings.json          | SCLAB settings                             |
| install.sh             | Installation script                        |
| run.sh                 | Run script                                 |
| stop.sh                | Stop script                                |
| down.sh                | Down script                                |
| logs.sh                | Logs script                                |
| pull.sh                | Pull images script                         |
| update.sh              | Update webapp script                       |
| update-all.sh          | Update all services script                 |
| restart.sh             | Restart script                             |
| up.sh                  | Up script (alternative to run.sh)          |
| run.bat                | Windows run script                         |
| stop.bat               | Windows stop script                        |
| down.bat               | Windows down script                        |
| logs.bat               | Windows logs script                        |
| pull.bat               | Windows pull images script                 |
| update.bat             | Windows update webapp script               |
| update-all.bat         | Windows update all services script         |
| restart.bat            | Windows restart script                     |
| vision/                | SCLAB Vision Docker Compose deployment     |
| vision/install.sh      | Vision step-by-step installer              |
| vision/docker-compose.yml | Vision compose stack (`vision-aio` + `vision-console`) |
| vision/docker-compose.gpu.yml | Vision GPU compose override          |
| vision/.env.example    | Vision environment variable example        |
| vision/up.sh           | Start Vision                               |
| vision/down.sh         | Stop Vision                                |
| vision/logs.sh         | Follow Vision logs                         |
| vision/pull.sh         | Pull Vision images                         |
| vision/update.sh       | Pull and recreate Vision containers        |
| vision/restart.sh      | Restart Vision                             |
| vision-stand-alone/    | Stand-alone SCLAB Vision deployment        |
| vision-stand-alone/install.sh | Stand-alone Vision step-by-step installer |
| vision-stand-alone/docker-compose.yml | Stand-alone Vision compose stack (`mongo` + `redis` + `qdrant` + Vision + HTTPS proxy) |
| vision-stand-alone/docker-compose.gpu.yml | Stand-alone Vision GPU compose override |
| vision-stand-alone/.env.example | Stand-alone Vision environment variable example |
| vision-stand-alone/up.sh | Start stand-alone Vision                  |
| vision-stand-alone/down.sh | Stop stand-alone Vision                 |
| vision-stand-alone/logs.sh | Follow stand-alone Vision logs          |
| vision-stand-alone/pull.sh | Pull stand-alone Vision images          |
| vision-stand-alone/update.sh | Pull and recreate stand-alone Vision containers |
| vision-stand-alone/restart.sh | Restart stand-alone Vision            |

### common.env

| var                      | description                                                                                                                                                                                               |
|:-------------------------|:----------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------|
| ROOT_URL                 | root url with your domain                                                                                                                                                                                 |
| HTTP_FORWARDED_COUNT     | The number of proxy servers in front of the service to properly check the IP address of the client.                                                                                                       |
| LOG_PATH                 | Log file path. It does not need to be changed because it is an internal path used within the Docker image.                                                                                                |
| LOG_LEVEL                | Display log levels [error, warn, info, debug]                                                                                                                                                             |
| USE_FILE_LOG             | If you don't want to save log files, set to empty                                                                                                                                                         |
| LOG_FILE_COUNT           | A log file is created daily, and if set to 31, logs will be retained for 31 days.                                                                                                                         |
| PORT                     | This is the default port number of the service, but it does not need to be changed because it is the port to be used within the Docker image. To change the actual port, change it in docker-compose.yml. |
| NODE_ENV                 | Node.js execution environment variable                                                                                                                                                                    |
| MONGO_URL                | Connection string for MongoDB                                                                                                                                                                             |
| MONGO_DB_READ_PREFERENCE | Read Preference for MongoDB                                                                                                                                                                               |
| MONGO_DB_POOL_SIZE       | Size of MongoDB connection pool                                                                                                                                                                           |
| REDIS_HOST               | Redis host. gis-process, mqtt-client, kafka-client and background-worker (Rust services) use it to publish redis-oplog events so the webapp UI updates in real time (`install.sh` sets it for an external Redis) |
| REDIS_PORT               | Redis port (default 6379) |
| REDIS_PASSWORD           | Redis password (empty = no password). `install.sh` fills it in |
| METEORD_NODE_OPTIONS     | Options when running Node.js. [Node.js options](https://nodejs.org/api/cli.html#cli_options)                                                                                                              |
| MAIL_URL                 | Mail server connection URL (SMTP)                                                                                                                                                                         |
| QDRANT_CLUSTER_URL       | Qdrant vector database cluster URL                                                                                                                                                                        |
| QDRANT_API_KEY           | Qdrant vector database API key                                                                                                                                                                            |
| VECTOR_DB_PROVIDER       | Default vector DB provider used when a site has no per-site config. One of `qdrant\|opensearch\|elasticsearch\|pinecone\|weaviate\|milvus\|chroma\|pgvector`. Default: `qdrant`        |
| VECTOR_DB_ENCRYPTION_KEY | AES-256-GCM key for encrypting vector DB credentials saved via the admin UI. Must be set in production and identical for webapp and ai-service (common.env is shared). e.g. `openssl rand -base64 48`      |
| OPENSEARCH_ENDPOINT      | OpenSearch endpoint URL (used when VECTOR_DB_PROVIDER=opensearch). For AWS OpenSearch Serverless (AOSS, `*.aoss.<region>.on.aws`) use the AOSS endpoint — region/service are parsed from the URL and SigV4 is signed automatically. |
| OPENSEARCH_USERNAME      | OpenSearch username. For AOSS: AWS Access Key ID                                                                                                                                                           |
| OPENSEARCH_PASSWORD      | OpenSearch password. For AOSS: AWS Secret Access Key                                                                                                                                                       |
| ELASTICSEARCH_NODE       | Elasticsearch node URL (used when VECTOR_DB_PROVIDER=elasticsearch)                                                                                                                                        |
| ELASTICSEARCH_API_KEY    | Elasticsearch API key (alternative to username/password)                                                                                                                                                   |
| ELASTICSEARCH_USERNAME   | Elasticsearch username                                                                                                                                                                                     |
| ELASTICSEARCH_PASSWORD   | Elasticsearch password                                                                                                                                                                                     |
| PINECONE_API_KEY         | Pinecone API key (used when VECTOR_DB_PROVIDER=pinecone)                                                                                                                                                   |
| PINECONE_HOST            | Pinecone index host URL (e.g. https://your-index-xxxx.svc.region.pinecone.io)                                                                                                                              |
| WEAVIATE_URL             | Weaviate URL (used when VECTOR_DB_PROVIDER=weaviate)                                                                                                                                                       |
| WEAVIATE_API_KEY         | Weaviate API key                                                                                                                                                                                          |
| MILVUS_HOST              | Milvus host (used when VECTOR_DB_PROVIDER=milvus)                                                                                                                                                          |
| MILVUS_PORT              | Milvus port (default 19530)                                                                                                                                                                                |
| MILVUS_USERNAME          | Milvus username (optional)                                                                                                                                                                                 |
| MILVUS_PASSWORD          | Milvus password (optional)                                                                                                                                                                                 |
| MILVUS_DB_NAME           | Milvus database name (default `default`)                                                                                                                                                                   |
| CHROMA_URL               | Chroma URL (used when VECTOR_DB_PROVIDER=chroma)                                                                                                                                                           |
| CHROMA_API_KEY           | Chroma API key (optional)                                                                                                                                                                                  |
| CHROMA_DATABASE          | Chroma database name (optional, default `default_database`)                                                                                                                                                |
| PGVECTOR_URL             | PostgreSQL/pgvector connection string (used when VECTOR_DB_PROVIDER=pgvector)                                                                                                                              |
| OPENAI_KEY               | OpenAI API key                                                                                                                                                                                            |
| GEMINI_API_KEY           | Gemini API key                                                                                                                                                                                            |
| OLLAMA_API_HOST          | Ollama API host URL (<http://host:11434>)                                                                                                                                                                 |
| VLLM_API_HOST            | vLLM API host URL (<http://host:8000>)                                                                                                                                                                    |
| VLLM_API_KEY             | vLLM API key                                                                                                                                                                                              |
| DEEPSEEK_API_KEY         | DeepSeek API key                                                                                                                                                                                          |

> **Rust services**: `gis-process`, `mqtt-client`, `mqtt-broker`, `kafka-client` and `background-worker` are Rust binaries. They write logs to stdout only (`docker compose logs -f <service>`, log level via `RUST_LOG`, default `info`) and do not use `LOG_PATH`, `USE_FILE_LOG`, `LOG_FILE_COUNT`, `NODE_ENV`, `METEORD_NODE_OPTIONS` or `METEOR_SETTINGS`. They read `MONGO_URL` (database name required) and `REDIS_*` from `common.env`.

### webapp.env

| var                         | description                                               |
|:----------------------------|:----------------------------------------------------------|
| SERVER_ID                   | ID used to distinguish when using multiple servers        |
| ADD_INDEX                   | Setting up MongoDB index creation (1 - create)            |
| IOT_JWT_KEY                 | IOT JWT PRIVATE KEY file path                             |
| IOT_JWT_PUB_KEY             | IOT JWT PUBLIC KEY file path                              |
| API_JWT_KEY                 | API JWT PRIVATE KEY file path                             |
| API_JWT_PUB_KEY             | API JWT PUBLIC KEY file path                              |
| SERVER_FILE_URL             | Read file path for server side                            |
| AUTO_PHOTO_SERVICE_INTERVAL | Photo service interval seconds (3600 = 1 Hour)            |
| TRANSCRIPTIONS_API_HOST     | transcription api host (default = https://api.openai.com) |
| TRANSCRIPTIONS_MODEL        | transcription model (default = whisper-1)                 |

### gis-process.env

| var             | description                                                                                                                                          |
|:----------------|:-----------------------------------------------------------------------------------------------------------------------------------------------------|
| SERVER_ID       | Server ID is an ID used when parsing GIS files and storing them in DB. When duplicating using multiple servers, each server must use a different ID. |
| ROOT_URL        | Base URL used to download uploaded files. Overrides `ROOT_URL` of `common.env`; use the internal webapp address (default `http://webapp`)                                                                                                                       |
| GIS_POLL_INTERVAL_SECS | (optional) Pending job check interval in seconds (default 5) |
| GIS_BATCH_SIZE         | (optional) Batch size when loading items (default 1000) |

### mqtt-client.env

| var           | description               |
|:--------------|:--------------------------|
| SERVER_NAME   | MQTT client server name   |
| SERVER_DOMAIN | MQTT client server domain |
| SERVER_REGION | MQTT client server region |
| PUBLIC_IP     | Public IP address         |
| PRIVATE_IP    | Private IP address        |
| MQTT_POLL_INTERVAL_MS | (optional) Server/action check interval in ms (default 1000) |

### mqtt-broker.env

| var             | description                     |
|:----------------|:--------------------------------|
| SERVER_NAME     | MQTT broker server name         |
| SERVER_DOMAIN   | MQTT broker server domain       |
| SERVER_REGION   | MQTT broker server region       |
| PUBLIC_IP       | Public IP address               |
| PRIVATE_IP      | Private IP address              |
| JWT_KEY         | MQTT JWT Key file path (RS256)  |
| TLS_CERT        | Certificate file path for SSL   |
| TLS_PRIVATE_KEY | Private key file path for SSL   |
| PORT            | Health check port inside the container (default 80) |
| BROKER_MQTT_PORT | (optional) MQTT port (default 8883 with TLS, otherwise 1883) |
| BROKER_WS_PORT   | (optional) WebSocket port (default 8888) |
| BROKER_MAX_CONNECTIONS | (optional) Max concurrent connections (default 100000) |

### kafka-client.env

| var           | description                 |
|:--------------|:----------------------------|
| SERVER_NAME   | Kafka client server name    |
| SERVER_DOMAIN | Kafka client server domain  |
| SERVER_REGION | Kafka client server region  |
| PUBLIC_IP     | public IP address           |
| PRIVATE_IP    | private IP address          |
| KAFKA_POLL_INTERVAL_MS | (optional) Server/action check interval in ms (default 1000) |
| KAFKA_CLIENT_ERR_COUNT | (optional) Stop connecting after this many consecutive errors (default 100) |

### background-worker.env

`background-worker` (new in 2.0.6) is an always-on Rust service that runs periodic background jobs. Today that is the **server-side threshold evaluation**: it periodically evaluates API, UNION and CSV thresholds and raises alarms even when nobody has the dashboard open. This job used to run inside `ai-service`. Only one instance evaluates at a time (Mongo `ServiceLock`), so a second copy is harmless. It needs `MONGO_URL` (database name required) and `REDIS_*` from `common.env`, and `webapp` reachable at `SERVER_FILE_URL` for CSV files. It has no listening port and no volume; logs are on stdout (`docker compose logs -f background-worker`).

| var | description |
|:----|:------------|
| SERVER_FILE_URL | Internal webapp address used to download CSV files for CSV thresholds (default `http://webapp`, same as `ai-service.env`) |
| RUST_LOG | Log level (default `info`) |
| USE_UNION_THRESHOLD_EVAL | (optional) `0` turns all threshold evaluation off (default on) |
| USE_API_THRESHOLD_EVAL | (optional) `0` turns only API-data thresholds off (default on) |
| THRESHOLD_UNION_COMPUTE_TIMEOUT_MS | (optional) Max time to compute one UNION, ms (default 30000) |
| THRESHOLD_UNION_MAX_ROWS | (optional) Max rows used for a decision (default 20000) |
| THRESHOLD_API_TIMEOUT_MS | (optional) Max time of one API call, ms (default 15000) |
| THRESHOLD_API_MAX_CALLS | (optional) Max API calls per tick (default 50). Raise it if you have many API data sets |
| THRESHOLD_API_MAX_BYTES | (optional) Max API response size in bytes (default 20 MiB) |
| THRESHOLD_ALLOW_PRIVATE_NETWORK | (optional) `0` blocks calls to private networks (default allowed; link-local and metadata addresses are always blocked) |
| THRESHOLD_ALLOWED_CIDRS | (optional) Comma-separated CIDRs opened when private networks are blocked |
| THRESHOLD_TLS_VERIFY | (optional) `1` verifies TLS certificates of called APIs (default off) |

### ai-service.env

| var                         | description                                                                             |
|:----------------------------|:----------------------------------------------------------------------------------------|
| REDIS_URL                   | Redis server url                                                                        |
| AI_SERVER_ID                | AI Service ID for HA                                                                    |
| USE_AI_SERVICE              | AI Service run flag ("1" / "")                                                          |
| IS_SYNC_SERVER              | AI Data sync server flag (If you have multiple AI Service then only one server set "1") |
| USE_CHAT_SERVICE            | AI Chat Service flag                                                                    |
| USE_SQL_GEN_SERVICE         | SQL Generator flag for union data ("1" / "")                                            |
| USE_AGENT_SERVICE           | AI Agent Service flag ("1" / "")                                                        |
| USE_AGENT_SERVICE_SCHEDULER | AI Agent Service Scheduler flag ("1" / "")                                              |
| USE_MCP_SERVICE             | MCP Service flag ("1" / "")                                                             |
| SERVER_FILE_URL             | read file path for server side                                                          |
| NODE_OPTIONS                | Node.js options                                                                         |
| ORIGIN                      | CORS origin                                                                             |
| CREDENTIALS                 | Credentials flag ("true" / "")                                                          |
| PORT                        | AI Service REST API web service port                                                    |
| NODE_ENV                    | Node.js environment                                                                     |
| HIDE_JSON                   | Hide JSON from chat message ("1" / "")                                                  |
| CODE_EXECUTOR_TYPE          | node-vm or daytona                                                                      |
| CODE_EXECUTOR_API_URL       | API URL for CODE EXECUTOR (http://node-vm-service or https://app.daytona.io/api)        |
| CODE_EXECUTOR_API_KEY       | API KEY for CODE EXECUTOR. For node-vm: a JWT signed with the private key matching node-vm-service's public key (filled in automatically when empty, see node-vm-service.env) |
| JWT_PUBLIC_KEY_PATH         | API JWT PUBLIC KEY file path                                                            |

### node-vm-service.env

| var                    | description              |
|:-----------------------|:-------------------------|
| LOG_DIR                | Log path                 |
| PORT                   | Port for node-vm-service |
| NODE_ENV               | Node.js environment      |
| LOG_LEVEL              | Log level                |
| ISOLATED_VM_TIMEOUT    | Timeout seconds          |
| ISOLATED_VM_MAX_MEMORY | Max memory MB            |
| JWT_PUBLIC_KEY_STRING  | Base64 of the JWT public key that authenticates requests (required: node-vm-service refuses to start without a key). `install.sh`, `run.sh` and `update.sh` create a key pair in `node-vm-key/` and fill this in when no key is configured; existing values are never changed. Alternatively set `JWT_PUBLIC_KEY_PATH` to a mounted file. |

### db-agent.env

| var                           | description                       |
|:------------------------------|:----------------------------------|
| LOG_DIR                       | Log path                          |
| PORT                          | Port for SCLAB Agent              |
| NODE_ENV                      | Node.js environment               |
| LOG_LEVEL                     | Log level                         |
| SECRET_KEY                    | Secret key                        |
| JWT_PRIVATE_KEY_PATH          | JWT Private key path              |
| JWT_PUBLIC_KEY_PATH           | JWT public key path               |
| TLS_CERT                      | SSL public key file path          |
| TLS_KEY                       | SSL private key file path         |
| AGENT_DB_PATH                 | Agent database file path          |
| USE_MYBATIS                   | Use mybatis mapper                |
| ORACLE_CLIENT_DIR             | ORACLE Client DIR                 |
| MSSQL_IDLE_TIMEOUT_MS         | SQL Server idle time out ms       |
| TUNNEL_KEEP_ALIVE_INTERVAL_MS | SSH tunnel keep alive interval ms |

### tileserver.env

The map widgets load their basemap (Positron / Dark Matter / Voyager styles) from a self-hosted tile server instead of the
public CARTO service, which now watermarks tiles that are requested without an API key.

| var                         | description                                                                                                                                                         |
|:----------------------------|:--------------------------------------------------------------------------------------------------------------------------------------------------------------------|
| TILESERVER_ALLOWED_REFERERS | Domains allowed to load tiles (space separated, nginx `valid_referers` syntax). `install.sh` replaces `sclab-onprem` with your domain. Requests without a Referer, or from other domains, get 403. |
| TILESERVER_AUTH_URL         | Where the edge asks about domains that are not in the list above (`http://webapp:80/tile-auth`). webapp allows the site domain, custom domains of published sites and the domains registered in **Admin > Tile Server**. |
| TILESERVER_AUTH_CACHE_TTL   | How long a webapp answer is cached per domain (default `10m`).                                                                                                      |
| TILESERVER_CACHE_SIZE       | Disk cache size for rendered tiles (`./data/tileserver/cache`, default `5g`).                                                                                        |
| TILESERVER_CACHE_TTL        | How long a rendered tile stays in the cache (default `30d`).                                                                                                        |
| NGINX_PORT / TILESERVER_UPSTREAM | Internal wiring, do not change.                                                                                                                                |

#### Map tile server

The tile server is optional and its services are **not** in `docker-compose.yml` by default (the image is about 95 GB).
`install.sh` asks **Install the map tile server? [y/N]** (default: no). If you answer yes it asks for the tile server URL
(`public.tileServerURL`, default `https://<your domain>/tiles`) and the allowed domains (`TILESERVER_ALLOWED_REFERERS`,
default `<your domain> *.<your domain>`), and appends the `tileserver` and `tileserver-edge` services from
`tileserver/docker-compose.tileserver.yml` to `docker-compose.yml`.

To add it after installation: run `./tileserver/enable.sh`, set `public.tileServerURL` in `settings.json` and
`TILESERVER_ALLOWED_REFERERS` in `tileserver.env`, then run `./run.sh`. To remove it, run
`docker compose down tileserver tileserver-edge`, delete the two services from `docker-compose.yml` and empty `public.tileServerURL`.

- `tileserver` (image `sclabio/onpremise-tileserver`) renders the tiles. The image already contains the styles, fonts and the
  vector map data of the whole world in full detail (zoom 0-14, the same data as tiles.sclab.io), so it works without internet access.
  The image is about 95 GB, so the first pull takes a while.
- On the first start the container assembles the map data from the image into `./data/tileserver/data/tiles.mbtiles`
  (about 93 GB, several minutes; `docker compose logs -f tileserver` shows the progress). Until then the map widgets fall back to the
  public CARTO tiles. Keep that directory: restarts and updates reuse it and only rebuild it when the image ships new data.
  Plan for about twice the data size on disk (image + assembled file, about 190 GB) plus the tile cache.
- `tileserver-edge` (nginx) checks the Referer domain and caches rendered tiles. `sclab-proxy` forwards `https://<your domain>/tiles/` to it,
  and `settings.json` points the map widgets there with `public.tileServerURL`.
- To allow another domain (for example a customer portal that embeds a published site), either add it to `TILESERVER_ALLOWED_REFERERS`
  and restart `tileserver-edge`, or register it in **Admin > Tile Server** (no restart needed).
- Map data of your own: build a `tiles.mbtiles` (see `src/tileserver` in the SCLAB source, `scripts/build-data.sh <region>`)
  and mount it read-only over the assembled file: `- ./data/tileserver/tiles.mbtiles:/data/data/tiles.mbtiles:ro` on the `tileserver`
  service. The bundled data is then skipped. Areas outside your data render as an empty background.
- Setting `public.tileServerURL` to an empty string switches the map widgets back to the public CARTO tiles (watermarked).
- Upgrading from image 1.x (world up to zoom 12 + South Korea, 18 GB): add the `volumes` entry of `tileserver/docker-compose.tileserver.yml`
  to the `tileserver` service in your `docker-compose.yml`, check the free disk space, then run `./update.sh`.

### HTML to PDF service (Gotenberg)

The **HTML to PDF** block of AI agents turns a published page or iframe into a PDF. It needs one extra container (Gotenberg + Chromium)
that is **not** in `docker-compose.yml` by default. `install.sh` asks **Install the HTML to PDF service? [y/N]** (default: no).
If you answer yes it appends the `gotenberg` service from `gotenberg/docker-compose.gotenberg.yml` to `docker-compose.yml` and writes the
settings below. Without it the block cannot convert anything.

To add it after installation run `./gotenberg/enable.sh` and then `./run.sh`. Run `./gotenberg/enable.sh` again after you change the
domain (`ROOT_URL` in `common.env`). To remove it run `docker compose down gotenberg`, delete the `gotenberg` service from
`docker-compose.yml` and the lines below from `ai-service.env`.

| where | setting | description |
|:------|:--------|:------------|
| `ai-service.env` | `GOTENBERG_URL` | Address of the conversion service (`http://gotenberg:3000`, inside the docker network only; no port is published). |
| `ai-service.env` | `HTML_TO_PDF_PUBLIC_URL` | Public address of SCLAB (`ROOT_URL`, for example `https://sclab.example.com`). Published sites are opened as `<siteCode>.<your domain>`; this domain and all its subdomains are allowed as conversion targets. |
| `gotenberg.env` | `CHROMIUM_HOST_RESOLVER_RULES` | Maps the site domain and all `<siteCode>.<your domain>` names to `sclab-proxy`, so the browser inside the container can open your sites without public DNS. |
| `gotenberg.env` | `CHROMIUM_IGNORE_CERTIFICATE_ERRORS` | `true`: accept the certificate of `sclab-proxy` (usually self-signed). |

- Image: `sclabio/gotenberg` (Gotenberg 8 with Noto CJK and Nanum fonts, about 1.7 GB; the same image the SCLAB cloud uses). Korean, Japanese and Chinese
  text is rendered; pages that ask for a font that is not installed fall back to Noto Sans. A conversion of a large dashboard can use up to about
  2 GB of memory (`mem_limit: 2g` in the service definition); plan for it on the host.
- The site must be **published**. The block picks pages and iframes that exist in the published site, converted with the permissions of
  the user who created the agent.
- Conversion runs inside the docker network and never leaves your servers. Pages that load third-party content (external iframes, tiles)
  need internet access from the container for that content.

### settings.json

| var                                     | description                                                                                                                                                                                                                                                                                                             |
|:----------------------------------------|:------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------|
| public                                  | Public settings (can access client and server)                                                                                                                                                                                                                                                                          |
| public.siteName                         | Site name                                                                                                                                                                                                                                                                                                               |
| public.siteDescription                  | Site description                                                                                                                                                                                                                                                                                                        |
| public.defaultLanguage                  | Default language (en, ko, es, hi, pt)                                                                                                                                                                                                                                                                                   |
| public.storagePath                      | Storage file path                                                                                                                                                                                                                                                                                                       |
| public.pageSize                         | Default page size for single page                                                                                                                                                                                                                                                                                       |
| public.noImg                            | No image URL                                                                                                                                                                                                                                                                                                            |
| public.themeDefaultImg                  | Theme default image URL                                                                                                                                                                                                                                                                                                 |
| public.staticFilePath                   | Static file path                                                                                                                                                                                                                                                                                                        |
| public.supportName                      | Support name for email                                                                                                                                                                                                                                                                                                  |
| public.supportEmail                     | Support email address                                                                                                                                                                                                                                                                                                   |
| public.siteDomain                       | Site domain (e.g., yourdomain.com)                                                                                                                                                                                                                                                                                      |
| public.mainPrefix                       | used when the main prefix exists separately.<br />For example, if sclab.io is the domain and the editor domain is app.sclab.io<br />If the mainPrefix value is set to app, app.sclab.io becomes the main It becomes a domain<br /> and this address must match the domain used in ROOT_URL in the environment settings. |
| public.sso                              | string array what you want to use. (google, facebook, kakao, naver)                                                                                                                                                                                                                                                     |
| public.ldap.enabled                     | enable the LDAP login form on the login page (true/false). The server is configured in private.sso.ldap                                                                                                                                                                                                                 |
| public.useForceSSL                      | force redirect http to https                                                                                                                                                                                                                                                                                            |
| public.uploadMaxMB                      | max upload file size (MB)                                                                                                                                                                                                                                                                                               |
| public.editorHosts                      | editor host array                                                                                                                                                                                                                                                                                                       |
| public.tileServerURL                    | Base URL of the map tile server (basemap for map widgets). `install.sh` asks whether to install the tile server and fills this in (default `https://<your domain>/tiles`, routed by `sclab-proxy` to `tileserver-edge`). Empty (default) means the public CARTO tiles, which show an "API KEY REQUIRED" watermark. See "Map tile server" below. |
| public.ai.chat                          | ai chat bot default prompt (If you don't want to use this ai feature, remove "public.ai" field.)                                                                                                                                                                                                                        |
| public.ai.openai.llm                    | OpenAI LLM list array [{"model": "GPT5_MINI","label": "GPT5 mini"}]                                                                                                                                                                                                                                                     |
| public.ai.openai.embed                  | OpenAI embedding model list array [{"model": "text-embedding-3-large","label": "text-embedding-3-large (OPENAI)"}]                                                                                                                                                                                                      |
| public.ai.gemini.llm                    | Gemini LLM list array [{"model": "GEMINI_gemini-3-pro-preview","label": "Gemini 3 PRO"}]                                                                                                                                                                                                                                |
| public.ai.gemini.embed                  | Gemini embedding model list array [{"model": "GEMINI_gemini-embedding-001","label": "gemini-embedding-001 (Gemini)"}]                                                                                                                                                                                                   |
| public.ai.ollama.llm                    | Ollama LLM list array [{"model": "OLLAMA_gemma2:latest","label": "Gemma2 9B"}] you can use any Ollama models with prefix "OLLAMA_"                                                                                                                                                                                      |
| public.ai.ollama.embed                  | Ollama embedding model list array [{"model": "mxbai-embed-large","label": "mxbai-embed-large (OLLAMA)"}] current support model ("mxbai-embed-large")                                                                                                                                                                    |
| public.ai.vllm.llm                      | vLLM LLM list array [{"model": "VLLM_Qwen/Qwen2.5-1.5B-Instruct","label": "Qwen2.5-1.5B (vLLM)"}] you can use any vLLM models with prefix "VLLM_"                                                                                                                                                                       |
| public.ai.vllm.embed                    | vLLM embedding model list array [{"model": "VLLM_mixedbread-ai/mxbai-embed-large-v1","label": "mxbai-embed-large (vLLM)"}] current support model ("mxbai-embed-large")                                                                                                                                                  |
| public.ai.deepseek.llm                  | DeepSeek LLM list array [{"model": "DEEPSEEK_deepseek-v4-pro","label": "DeepSeek V4 Pro"}] you can use any DeepSeek models with prefix "DEEPSEEK_"                                                                                                                                                                      |
| public.ai.\*.llm[].contextLimit         | **Optional.** Max input tokens for that model **in this deployment** (e.g. `{"model": "VLLM_unsloth/Qwen3.8-27B-NVFP4", "label": "Qwen3.8 27B", "contextLimit": 262144}`). A model's own maximum is hardware-independent, so set this to what your GPU can actually hold. If omitted, the model's maximum is used. See "Model context limit" below. |
| public.ai.ocrModels                     | ollama vlm model list array ["OLLAMA_qwen2.5vl:72b"] current support model ("qwen2.5")                                                                                                                                                                                                                                  |
| public.ai.imageModels                   | image generation model list array [{"value": "OPENAI_gpt-image-2","label": "OpenAI Image 2"}] the first item is the default. Use prefix "OPENAI_" for OpenAI image models (e.g. "OPENAI_gpt-image-2.5-sunburst"), Gemini models as is (e.g. "gemini-2.5-flash-image"). To use a new image model just add it here, no code change needed. If omitted, the built-in list is used. |
| public.ai.sqlModel                      | model for SQL generation (e.g., "GPT5", "GPT4.1", "GEMINI_gemini-3-pro-preview", "OLLAMA_gemma2:latest")                                                                                                                                                                                                                |
| public.hub.llmAPI                       | "openai" (default), "gemini", "ollama"                                                                                                                                                                                                                                                                                  |
| private.adminEmail                      | admin email address - If admin account doesn't exists, then create admin account using this email address                                                                                                                                                                                                               |
| private.adminPassword                   | admin password when create admin account, you can change after login.                                                                                                                                                                                                                                                   |
| private.license                         | sclab on-premise license code (required)                                                                                                                                                                                                                                                                                |
| private.backupZipMaxMB                  | max size (MB) of a backup (zip) file that can be uploaded for restore. Default 1048576 (1TB) when omitted; the server enforces it, so the real limit is the free disk space. Backups of tens of GB are streamed, so server memory is not the limit.                                                                     |
| private.sso.google.clientId             | google client id for OAUTH                                                                                                                                                                                                                                                                                              |
| private.sso.google.secret               | google secret for OAUTH                                                                                                                                                                                                                                                                                                 |
| private.sso.naver.clientId              | naver client id for OAUTH                                                                                                                                                                                                                                                                                               |
| private.sso.naver.secret                | naver secret for OAUTH                                                                                                                                                                                                                                                                                                  |
| private.sso.kakao.clientId              | kakao client id for OAUTH                                                                                                                                                                                                                                                                                               |
| private.sso.kakao.secret                | kakao secret for OAUTH                                                                                                                                                                                                                                                                                                  |
| private.sso.facebook.clientId           | facebook client id for OAUTH                                                                                                                                                                                                                                                                                            |
| private.sso.facebook.secret             | facebook secret for OAUTH                                                                                                                                                                                                                                                                                               |
| private.sso.ldap.url                    | LDAP server URL ("ldap://host" or "ldaps://host")                                                                                                                                                                                                                                                                       |
| private.sso.ldap.port                   | LDAP port (default 389, 636 for ldaps)                                                                                                                                                                                                                                                                                  |
| private.sso.ldap.dn                     | direct-bind DN template; "#{username}" is replaced (e.g., "uid=#{username},ou=people,dc=example,dc=com"). Use this OR searchDN.                                                                                                                                                                                         |
| private.sso.ldap.searchDN               | service-account DN for search-then-bind (alternative to dn)                                                                                                                                                                                                                                                             |
| private.sso.ldap.searchCredentials      | service-account password for searchDN                                                                                                                                                                                                                                                                                   |
| private.sso.ldap.base                   | search base DN (e.g., "dc=example,dc=com")                                                                                                                                                                                                                                                                              |
| private.sso.ldap.searchFilter           | user search filter; "#{username}" is replaced (e.g., "(uid=#{username})")                                                                                                                                                                                                                                               |
| private.sso.ldap.defaultDomain          | email domain appended when the directory entry has no mail attribute                                                                                                                                                                                                                                                    |
| private.sso.ldap.createNewUser          | auto-create the SCLAB user on first successful login (true/false)                                                                                                                                                                                                                                                       |
| private.cors                            | CORS header ("Access-Control-Allow-Origin")                                                                                                                                                                                                                                                                             |
| redisOplog                              | redis connection information (only for server)                                                                                                                                                                                                                                                                          |
| redisOplog.redis.port                   | redis port                                                                                                                                                                                                                                                                                                              |
| redisOplog.redis.host                   | redis host                                                                                                                                                                                                                                                                                                              |
| redisOplog.redis.password               | redis password                                                                                                                                                                                                                                                                                                          |
| redisOplog.retryIntervalMs              | redis retry connection interval MS                                                                                                                                                                                                                                                                                      |
| redisOplog.mutationDefaults.optimistic  | Does not do a sync processing on the diffs. But it works by default with client-side mutations.                                                                                                                                                                                                                         |
| redisOplog.mutationDefaults.pushToRedis | Pushes to redis the changes by default.                                                                                                                                                                                                                                                                                 |
| redisOplog.debug                        | Will show timestamp and activity of redis-oplog.                                                                                                                                                                                                                                                                        |

#### Model context limit

A model's maximum context length is a property of the **model**, not of your hardware.
The same model can serve a much smaller context on a 32&nbsp;GB GPU than on a 96&nbsp;GB one,
so on-premise installations need a way to say what *this* machine can actually hold.

There are three layers, from widest to narrowest:

| Layer | Where | Meaning |
|:--|:--|:--|
| Model maximum | built into SCLAB | The largest context the model itself supports. Used when nothing else is set. |
| Deployment limit | `settings.json` → `public.ai.*.llm[].contextLimit` | What the GPU serving this model can hold. Applies to every AI that selects the model. |
| Per-AI override | Editor → AI settings → **Limit input context** | A checkbox plus a token count, for one AI data. Overrides the deployment limit. |

Prompts longer than the effective limit are truncated before the request is sent, so an
over-large value does not fail loudly — the serving backend rejects the request instead.
Set `contextLimit` to match what your backend is actually configured for:

* **Ollama** — the `num_ctx` you serve the model with
* **vLLM** — the `--max-model-len` the server was started with

##### Sizing guidance

The dominant cost is the KV cache, which grows linearly with context length:

```
KV bytes = context_tokens
         x attention_layers x kv_heads x head_dim x 2 (K and V)
         x bytes_per_element (1 for FP8, 2 for FP16/BF16)
```

Add the model weights and roughly 1–2&nbsp;GB for activations to get the total VRAM needed.
Models with hybrid or sliding-window attention only count their full-attention layers here,
which makes them far cheaper per token than the layer count alone suggests.

If a request fails with a *context length exceeded* error from the backend, lower
`contextLimit` (or the per-AI override) rather than raising the backend's limit past what
the GPU can hold — the latter turns a clear rejection into an out-of-memory crash.

#### LDAP login

SCLAB Studio can authenticate users against a corporate **LDAP** server in addition to the built-in ID/password login. When enabled, an LDAP login form is shown on the login page, and on the first successful login the user is created automatically in SCLAB (`createNewUser`). Only the username/password are sent from the browser — all connection details stay on the server.

Enable the form with `public.ldap.enabled` and configure the server under `private.sso.ldap`.

**Example** (direct bind):

```json
"public": { "ldap": { "enabled": true } },
"private": {
  "sso": {
    "ldap": {
      "url": "ldap://ldap.example.com",
      "port": "389",
      "dn": "uid=#{username},ou=people,dc=example,dc=com",
      "base": "dc=example,dc=com",
      "searchFilter": "(uid=#{username})",
      "defaultDomain": "example.com",
      "createNewUser": true
    }
  }
}
```

> For `ldaps://`, set `port` to `636`. If the server certificate is not issued by a public CA, provide the CA certificate (PEM string) via `private.sso.ldap.ldapsCertificate`.

## Running SCLAB Studio

### Quick Command Reference

| Script          | Description                            | Usage                   |
|:----------------|:---------------------------------------|:------------------------|
| `install.sh`    | Initial installation and configuration | `sudo ./install.sh`     |
| `run.sh`        | Start all services                     | `sudo ./run.sh`         |
| `stop.sh`       | Stop all services (data preserved)     | `sudo ./stop.sh`        |
| `restart.sh`    | Restart all services                   | `sudo ./restart.sh`     |
| `logs.sh`       | View real-time logs                    | `sudo ./logs.sh`        |
| `down.sh`       | Stop and remove containers             | `sudo ./down.sh`        |
| `up.sh`         | Alternative start command              | `sudo ./up.sh`          |
| `pull.sh`       | Download latest images                 | `sudo ./pull.sh`        |
| `update.sh`     | Update webapp only                     | `sudo ./update.sh`      |
| `update-all.sh` | Update all services                    | `sudo ./update-all.sh`  |

### Start services

```bash
sudo ./run.sh
```

### Access SCLAB Studio

After starting, you can access SCLAB Studio at:
- **Local development**: https://127.0.0.1
- **Production**: https://sclab-onprem (or the domain you configured)
- **Editor** (if mainPrefix configured): https://editor.sclab-onprem

### Login

Use the administrator credentials that were displayed at the end of the installation:
- **Email**: The email you configured (default: admin@sclab.io)
- **Password**: The password you set or the auto-generated one

**⚠️ Important**: Change your password immediately after first login through the admin interface for security.  

## Managing SCLAB Studio

### Stop services

```bash
sudo ./stop.sh
```

Stops all running SCLAB Studio containers while preserving data.

### Restart services

```bash
sudo ./restart.sh
```

Restarts all SCLAB Studio services (equivalent to stop.sh followed by run.sh).

### View logs

```bash
sudo ./logs.sh
```

Displays real-time logs from all services. Press `Ctrl+C` to exit.

The Rust services (`gis-process`, `mqtt-client`, `mqtt-broker`, `kafka-client`) do not write log files; their logs are shown from the container output (`docker compose logs -f <service>`).

### Completely shutdown services

```bash
sudo ./down.sh
```

Stops and removes all containers. Data volumes are preserved.

### Start services (alternative)

```bash
sudo ./up.sh
```

Alternative to `run.sh`. Starts all services in detached mode.

## Updating SCLAB Studio

### Download latest images

```bash
sudo ./pull.sh
```

Downloads the latest versions of all SCLAB Studio Docker images without stopping services.

> **Upgrading to 2.0.6 (new `background-worker` container)**: threshold evaluation moved from `ai-service` to the new `background-worker` service, which is always installed.
>
> - Update the scripts first (`update-docker-images.sh`): it adds `background-worker.env` and the `background-worker` service to `docker-compose.yml`. If you maintain `docker-compose.yml` by hand, add the service as in this repository (image `sclabio/onpremise-background-worker`, `env_file`: `common.env`, `background-worker.env`).
> - Then `sudo ./pull.sh` and `sudo ./update.sh` (or `./update-all.sh`) start the new container. The ECR pull permission for the new repository is already granted to on-premise accounts.
> - In `ai-service.env` (or `common.env`) the threshold variables (`USE_UNION_THRESHOLD_EVAL`, `THRESHOLD_UNION_*`, `THRESHOLD_API_*`, ...) are no longer read by `ai-service`; remove them and set them in `background-worker.env` if you need non-default values.
> - Offline installations: the bundles from `make-offline-zip.sh` / `make-offline-update-zip.sh` now always include the `background-worker` image and `update-offline-images.sh` loads it.
> - Check with `docker compose logs -f background-worker`.

> **Upgrading an existing installation to the Rust services** (`gis-process`, `mqtt-client`, `mqtt-broker`, `kafka-client`): after updating the scripts (`update-docker-images.sh`), set the following in your existing files, then run `./update.sh`.
>
> - `common.env`: `REDIS_HOST`, `REDIS_PORT`, `REDIS_PASSWORD` (use the same Redis password as `settings.json` > `redisOplog.redis.password`).
> - `gis-process.env`: replace `SERVER_FILE_URL` with `ROOT_URL` (internal webapp address, e.g. `http://webapp`) and remove `PORT` from `gis-process.env`, `mqtt-client.env` and `kafka-client.env`.
> - Remove `METEOR_SETTINGS` and the `data/<service>/logs` volume from those four services in `docker-compose.yml`. Their logs are now shown with `docker compose logs -f <service>`.

### Update webapp only

```bash
sudo ./update.sh
```

Updates only the webapp service:
1. Pulls the latest webapp image
2. Stops the webapp container
3. Restarts with the new image

Use this for quick webapp updates without affecting other services.

### Update all services

```bash
sudo ./update-all.sh
```

Updates all SCLAB Studio services:
1. Pulls all latest images
2. Stops all services
3. Restarts with new images

Use this when multiple services need updating or for major version upgrades.

## get db agent API token

```bash
sudo docker logs sclab-agent
```

## install ollama
[Ollama Install](./ollama/README.md)

## System diagram

![System Diagram](./img/System-Diagram.png)

## How to use Google SMTP server
- Make app password 
- [https://myaccount.google.com/apppasswords](https://myaccount.google.com/apppasswords)
- Change the MAIL_URL environment variable in the common.env file as follows.
- MAIL_URL=smtps://[GMAIL_ID]:[APP_PASSWORD]@smtp.gmail.com:465
- ex) MAIL_URL=smtps://yourname@gmail.com:abcdwxyz1234pqrs@smtp.gmail.com:465
- Change the public.supportEmail value in the settings.json as follows.
- supportEmail: "yourname@gmail.com"
- restart: sudo ./restart.sh

# License

Copyright (c) 2023 SCLAB All rights reserved.
