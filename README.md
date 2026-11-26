# RetailPulse 360: Cloud Data Warehouse & Predictive Retention Engine on BigQuery

An end-to-end Medallion-architecture data warehouse, behavioral sessionization pipeline, and in-warehouse Machine Learning engine built on **Google BigQuery** and **Looker Studio**.

## Architecture Overview

```text
[bigquery-public-data.thelook_ecommerce]
                 │
                 ▼
   ┌───────────────────────────┐
   │  retailpulse_raw (Bronze) │  Raw source snapshots (Orders, Items, Users, Products, Events)
   └─────────────┬─────────────┘
                 │  SQL Cleaning, Margin Calculation & 30-Min Window Sessionization
                 ▼
   ┌───────────────────────────┐
   │  retailpulse_stg (Silver) │  stg_order_items, stg_clickstream_sessions (729K+ sessions)
   └─────────────┬─────────────┘
                 │  Star Schema Modeling + Nested ARRAY<STRUCT> + Partitioning/Clustering
                 ▼
   ┌───────────────────────────┐
   │ retailpulse_mart (Gold)   │  dim_customers, dim_products, fact_orders_nested
   └──────┬─────────────┬──────┘
          │             │
          ▼             ▼
   [BigQuery ML]  [Governance & BI]
   • Churn Model   • SHA256 PII Masking View
   • CLV Regressor • Looker Studio 2-Page Executive Dashboard
