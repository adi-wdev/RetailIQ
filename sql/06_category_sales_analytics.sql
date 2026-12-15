CREATE OR REPLACE VIEW analytics.category_sales AS

WITH category_summary AS (
    SELECT
        COALESCE(
            ct.product_category_name_english,
            'Unknown / Untranslated'
        ) AS product_category,

        COUNT(*) AS total_items,

        COUNT(DISTINCT o.order_id) AS delivered_orders,

        ROUND(SUM(oi.price), 2) AS merchandise_revenue,

        ROUND(AVG(oi.price), 2) AS average_item_price,

        ROUND(SUM(oi.freight_value), 2) AS total_freight

    FROM staging.orders o

    INNER JOIN staging.order_items oi
        ON o.order_id = oi.order_id

    LEFT JOIN staging.products p
        ON oi.product_id = p.product_id

    LEFT JOIN staging.category_translation ct
        ON p.product_category_name = ct.product_category_name

    WHERE o.order_status = 'delivered'

    GROUP BY
        COALESCE(
            ct.product_category_name_english,
            'Unknown / Untranslated'
        )
),

category_metrics AS (
    SELECT
        *,

        SUM(merchandise_revenue) OVER () AS total_revenue,

        SUM(merchandise_revenue) OVER (
            ORDER BY merchandise_revenue DESC
            ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW
        ) AS cumulative_revenue

    FROM category_summary
)

SELECT
    product_category,

    total_items,

    delivered_orders,

    merchandise_revenue,

    average_item_price,

    total_freight,

    ROUND(
        merchandise_revenue / NULLIF(total_revenue, 0) * 100,
        2
    ) AS revenue_contribution_percentage,

    ROUND(
        cumulative_revenue / NULLIF(total_revenue, 0) * 100,
        2
    ) AS cumulative_contribution_percentage,

    RANK() OVER (
        ORDER BY merchandise_revenue DESC
    ) AS revenue_rank

FROM category_metrics;