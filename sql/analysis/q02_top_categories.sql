-- Q1: What is the monthly revenue, order volume, and month-over-month (MoM) growth?
WITH monthly_sales AS (
    SELECT
        d.year,
        d.month,
        d.month_name,
        COUNT(DISTINCT f.order_id) AS total_orders,
        ROUND(SUM(f.item_total), 2) AS total_revenue
    FROM dw.fact_order_items f
    JOIN dw.dim_date d ON f.purchase_date_key = d.date_key
    WHERE d.date_key != -1
    GROUP BY d.year, d.month, d.month_name
)
SELECT
    year,
    month,
    month_name,
    total_orders,
    total_revenue,
    LAG(total_revenue) OVER (ORDER BY year, month) AS prev_month_revenue,
    ROUND(
        100.0 * (total_revenue - LAG(total_revenue) OVER (ORDER BY year, month))
        / NULLIF(LAG(total_revenue) OVER (ORDER BY year, month), 0),
        2
    ) AS mom_growth_pct
FROM monthly_sales
ORDER BY year, month;
