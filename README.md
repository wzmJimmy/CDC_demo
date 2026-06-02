# CDC Demo — Change Data Capture & Streaming

A local Docker-based demo for **Change Data Capture (CDC)** and **real-time streaming** using MySQL, Kafka, Spark, and Flink. The stack runs entirely on your machine and mirrors a common production pattern: capture database changes, stream them through Kafka, land them in object storage, and process them with batch or streaming engines.

## What This Demo Covers

### Track 1: CDC pipeline (MySQL → Kafka → MinIO)

1. **MySQL** holds an `inventory` database with `customers` and `orders` tables.
2. **Debezium** (via Kafka Connect) reads MySQL binlog changes and publishes them to Kafka topics (`dbserver1.inventory.*`).
3. **Apicurio Schema Registry** stores Avro schemas for the change events.
4. **Confluent S3 Sink Connector** writes Parquet files to **MinIO** (S3-compatible storage), partitioned by date/hour.
5. **Spark** (Jupyter) reads the Parquet landing zone and merges CDC events into a **Delta Lake** table — handling inserts, updates, deletes, and schema evolution.

### Track 2: Real-time streaming (Kafka → Flink)

1. **Spark** (Jupyter) produces synthetic order events to a Kafka topic (`orders_stream`).
2. **Flink SQL** consumes the stream and runs windowed aggregations (order count, total/average sales).

## Stack Components

| Service | Port | Purpose |
|---------|------|---------|
| MySQL | 3306 | Source database |
| Kafka | 9092 | Event streaming backbone |
| Schema Registry (Apicurio) | 8080 | Avro schema management |
| Kafka Connect | 8083 | Debezium source + S3 sink connectors |
| MinIO | 9000 / 9001 | S3-compatible object storage (API / Console) |
| Kafka UI | 8085 | Browse topics and messages |
| Spark (Jupyter) | 8888 | CDC merge demo + stream producer |
| Flink | 8081 | Streaming SQL job manager UI |

## Prerequisites

- [Docker Desktop](https://docs.docker.com/desktop/setup/install/mac-install/) with:
  - **CPUs:** 4+
  - **Memory:** 8 GB
  - **Disk:** 40+ GB

## Quick Start

### 1. Build custom images

```bash
docker build -t cdc-connect:latest ./connect
docker build -t spark:latest ./spark
```

The Connect image bundles Debezium, the Confluent S3 sink plugin, and the Apicurio Avro converter. The Spark image adds Delta Lake and S3/MinIO support.

### 2. Download Flink Kafka connector

```bash
./flink/dependency.sh
```

This downloads `flink-sql-connector-kafka.jar` into `flink/lib/`.

### 3. Start the stack

```bash
docker compose up -d
# or
./scripts/bootstrap.sh
```

`bootstrap.sh` also creates the `cdc-demo` bucket in MinIO.

---

## CDC Walkthrough

```mermaid
flowchart LR
    MySQL["MySQL<br/>inventory"] -->|binlog| Debezium["Debezium<br/>(Connect)"]
    Debezium -->|topics| Kafka["Kafka"]
    Kafka -->|Parquet<br/>S3 Sink| MinIO["MinIO<br/>(Parquet)"]
    Debezium --> Apicurio["Apicurio<br/>(Avro)"]
    MinIO -->|read/merge| Spark["Spark/Jupyter<br/>Delta Lake"]
```

### Step 1 — Register connectors

```bash
./scripts/register-connectors.sh
```

Registers the Debezium MySQL source and S3 sink connectors via the Connect REST API.

### Step 2 — Generate change events

```bash
./scripts/test-cdc.sh
```

Inserts, updates, and deletes rows in the `customers` table.

### Step 3 — Inspect output in MinIO

Open [http://localhost:9001](http://localhost:9001) (login: `minio` / `miniopassword`) and browse Parquet files under the `cdc-demo` bucket.

### Step 4 — Test schema evolution

```bash
./scripts/schema-evolution.sh
```

Adds a `loyalty_tier` column to `customers` and inserts a new row. The sink continues writing, and Apicurio registers the updated schema.

### Step 5 — Merge CDC into Delta Lake (Spark)

Open [http://localhost:8888/lab](http://localhost:8888/lab) and run `spark/demo.ipynb`. The notebook:

- Reads Parquet CDC files from MinIO
- Merges changes into a Delta Lake table (insert / update / delete via `__deleted` flag)
- Supports schema auto-merge for evolved columns like `loyalty_tier`

---

## Streaming Walkthrough

```mermaid
flowchart LR
    Producer["Spark/Jupyter<br/>(producer)"] -->|orders_stream| Kafka["Kafka"]
    Kafka -->|windowed agg| Flink["Flink SQL<br/>(aggregates)"]
```

### Step 1 — Start Flink SQL client

```bash
docker exec -it flink-jobmanager ./bin/sql-client.sh \
  --jar /opt/flink/usrlib/flink-sql-connector-kafka.jar
```

Run the SQL in `flink/sql/init_orders_source.sql` to create the Kafka source table, then `flink/sql/aggregate_query.sql` for 5-second tumbling window aggregates.

### Step 2 — Produce stream data

In Jupyter ([http://localhost:8888/lab](http://localhost:8888/lab)), run `spark/stream_producer.ipynb` to publish synthetic order events to the `orders_stream` topic.

Watch aggregated results appear in the Flink SQL client.

---

## Project Layout

```
cdc_demo/
├── connect/
│   ├── Dockerfile                  # Kafka Connect + Debezium + S3 + Apicurio
│   └── connectors/
│       ├── mysql-source.json       # Debezium MySQL CDC source
│       └── s3-sink.json            # S3/MinIO Parquet sink
├── flink/
│   ├── dependency.sh               # Download Flink Kafka connector JAR
│   ├── lib/                        # Connector JARs (gitignored)
│   └── sql/
│       ├── init_orders_source.sql  # Kafka source table DDL
│       └── aggregate_query.sql     # Windowed aggregation query
├── mysql/
│   ├── init.sql                    # Database schema + seed data
│   └── my.cnf                      # MySQL binlog configuration
├── scripts/
│   ├── bootstrap.sh                # Start stack + create MinIO bucket
│   ├── register-connectors.sh      # Register Connect connectors
│   ├── test-cdc.sh                 # Insert/update/delete test data
│   └── schema-evolution.sh         # ALTER TABLE + new row
├── spark/
│   ├── Dockerfile                  # Jupyter + PySpark + Delta + S3
│   ├── demo.ipynb                  # CDC → Delta Lake merge demo
│   └── stream_producer.ipynb       # Kafka order event producer
├── docker-compose.yml
└── steps.md                        # Original step-by-step notes
```

## Useful URLs & Commands

| Resource | URL / Command |
|----------|---------------|
| MinIO Console | http://localhost:9001 (`minio` / `miniopassword`) |
| Kafka UI | http://localhost:8085 |
| Schema Registry | http://localhost:8080 |
| Connect REST API | http://localhost:8083/connectors?expand=status |
| Jupyter (Spark) | http://localhost:8888/lab |
| Flink Dashboard | http://localhost:8081 |
| MySQL CLI | `docker exec -it mysql mysql -uroot -proot inventory` |

## Cleanup

```bash
docker compose down
```

To remove volumes and start fresh:

```bash
docker compose down -v
```
