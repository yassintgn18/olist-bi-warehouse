-- Q7: Which delivered orders were the most delayed compared to their estimated delivery date?
SELECT
    fo.order_id,
    c.customer_state,
    fo.delivery_days,
    fo.delay_days,
    ROUND(fo.order_total, 2) AS order_total
FROM dw.fact_orders fo
JOIN dw.dim_customer c ON fo.customer_key = c.customer_key
WHERE fo.is_delivered = TRUE
  AND fo.delay_days > 0
ORDER BY fo.delay_days DESC
LIMIT 10;
