-- 01_sector_ranking.sql (Schema: SIFA_ADMIN / GRP_20251SEN191_SIFA_MKT_DB)
SELECT
    sector,
    company_name,
    ticker_symbol,
    share_price,
    total_shares,
    (share_price * total_shares) AS market_cap,
    DENSE_RANK() OVER (
        PARTITION BY sector
        ORDER BY (share_price * total_shares) DESC
    ) AS sector_rank
FROM companies
ORDER BY sector, sector_rank;
