# Olist E-Commerce Analytics (SQL + Power BI)

End-to-end analysis of **95,824 delivered orders** (`R$ 15.42M` in revenue) from the Brazilian Olist e-commerce dataset, built with **SQL (SQLite)** for ground-truth business analysis and **Power BI (Power Query + Star Schema + DAX)** for interactive executive reporting.

## Key Business Findings

- **Late Delivery Causes a 7x Spike in 1-Star Reviews:** Across `95,824` valid delivered orders, on-time deliveries (`88,163`) averaged **4.29 stars** (`6.60%` 1-star), while late deliveries (`7,661`, `8.00%`) dropped to **2.57 stars** (`46.16%` 1-star).
- **97% One-Time Buyer Problem:** Out of `93,357` unique customers (`customer_unique_id`), **97.00%** purchased only once (`At Risk / Churned`: `71.65%` of users, `69.14%` of revenue), while only **3.00%** (`2,801` buyers) made repeat purchases.
- **Minimal Cohort Retention:** Month-1 retention stayed between **0.18% and 0.72%** across cohorts (the `Nov 2017` Black Friday cohort of `7,060` buyers retained `40` users, or `0.57%`, in Month 1).
- **Peak Revenue & Category Bottlenecks:** Revenue peaked in **November 2017** (`7,289` orders, `R$ 1,153,528.05`, `+53.57%` MoM). Among `52` categories with `>= 100` orders, **office_furniture** (`3.64` avg rating) and **audio** (`12.75%` late rate) showed the steepest fulfillment friction.

## Tech Stack & Data Engineering

- **SQL (`SQLite`):** 4 production scripts using CTEs, window functions (`LAG`, `RANK`), `STRFTIME` cohort math, and `CASE WHEN` SLA flags.
- **Power Query ETL:** Filtered out non-delivered and null-delivery orders, grouped `order_reviews` by `order_id` (`Average`) prior to merging to preserve 1-row-per-order grain, flattened Portuguese category translations into `DimProducts`, and disabled `Enable load` on staging tables.
- **Data Model:** 1-hop Star Schema (`DimDate`, `DimProducts`, `customers`, `sellers`, `FactOrders`, `order_items`) with `1 -> *` single-direction filtering and an inactive `USERELATIONSHIP` date link for delivery-date analysis.
- **DAX:** 11 verified measures (`Total Orders`, `Total Revenue`, `Late Delivery %`, `Avg Review Score`, `Unique Customers`, `MoM Revenue Growth %`, `Category Late Delivery %`, `Category Avg Review Score`, `Category Orders`, `% of Selected Revenue`, `Dynamic Page Title`) matching SQL totals 1-to-1.

## Dashboard Previews

### Executive Overview
[powerbi/report_images/page1_executive_overview.png]

### Delivery SLA & Category Reviews
[powerbi/report_images/page2_delivery_sla.png]

### Star Schema Data Model
[powerbi/report_images/model_star_schema.png]

## Repository Structure

```text
olist-ecommerce-analytics/
├── .gitignore
├── README.md
├── sql/
│   ├── 01_revenue_trends.sql
│   ├── 02_delivery_sla_reviews.sql
│   ├── 03_rfm_segmentation.sql
│   └── 04_cohort_retention_and_categories.sql
└── powerbi/
    └── report_images/
        ├── model_star_schema.png
        ├── page1_executive_overview.png
        └── page2_delivery_sla.png
