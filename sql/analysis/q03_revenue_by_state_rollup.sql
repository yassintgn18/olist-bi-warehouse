-- Q3: What is the total revenue by customer state and year, including subtotals and grand total?
SELECT
    COALESCE(d.year::TEXT, 'ALL YEARS') AS year,
    COALESCE(c.customer_state, 'ALL STATES') AS customer_state,
    ROUND(SUM(f.item_total), 2) AS total_revenue
FROM dw.fact_order_items f
JOIN dw.dim_customer c ON f.customer_key = c.customer_key
JOIN dw.dim_date d ON f.purchase_date_key = d.date_key
WHERE d.date_key != -1
GROUP BY ROLLUP(d.year, c.customer_state)
ORDER BY d.year NULLS LAST, total_revenue DESC;
