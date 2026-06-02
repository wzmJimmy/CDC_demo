## Install Docker Desktop

https://docs.docker.com/desktop/setup/install/mac-install/

```
Docker Desktop
  → Settings
    → Resources

CPUs: 4+
Memory: 8 GB
Disk: 40+ GB
```
## CDC step-by-step
```
docker compose down
docker compose up
```
pre build image with s3 plugin `docker build -t cdc-connect:latest ./connect`
pre build image with spark-on-s3 plugin `docker build -t spark:latest ./spark`

### Step 1
Start stack:
```
./scripts/bootstrap.sh
```

### Step 2
Register connectors:
```
./scripts/register-connectors.sh
```

### Step 3
Generate CDC:
```
./scripts/test-cdc.sh
```

### Step 4
Open MinIO UI
```
http://localhost:9001
Login: minio / miniopassword
```

### Step 5
Inspect Avro files in bucket.

### Step 6
Run schema evolution:
```
./scripts/schema-evolution.sh
```

Observe:
- new schema version
- sink still works
- new Avro schema generated

### Step 7(addtional)
run steps in `work/demo.ipynb` accordingly

## Real-time step-by-step

```
docker compose down
docker compose up
```
### Step 1
Start stack:
```
./scripts/bootstrap.sh
```

### Step 2
<!-- `docker exec -it flink-jobmanager bash -c "cp /opt/flink/usrlib/* /opt/flink/lib"` -->
`docker exec -it flink-jobmanager ./bin/sql-client.sh  --jar /opt/flink/usrlib/flink-sql-connector-kafka.jar` then run sqls in flink


### Step 3
run steps in `work/stream_producer.ipynb`


## Notes

1. minIO: http://localhost:9001/
2. mysql: docker exec -it mysql mysql -p
3. schema registry: http://localhost:8080/
4. kafka UI: http://localhost:8085/
5. kafka connect: http://localhost:8083/connectors?expand=status
6. pyspark on jupyter: http://localhost:8888/lab/