#!/bin/bash

curl -X POST \
  -H "Content-Type: application/json" \
  http://localhost:8083/connectors \
  -d @connect/connectors/mysql-source.json

curl -X POST \
  -H "Content-Type: application/json" \
  http://localhost:8083/connectors \
  -d @connect/connectors/s3-sink.json