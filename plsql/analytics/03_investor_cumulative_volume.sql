-- 03_investor_cumulative_volume.sql (Schema: SIFA_ADMIN / GRP_20251SEN191_SIFA_MKT_DB)
SELECT
    i.investor_id,
    i.full_name,
    t.trade_id,
    t.executed_at,
    t.total_amount,
    SUM(t.total_amount) OVER (
        PARTITION BY i.investor_id
        ORDER BY t.executed_at, t.trade_id
        ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW
    ) AS cumulative_volume
FROM transactions t
JOIN orders o
       ON o.order_id = t.order_id
JOIN investors i
       ON i.investor_id = o.investor_id
ORDER BY i.investor_id, t.executed_at, t.trade_id;
