-- =====================================================
-- DATA MART: GENRE QUALITY VS SALES
-- Pregunta de negocio:
-- ¿Qué género ofrece la mejor relación entre calidad
-- (Metacritic y User Score) y ventas?
-- =====================================================

DROP TABLE IF EXISTS warehouse.dm_genre_quality_sales;

SELECT

    dg.genre_name,

    COUNT(*) AS total_games,

    ROUND(AVG(fs.critic_review),2) AS avg_metacritic,

    ROUND(AVG(fs.user_review),2) AS avg_user_score,

    ROUND(AVG(fs.global_sales),2) AS avg_global_sales_million,

    ROUND(SUM(fs.global_sales),2) AS total_global_sales_million,

    ROUND(AVG(fs.estimated_revenue),2) AS avg_revenue_million_usd,

    ROUND(SUM(fs.estimated_revenue),2) AS total_revenue_million_usd

INTO warehouse.dm_genre_quality_sales

FROM warehouse.fact_game_sales fs

INNER JOIN warehouse.dim_game g
    ON fs.game_key = g.game_key

INNER JOIN warehouse.dim_genre dg
    ON g.genre_key = dg.genre_key

GROUP BY

    dg.genre_name;