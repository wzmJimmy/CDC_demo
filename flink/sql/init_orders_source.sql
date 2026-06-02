CREATE TABLE orders_stream (
    id BIGINT,
    customer_id BIGINT,
    amount DOUBLE,
    created_at STRING,
    ts AS TO_TIMESTAMP(created_at, 'yyyy-MM-dd''T''HH:mm:ss.SSS'),
    WATERMARK FOR ts AS ts - INTERVAL '5' SECOND
) WITH (
    'connector' = 'kafka',
    'topic' = 'orders_stream',
    'properties.bootstrap.servers' = 'kafka:9092',
    'properties.group.id' = 'flink-demo',
    'scan.startup.mode' = 'earliest-offset',
    'format' = 'json'
);