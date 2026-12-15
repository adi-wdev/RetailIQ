CREATE OR REPLACE VIEW analytics.monthly_sales_kpis AS

WITH monthly_summary AS (
    SELECT
        DATE_TRUNC(
            'month',
            order_purchase_timestamp
        )::DATE AS sales_month,

        COUNT(*) FILTER (
            WHERE order_status = 'delivered'
        ) AS delivered_orders,

        ROUND(
            SUM(merchandise_revenue) FILTER (
                WHERE order_status = 'delivered'
            ),
            2
        ) AS delivered_merchandise_revenue

    FROM analytics.order_sales

    WHERE order_purchase_timestamp >= '2017-01-01'
      AND order_purchase_timestamp < '2018-09-01'

    GROUP BY DATE_TRUNC(
        'month',
        order_purchase_timestamp
    )
),

monthly_growth AS (
    SELECT
        sales_month,
        delivered_orders,
        delivered_merchandise_revenue,

        LAG(delivered_merchandise_revenue) OVER (
            ORDER BY sales_month
        ) AS previous_month_revenue

    FROM monthly_summary
)

SELECT
    sales_month,
    delivered_orders,
    delivered_merchandise_revenue,

    ROUND(
        delivered_merchandise_revenue
        / NULLIF(delivered_orders, 0),
        2
    ) AS average_order_value,

    previous_month_revenue,

    ROUND(
        (
            (
                delivered_merchandise_revenue
                - previous_month_revenue
            ) / NULLIF(previous_month_revenue, 0)
        ) * 100,
        2
    ) AS revenue_growth_percentage

FROM monthly_growth;