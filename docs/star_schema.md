# Star Schema (Galaxy / Fact Constellation) — `dw` Schema

## 1. Dimensions (Shared)
| Table | Surrogate Key (PK) | Natural Key | SCD / Notes |
|---|---|---|---|
| `dw.dim_date` | `date_key` (`INT`, `YYYYMMDD`) | `full_date` | Zero-gap calendar; includes `-1` = `'Unknown'` member for NULL dates |
| `dw.dim_customer` | `customer_key` (`SERIAL`) | `customer_unique_id` | One row per real person (enables Q10 Repeat Customer Rate) |
| `dw.dim_product` | `product_key` (`SERIAL`) | `product_id` | English category names (`'unknown'` fallback), cm/g dimensions |
| `dw.dim_seller` | `seller_key` (`SERIAL`) | `seller_id` | **SCD Type 2** (`valid_from`, `valid_to`, `is_current`) |
| `dw.dim_order_status` | `order_status_key` (`SERIAL`) | `order_status` | Order lifecycle status (`delivered`, `canceled`, etc.) |
| `dw.dim_payment_type` | `payment_type_key` (`SERIAL`) | `payment_type` | Payment method (`credit_card`, `boleto`, `voucher`, `debit_card`) |

## 2. Fact Tables
| Table | Grain | Foreign Keys (Surrogate Only) | Measures & Additivity |
|---|---|---|---|
| `dw.fact_order_items` | **Transaction:** 1 row = 1 item in an order | `purchase_date_key`, `customer_key`, `product_key`, `seller_key`, `order_status_key` | `price` (**Additive**), `freight_value` (**Additive**), `item_total` (**Additive**), `review_score` (**Non-additive** — avg/dedup by `order_id`) |
| `dw.fact_orders` | **Accumulating Snapshot:** 1 row = 1 whole order | `customer_key`, `order_status_key`, `purchase_date_key`, `approved_date_key`, `delivered_date_key`, `estimated_date_key` | `order_total` (**Additive**), `delivery_days` (**Non-additive** — ratio/avg), `delay_days` (**Non-additive**), `is_delivered` / `is_on_time` (Flags / **Non-additive** rates) |
| `dw.fact_order_payments` | **Transaction:** 1 row = 1 payment transaction | `purchase_date_key`, `payment_type_key` | `payment_value` (**Additive**), `payment_installments` (**Non-additive**) |

## 3. Relationship Summary
- All foreign keys flow **Fact → Dimension** (`NOT NULL` enforced; NULL dates map to `dim_date.date_key = -1`).
- Every surrogate key is unique in its dimension table.
- Business questions **Q1, Q2, Q8, Q9** → `fact_order_items`; **Q3, Q5, Q6, Q7, Q10** → `fact_orders`; **Q4** → `fact_order_payments`.