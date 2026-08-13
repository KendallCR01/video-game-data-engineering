-- =====================================================
-- DATA MART: PLATFORM PROFITABILITY
-- Pregunta de negocio:
-- ¿En qué plataformas es más rentable publicar juegos?
-- =====================================================

DROP TABLE IF EXISTS warehouse.dm_platform_profitability;

SELECT

    dp.platform_name,
    dp.platform_type,
    dp.platform_maker,

    COUNT(*) AS total_games,

    ROUND(AVG(fs.global_sales),2) AS avg_global_sales_million,

    ROUND(SUM(fs.global_sales),2) AS total_global_sales_million,

    ROUND(AVG(fs.estimated_revenue),2) AS avg_revenue_million_usd,

    ROUND(SUM(fs.estimated_revenue),2) AS total_revenue_million_usd,

    ROUND(AVG(fs.critic_review),2) AS avg_metacritic_score,

    ROUND(AVG(fs.user_review),2) AS avg_user_score

INTO warehouse.dm_platform_profitability

FROM warehouse.fact_game_sales fs

INNER JOIN warehouse.dim_platform dp
    ON fs.platform_key = dp.platform_key

GROUP BY

    dp.platform_name,
    dp.platform_type,
    dp.platform_maker;