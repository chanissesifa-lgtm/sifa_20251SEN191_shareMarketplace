-- 02_period_over_period_growth.sql (Schema: SIFA_ADMIN / GRP_20251SEN191_SIFA_MKT_DB)
WITH daily_volume AS (
    SELECT
        TRUNC(executed_at) AS trade_day,
        SUM(total_amount) AS daily_total
    FROM transactions
    GROUP BY TRUNC(executed_at)
)
SELECT
    trade_day,
    daily_total,
    LAG(daily_total) OVER (ORDER BY trade_day) AS prev_day_total,
    daily_total - NVL(LAG(daily_total) OVER (ORDER BY trade_day), 0) AS net_change,
    CASE
        WHEN NVL(LAG(daily_total) OVER (ORDER BY trade_day), 0) = 0 THEN NULL
        ELSE ROUND(
            ((daily_total - LAG(daily_total) OVER (ORDER BY trade_day))
             / LAG(daily_total) OVER (ORDER BY trade_day)) * 100,
            2
        )
    END AS pct_growth
FROM daily_volume
ORDER BY trade_day;
