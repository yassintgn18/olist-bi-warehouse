-- Q8: What percentage of unique customers placed more than one order?
WITH customer_orders AS (
    SELECT
        customer_key,
        COUNT(*) AS order_count
    FROM dw.fact_orders
    GROUP BY customer_key
)
SELECT
    COUNT(*) AS total_customers,
    COUNT(*) FILTER (WHERE order_count > 1) AS repeat_customers,
    ROUND(100.0 * COUNT(*) FILTER (WHERE order_count > 1) / COUNT(*), 2) AS repeat_rate_pct
FROM customer_orders;
