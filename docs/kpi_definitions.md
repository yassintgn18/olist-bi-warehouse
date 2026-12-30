# KPI Definitions — Olist E-Commerce Warehouse (`dw`)

> All KPIs are calculated directly from the `dw` star schema (`fact_order_items`, `fact_orders`, `dim_customer`, `dim_date`, `dim_order_status`). No KPI averages an average.

| KPI Name | Business Question | Grain | Additivity | Formula (Words) | Target / Benchmark |
|---|---|---|---|---|---|
| **Total Revenue** | How much gross revenue did Olist generate? | Order item | **Additive** | Sum of `price + freight_value` | Control total: **R$ 15,843,553.24** |
| **Number of Orders** | How many unique orders were placed? | Order | **Additive** | Distinct count of `order_id` | Track monthly trend |
| **Average Order Value (AOV)** | How much revenue does an average order generate? | Order | **Non-additive** | Total Revenue ÷ Number of Orders | **> R$ 150.00** |
| **On-Time Delivery Rate** | What share of delivered orders arrived on time? | Delivered order | **Non-additive** | (On-time delivered orders ÷ Total delivered orders) × 100 | **≥ 90.0%** |
| **Average Review Score** | How satisfied are customers? | Order (deduplicated) | **Non-additive** | Avg of distinct `review_score` per `order_id` | **≥ 4.0 / 5.0** |
| **Cancellation Rate** | What share of orders were canceled? | Order | **Non-additive** | (Canceled orders ÷ Total orders) × 100 | **< 1.0%** |
| **Repeat Customer Rate** | What % of real customers ordered more than once? | Customer (`customer_unique_id`) | **Non-additive** | (Customers with > 1 order ÷ Total unique customers) × 100 | **≥ 5.0%** |
| **MoM Growth (%)** | How did revenue change vs. last month? | Month | **Non-additive** | ((Current Month − Prev Month) ÷ Prev Month) × 100 | **> 0%** |
| **YoY Growth (%)** | How did revenue change vs. same month last year? | Month-Year | **Non-additive** | ((Current Month − Same Month Last Year) ÷ Same Month Last Year) × 100 | **> 15%** |

## SQL Formulas

```sql
-- 1. Total Revenue
SELECT ROUND(SUM(item_total), 2) AS total_revenue FROM dw.fact_order_items;

-- 2. Number of Orders
SELECT COUNT(DISTINCT order_id) AS number_of_orders FROM dw.fact_orders;

-- 3. Average Order Value (AOV)
SELECT ROUND(SUM(order_total) / NULLIF(COUNT(DISTINCT order_id), 0), 2) AS aov FROM dw.fact_orders;

-- 4. On-Time Delivery Rate
SELECT ROUND(100.0 * COUNT(*) FILTER (WHERE is_on_time = TRUE)
    / NULLIF(COUNT(*) FILTER (WHERE is_delivered = TRUE), 0), 2) AS on_time_pct
FROM dw.fact_orders;

-- 5. Average Review Score (deduplicated per order_id)
WITH reviews AS (SELECT DISTINCT order_id, review_score FROM dw.fact_order_items WHERE review_score IS NOT NULL)
SELECT ROUND(AVG(review_score), 2) AS avg_review_score FROM reviews;

-- 6. Cancellation Rate
SELECT ROUND(100.0 * COUNT(*) FILTER (WHERE os.order_status = 'canceled')
    / NULLIF(COUNT(*), 0), 2) AS cancellation_rate_pct
FROM dw.fact_orders fo JOIN dw.dim_order_status os ON fo.order_status_key = os.order_status_key;

-- 7. Repeat Customer Rate (uses customer_unique_id)
WITH cust_orders AS (
    SELECT dc.customer_unique_id, COUNT(DISTINCT fo.order_id) AS cnt
    FROM dw.fact_orders fo JOIN dw.dim_customer dc ON fo.customer_key = dc.customer_key
    GROUP BY dc.customer_unique_id
)
SELECT ROUND(100.0 * COUNT(*) FILTER (WHERE cnt > 1) / NULLIF(COUNT(*), 0), 2) AS repeat_rate_pct
FROM cust_orders;

-- 8. MoM Growth (%)
WITH monthly AS (
    SELECT d.year, d.month, SUM(f.item_total) AS rev
    FROM dw.fact_order_items f JOIN dw.dim_date d ON f.purchase_date_key = d.date_key
    WHERE d.date_key != -1 GROUP BY d.year, d.month
)
SELECT year, month, ROUND(rev, 2) AS revenue,
       ROUND(100.0 * (rev - LAG(rev) OVER (ORDER BY year, month))
             / NULLIF(LAG(rev) OVER (ORDER BY year, month), 0), 2) AS mom_growth_pct
FROM monthly ORDER BY year, month;

-- 9. YoY Growth (%)
WITH monthly AS (
    SELECT d.year, d.month, SUM(f.item_total) AS rev
    FROM dw.fact_order_items f JOIN dw.dim_date d ON f.purchase_date_key = d.date_key
    WHERE d.date_key != -1 GROUP BY d.year, d.month
)
SELECT year, month, ROUND(rev, 2) AS revenue,
       ROUND(100.0 * (rev - LAG(rev, 12) OVER (ORDER BY year, month))
             / NULLIF(LAG(rev, 12) OVER (ORDER BY year, month), 0), 2) AS yoy_growth_pct
FROM monthly ORDER BY year, month;
