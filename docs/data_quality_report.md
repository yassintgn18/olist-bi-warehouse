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