#!/bin/bash

docker compose up -d

echo "Waiting for services..."
sleep 10

echo "Creating MinIO bucket..."

docker exec minio \
  mc alias set local http://localhost:9000 minio miniopassword

docker exec minio \
  mc mb local/cdc-demo