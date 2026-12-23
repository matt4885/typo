-- SQL syntax showcase: CTEs, window functions, aggregations, and filtering
WITH daily_revenue AS (
    SELECT
        DATE_TRUNC('day', o.created_at) AS order_day,
        c.plan_tier,
        COUNT(DISTINCT o.order_id) AS order_count,
        SUM(o.amount_cents) / 100.0 AS gross_usd
    FROM orders AS o
    INNER JOIN customers AS c
        ON c.customer_id = o.customer_id
    WHERE o.status IN ('paid', 'settled')
      AND o.created_at >= CURRENT_DATE - INTERVAL '30 days'
      AND c.is_internal = FALSE
    GROUP BY 1, 2
),
ranked_tiers AS (
    SELECT
        order_day,
        plan_tier,
        order_count,
        gross_usd,
        AVG(gross_usd) OVER (
            PARTITION BY plan_tier
            ORDER BY order_day
            ROWS BETWEEN 6 PRECEDING AND CURRENT ROW
        ) AS rolling_7d_avg_usd,
        DENSE_RANK() OVER (
            PARTITION BY order_day
            ORDER BY gross_usd DESC
        ) AS daily_rank
    FROM daily_revenue
)
SELECT
    order_day,
    plan_tier,
    order_count,
    ROUND(gross_usd, 2) AS gross_usd,
    ROUND(rolling_7d_avg_usd, 2) AS rolling_7d_avg_usd
FROM ranked_tiers
WHERE daily_rank <= 3
ORDER BY order_day DESC, gross_usd DESC
LIMIT 50;
