SELECT
    window_start,
    window_end,
    COUNT(*) AS order_count,
    SUM(amount) AS total_sales,
    AVG(amount) AS avg_amount
FROM TABLE(
    TUMBLE(TABLE orders_stream, DESCRIPTOR(ts), INTERVAL '5' SECONDS)
)
GROUP BY window_start, window_end;