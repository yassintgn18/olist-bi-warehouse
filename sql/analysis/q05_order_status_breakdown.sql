-- Q5: How many orders fall into each order status and what share of total orders is each?
SELECT
    os.order_status,
    COUNT(*) AS order_count,
    ROUND(100.0 * COUNT(*) / SUM(COUNT(*)) OVER (), 2) AS share_pct
FROM dw.fact_orders fo
JOIN dw.dim_order_status os ON fo.order_status_key = os.order_status_key
GROUP BY os.order_status
ORDER BY order_count DESC;
