-- ============================================================
-- RetailIQ: Customer Retention & Cohort Analysis
-- Module 08
-- ============================================================


-- ============================================================
-- 1. CUSTOMER FIRST PURCHASE
-- ============================================================

CREATE OR REPLACE VIEW analytics.customer_first_purchase AS

SELECT
    c.customer_unique_id,

    MIN(o.order_purchase_timestamp)::DATE AS first_purchase_date,

    DATE_TRUNC(
        'month',
        MIN(o.order_purchase_timestamp)
    )::DATE AS cohort_month

FROM staging.orders o

INNER JOIN staging.customers c
    ON o.customer_id = c.customer_id

WHERE o.order_status = 'delivered'

GROUP BY c.customer_unique_id;


-- ============================================================
-- 2. CUSTOMER MONTHLY PURCHASE ACTIVITY
-- ============================================================

CREATE OR REPLACE VIEW analytics.customer_monthly_activity AS

SELECT
    c.customer_unique_id,

    DATE_TRUNC(
        'month',
        o.order_purchase_timestamp
    )::DATE AS activity_month,

    COUNT(DISTINCT o.order_id) AS delivered_orders,

    SUM(os.merchandise_revenue) AS merchandise_revenue

FROM staging.orders o

INNER JOIN staging.customers c
    ON o.customer_id = c.customer_id

INNER JOIN analytics.order_sales os
    ON o.order_id = os.order_id

WHERE o.order_status = 'delivered'

GROUP BY
    c.customer_unique_id,
    DATE_TRUNC('month', o.order_purchase_timestamp)::DATE;


-- ============================================================
-- 3. CUSTOMER COHORT ACTIVITY
-- ============================================================

CREATE OR REPLACE VIEW analytics.customer_cohort_activity AS

SELECT
    cma.customer_unique_id,

    cfp.cohort_month,

    cma.activity_month,

    (
        (
            EXTRACT(YEAR FROM cma.activity_month)
            - EXTRACT(YEAR FROM cfp.cohort_month)
        ) * 12
        +
        (
            EXTRACT(MONTH FROM cma.activity_month)
            - EXTRACT(MONTH FROM cfp.cohort_month)
        )
    )::INTEGER AS cohort_index,

    cma.delivered_orders,

    cma.merchandise_revenue

FROM analytics.customer_monthly_activity cma

INNER JOIN analytics.customer_first_purchase cfp
    ON cma.customer_unique_id = cfp.customer_unique_id;


-- ============================================================
-- 4. COHORT RETENTION ANALYSIS
-- ============================================================

CREATE OR REPLACE VIEW analytics.customer_cohort_retention AS

WITH cohort_sizes AS (

    SELECT
        cohort_month,

        COUNT(DISTINCT customer_unique_id) AS cohort_size

    FROM analytics.customer_first_purchase

    GROUP BY cohort_month

),

cohort_activity AS (

    SELECT
        cohort_month,

        cohort_index,

        COUNT(DISTINCT customer_unique_id) AS active_customers

    FROM analytics.customer_cohort_activity

    GROUP BY
        cohort_month,
        cohort_index

)

SELECT
    ca.cohort_month,

    ca.cohort_index,

    cs.cohort_size,

    ca.active_customers,

    ROUND(
        ca.active_customers::NUMERIC
        / NULLIF(cs.cohort_size, 0) * 100,
        2
    ) AS retention_percentage

FROM cohort_activity ca

INNER JOIN cohort_sizes cs
    ON ca.cohort_month = cs.cohort_month;


-- ============================================================
-- 5. COMPLETE COHORT RETENTION ANALYSIS
-- Includes months with zero customer activity
-- ============================================================

CREATE OR REPLACE VIEW analytics.customer_cohort_retention_complete AS

WITH observation_period AS (

    SELECT
        MAX(activity_month) AS latest_activity_month

    FROM analytics.customer_monthly_activity

),

cohort_sizes AS (

    SELECT
        cohort_month,

        COUNT(DISTINCT customer_unique_id) AS cohort_size

    FROM analytics.customer_first_purchase

    GROUP BY cohort_month

),

cohort_month_grid AS (

    SELECT
        cs.cohort_month,

        cs.cohort_size,

        gs.cohort_index

    FROM cohort_sizes cs

    CROSS JOIN observation_period op

    CROSS JOIN LATERAL GENERATE_SERIES(
        0,
        (
            (
                EXTRACT(YEAR FROM op.latest_activity_month)
                - EXTRACT(YEAR FROM cs.cohort_month)
            ) * 12
            +
            (
                EXTRACT(MONTH FROM op.latest_activity_month)
                - EXTRACT(MONTH FROM cs.cohort_month)
            )
        )::INTEGER
    ) AS gs(cohort_index)

),

cohort_activity AS (

    SELECT
        cohort_month,

        cohort_index,

        COUNT(DISTINCT customer_unique_id) AS active_customers

    FROM analytics.customer_cohort_activity

    GROUP BY
        cohort_month,
        cohort_index

)

SELECT
    cmg.cohort_month,

    cmg.cohort_index,

    cmg.cohort_size,

    COALESCE(
        ca.active_customers,
        0
    ) AS active_customers,

    ROUND(
        COALESCE(ca.active_customers, 0)::NUMERIC
        / NULLIF(cmg.cohort_size, 0) * 100,
        2
    ) AS retention_percentage

FROM cohort_month_grid cmg

LEFT JOIN cohort_activity ca
    ON cmg.cohort_month = ca.cohort_month
    AND cmg.cohort_index = ca.cohort_index;