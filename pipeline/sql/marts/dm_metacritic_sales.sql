-- =====================================================
-- DATA MART: METACRITIC VS SALES
-- Pregunta de negocio:
-- ¿Las críticas de Metacritic se traducen en más ventas?
-- =====================================================

DROP TABLE IF EXISTS warehouse.dm_metacritic_sales;

SELECT
    dg.game_id,
    dg.title,

    COALESCE(dge.genre_name, 'Unknown') AS genre_name,

    fs.critic_review AS metacritic_score,
    fs.user_review AS user_score,

    fs.global_sales,
    fs.estimated_revenue,

    dg.is_sequel,
    dg.online_multi,
    dg.dlc_released,
    dg.microtransactions

INTO warehouse.dm_metacritic_sales

FROM warehouse.fact_game_sales AS fs

INNER JOIN warehouse.dim_game AS dg
    ON fs.game_key = dg.game_key

LEFT JOIN warehouse.dim_genre AS dge
    ON dg.genre_key = dge.genre_key

WHERE fs.critic_review IS NOT NULL
  AND fs.critic_review > 0
  AND fs.global_sales IS NOT NULL
  AND fs.global_sales > 0;