-- Q4: How is total payment value distributed across payment types?
SELECT
    pt.payment_type,
    COUNT(*) AS transactions,
    ROUND(SUM(fp.payment_value), 2) AS total_paid,
    ROUND(100.0 * SUM(fp.payment_value) / SUM(SUM(fp.payment_value)) OVER (), 2) AS share_pct
FROM dw.fact_order_payments fp
JOIN dw.dim_payment_type pt ON fp.payment_type_key = pt.payment_type_key
GROUP BY pt.payment_type
ORDER BY total_paid DESC;
