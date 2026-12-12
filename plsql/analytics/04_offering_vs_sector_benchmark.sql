-- 04_offering_vs_sector_benchmark.sql (Schema: SIFA_ADMIN / GRP_20251SEN191_SIFA_MKT_DB)
SELECT
    company_id,
    ticker_symbol,
    company_name,
    sector,
    share_price,
    ROUND(AVG(share_price) OVER (PARTITION BY sector), 2) AS sector_avg_price,
    ROUND(share_price - AVG(share_price) OVER (PARTITION BY sector), 2) AS diff_from_sector_avg
FROM companies
ORDER BY sector, share_price DESC;
