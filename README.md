# Olist E-Commerce Data Warehouse & Power BI Dashboard

End-to-end Business Intelligence project transforming raw Olist e-commerce CSVs into a PostgreSQL Star Schema (`dw`) and a 3-page interactive Power BI dashboard.

## Highlights
- **Architecture:** Star Schema in PostgreSQL (`dw` schema) with 6 dimensions and 3 fact tables
- **Query Performance:** ~**1.398 ms** benchmark after indexing
- **Control Total Verified:** Total Revenue = **R$ 15,843,553.24** across SQL and Power BI
- **DAX & Modeling:** Single-direction `* → 1` relationships, `dim_date` marked as Date Table, role-playing dates via `USERELATIONSHIP`, and 12+ measures in `_Measures`
- **Documentation:** Single source of truth for metrics in [`docs/kpi_definitions.md`](docs/kpi_definitions.md)

## Dashboard Previews

### Model View (Star Schema)
![Model View](docs/images/model_view.png)

### Page 1: Executive Overview
![Overview](docs/images/page1_overview.png)

### Page 2: Products & Payments
![Products & Payments](docs/images/page2_products_payments.png)

### Page 3: Delivery & Customers
![Delivery & Customers](docs/images/page3_delivery_customers.png)