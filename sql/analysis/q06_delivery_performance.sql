-- Q6: What is the average delivery time and on-time delivery rate?
SELECT
    COUNT(*) FILTER (WHERE is_delivered) AS delivered_orders,
    ROUND(AVG(delivery_days) FILTER (WHERE is_delivered), 1) AS avg_delivery_days,
    ROUND(AVG(delay_days) FILTER (WHERE is_delivered AND delay_days > 0), 1) AS avg_late_delay_days,
    ROUND(
        100.0 * COUNT(*) FILTER (WHERE is_on_time)
        / NULLIF(COUNT(*) FILTER (WHERE is_delivered), 0),
        2
    ) AS on_time_pct
FROM dw.fact_orders;
