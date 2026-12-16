-- ============================================================
-- RetailIQ: Customer Intelligence
-- Module 07: RFM Analysis and Customer Segmentation
-- ============================================================

-- ============================================================
-- 1. CUSTOMER-LEVEL RFM ANALYSIS
-- ============================================================

CREATE OR REPLACE VIEW analytics.customer_rfm AS

WITH customer_rfm AS (
    SELECT
        c.customer_unique_id,

        MAX(o.order_purchase_timestamp)::DATE AS last_purchase_date,

        COUNT(DISTINCT o.order_id) AS frequency,

        SUM(os.merchandise_revenue) AS monetary

    FROM staging.orders o

    INNER JOIN staging.customers c
        ON o.customer_id = c.customer_id

    INNER JOIN analytics.order_sales os
        ON o.order_id = os.order_id

    WHERE o.order_status = 'delivered'

    GROUP BY c.customer_unique_id
),

reference_date AS (
    SELECT
        MAX(order_purchase_timestamp)::DATE AS analysis_date

    FROM staging.orders

    WHERE order_status = 'delivered'
),

rfm_metrics AS (
    SELECT
        cr.customer_unique_id,

        rd.analysis_date,

        cr.last_purchase_date,

        rd.analysis_date - cr.last_purchase_date AS recency,

        cr.frequency,

        cr.monetary

    FROM customer_rfm cr

    CROSS JOIN reference_date rd
),

rfm_distributions AS (
    SELECT
        *,

        CUME_DIST() OVER (
            ORDER BY recency ASC
        ) AS recency_distribution,

        CUME_DIST() OVER (
            ORDER BY monetary DESC
        ) AS monetary_distribution

    FROM rfm_metrics
)

SELECT
    customer_unique_id,

    analysis_date,

    last_purchase_date,

    recency,

    frequency,

    ROUND(monetary, 2) AS monetary,

    GREATEST(
        1,
        LEAST(
            5,
            6 - CEIL(recency_distribution * 5)::INTEGER
        )
    ) AS recency_score,

    CASE
        WHEN frequency = 1 THEN 1
        WHEN frequency = 2 THEN 2
        WHEN frequency = 3 THEN 3
        WHEN frequency BETWEEN 4 AND 5 THEN 4
        ELSE 5
    END AS frequency_score,

    GREATEST(
        1,
        LEAST(
            5,
            6 - CEIL(monetary_distribution * 5)::INTEGER
        )
    ) AS monetary_score

FROM rfm_distributions;


-- ============================================================
-- 2. CUSTOMER SEGMENTATION
-- ============================================================

CREATE OR REPLACE VIEW analytics.customer_segments AS

SELECT
    *,

    CONCAT(
        recency_score,
        frequency_score,
        monetary_score
    ) AS rfm_score,

    CASE

        WHEN recency_score >= 4
         AND frequency_score >= 4
         AND monetary_score >= 4
        THEN 'Champions'

        WHEN recency_score >= 3
         AND frequency_score >= 4
        THEN 'Loyal Customers'

        WHEN recency_score >= 4
         AND frequency_score IN (2, 3)
        THEN 'Potential Loyalists'

        WHEN recency_score >= 4
         AND frequency_score = 1
        THEN 'Recent One-Time Customers'

        WHEN recency_score <= 2
         AND (
             frequency_score >= 2
             OR monetary_score >= 4
         )
        THEN 'At Risk'

        WHEN recency_score = 3
         AND (
             frequency_score >= 2
             OR monetary_score >= 4
         )
        THEN 'Needs Attention'

        WHEN recency_score <= 2
        THEN 'Hibernating'

        ELSE 'Promising Customers'

    END AS customer_segment

FROM analytics.customer_rfm;


-- ============================================================
-- 3. CUSTOMER SEGMENT PERFORMANCE
-- ============================================================

CREATE OR REPLACE VIEW analytics.customer_segment_summary AS

SELECT
    customer_segment,

    COUNT(*) AS total_customers,

    ROUND(
        COUNT(*)::NUMERIC /
        SUM(COUNT(*)) OVER () * 100,
        2
    ) AS customer_percentage,

    ROUND(
        SUM(monetary),
        2
    ) AS total_revenue,

    ROUND(
        SUM(monetary) /
        NULLIF(SUM(SUM(monetary)) OVER (), 0) * 100,
        2
    ) AS revenue_contribution_percentage,

    ROUND(
        AVG(monetary),
        2
    ) AS average_customer_revenue,

    ROUND(
        AVG(recency),
        2
    ) AS average_recency_days,

    ROUND(
        AVG(frequency),
        2
    ) AS average_frequency

FROM analytics.customer_segments

GROUP BY customer_segment;