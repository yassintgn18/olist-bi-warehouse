# Data Quality Report (Draft - Phase 1)

## Dataset Facts (Not Issues)
- 9 CSV files loaded from Kaggle into `data/raw/`.
- `olist_orders_dataset.csv`: 99,441 rows. Date range (`order_purchase_timestamp`): 2016-09-04 to 2018-10-17.
- `olist_customers_dataset.csv`: 99,441 rows, 96,096 unique `customer_unique_id` (2,997 repeat buyers).

## Data Quality Issues Found
| Table | Issue | % / Count |
|---|---|---|
| `olist_customers_dataset.csv` | `customer_id` changes per order; does not identify a unique person | 99,441 rows vs 96,096 unique people |
| `olist_products_dataset.csv` | Missing `product_category_name`, name/desc length, photos qty | 1.85% |
| `olist_products_dataset.csv` | Missing weight & dimensions (`g`, `cm`) | 0.01% |
| `olist_products_dataset.csv` | Typos in column names (`lenght` instead of `length`) | 2 columns |
| `olist_orders_dataset.csv` | Missing `order_approved_at` | 0.16% |
| `olist_orders_dataset.csv` | Missing `order_delivered_carrier_date` | 1.79% |
| `olist_orders_dataset.csv` | Missing `order_delivered_customer_date` | 2.98% |
| `olist_order_reviews_dataset.csv` | Missing `review_comment_title` / `review_comment_message` | 88.34% / 58.70% |


# Data Quality Report — Olist E-Commerce Warehouse

## 1. Staging Cleaning Summary (Raw vs Clean vs Rejected)
| Source Table | Raw Rows | Clean Rows | Rejected Rows | Notes |
|---|---:|---:|---:|---|
| `product_category_name_translation` | 71 | 71 | 0 | Trimmed & lowercased Portuguese/English names |
| `sellers` | 3,095 | 3,095 | 0 | Trimmed IDs/zips, standardized city (`INITCAP`) & state (`UPPER`) |
| `customers` | 99,441 | 99,441 | 0 | Trimmed keys, standardized city (`INITCAP`) & state (`UPPER`) |
| `geolocation` | 1,000,163 | 19,015 | 0 | Deduplicated to 1 averaged lat/lng center point per `zip_code_prefix` |
| `products` | 32,951 | 32,951 | 0 | Fixed `lenght` typos, cast numeric dims, joined English category (`'unknown'` fallback) |
| `order_payments` | 103,886 | 103,886 | 0 | Cast numeric/int types, lowercased `payment_type`, verified `payment_value >= 0` |
| `order_reviews` | 99,224 | 98,673 | 0 | Deduplicated 551 duplicate rows (kept latest `review_answer_timestamp` per `order_id`) |
| `order_items` | 112,650 | 112,650 | 0 | Cast timestamps/numerics, verified `price >= 0`, `freight_value >= 0`, 0 orphan `product_id`s |
| `orders` | 99,441 | 99,441 | 0 | Cast 5 timestamp columns, kept NULL delivery dates, added `is_delivered` flag |

## 2. Four Data Quality Dimensions
- **Completeness:** All primary/foreign keys (`order_id`, `customer_id`, `product_id`, `seller_id`) are 100% populated (0 missing keys rejected). Undelivered/canceled orders legitimately retain `NULL` delivery timestamps and are flagged via `is_delivered`. Missing product categories are preserved via `LEFT JOIN` and labeled `'unknown'`.
- **Accuracy:** All prices, freight values, and payment values passed non-negative checks (`>= 0`). All review scores passed the valid range check (`1` to `5`). No orphan `product_id` values exist in `order_items`.
- **Consistency:** Whitespace was trimmed across all text columns; city names use `INITCAP`, state codes use `UPPER`, and payment/category/status values use `LOWER`. Raw CSV `lenght` typos in `products` were renamed to `length`. Duplicate `geolocation` zip codes and duplicate `order_reviews` per order were deduplicated to prevent fan-out double-counting in joins.
- **Timeliness:** Every raw table in `staging` carries UTC ingestion metadata (`loaded_at`) and lineage (`source_file`). All date/time fields were cast from raw `TEXT` to `TIMESTAMP` for accurate delivery-time and period-over-period calculations.

## 3. Rejected Rows Audit
- Quarantine table: `staging.rejected_rows` (`source_table`, `row_key`, `rule_name`, `reason`, `loaded_at`).
- Hard-rule rejects logged: **0 rows** across all 9 source tables.
- Balance check: Every table passed `raw_rows = clean_rows + rejected_rows` (with expected deduplication documented for `geolocation` and `order_reviews`).