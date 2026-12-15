-- ============================================
-- RetailIQ: Sales Analytics
-- Module 1: Order-Level Sales Summary
-- ============================================

-- One row per order.
-- Aggregate order items before joining to orders
-- to prevent duplicate rows and revenue inflation.

CREATE OR REPLACE VIEW analytics.order_sales AS

WITH item_summary AS (
    SELECT
        order_id,
        COUNT(*) AS total_items,
        COUNT(DISTINCT product_id) AS unique_products,
        COUNT(DISTINCT seller_id) AS unique_sellers,
        SUM(price) AS merchandise_revenue,
        SUM(freight_value) AS total_freight
    FROM staging.order_items
    GROUP BY order_id
)

SELECT
    o.order_id,
    o.customer_id,
    o.order_status,
    o.order_purchase_timestamp,
    o.order_purchase_timestamp::DATE AS purchase_date,

    COALESCE(i.total_items, 0) AS total_items,
    COALESCE(i.unique_products, 0) AS unique_products,
    COALESCE(i.unique_sellers, 0) AS unique_sellers,

    COALESCE(i.merchandise_revenue, 0) AS merchandise_revenue,
    COALESCE(i.total_freight, 0) AS total_freight,

    COALESCE(i.merchandise_revenue, 0)
        + COALESCE(i.total_freight, 0) AS total_order_value

FROM staging.orders o

LEFT JOIN item_summary i
    ON o.order_id = i.order_id;


-- ============================================
-- Monthly Sales Summary
-- ============================================

CREATE OR REPLACE VIEW analytics.monthly_sales AS

SELECT
    DATE_TRUNC('month', purchase_date)::DATE AS sales_month,
    order_status,

    COUNT(*) AS total_orders,
    SUM(total_items) AS total_items,

    ROUND(SUM(merchandise_revenue), 2)
        AS merchandise_revenue,

    ROUND(SUM(total_freight), 2)
        AS freight_revenue,

    ROUND(SUM(total_order_value), 2)
        AS total_order_value,

    ROUND(AVG(merchandise_revenue), 2)
        AS average_merchandise_value_per_order

FROM analytics.order_sales

GROUP BY
    DATE_TRUNC('month', purchase_date)::DATE,
    order_status;


\echo 'Sales analytics views created successfully.'