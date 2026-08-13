-- =====================================================
-- DATA MART: PUBLISHER PERFORMANCE
-- Pregunta de negocio:
-- ¿Qué publishers generan más revenue por juego?
-- =====================================================

DROP TABLE IF EXISTS warehouse.dm_publisher_performance;

SELECT

    dp.publisher_name,
    dp.publisher_region,
    dp.publisher_tier,

    COUNT(*) AS total_games,

    ROUND(SUM(fs.estimated_revenue),2) AS total_revenue_million_usd,

    ROUND(AVG(fs.estimated_revenue),2) AS avg_revenue_per_game_million_usd,

    ROUND(SUM(fs.global_sales),2) AS total_global_sales_million,

    ROUND(AVG(fs.global_sales),2) AS avg_global_sales_per_game,

    ROUND(AVG(fs.critic_review),2) AS avg_metacritic,

    ROUND(AVG(fs.user_review),2) AS avg_user_score

INTO warehouse.dm_publisher_performance

FROM warehouse.fact_game_sales fs

INNER JOIN warehouse.dim_publisher dp
    ON fs.publisher_key = dp.publisher_key

GROUP BY

    dp.publisher_name,
    dp.publisher_region,
    dp.publisher_tier;