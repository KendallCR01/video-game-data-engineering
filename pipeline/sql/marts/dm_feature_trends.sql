-- =====================================================
-- DATA MART: FEATURE TRENDS
-- Pregunta de negocio:
-- ¿Cómo han evolucionado DLCs, Microtransacciones
-- y Multiplayer Online a través del tiempo?
-- =====================================================

DROP TABLE IF EXISTS warehouse.dm_feature_trends;

SELECT

    dd.release_year,

    COUNT(*) AS total_games,

    SUM(CASE WHEN dg.dlc_released = 1 THEN 1 ELSE 0 END) AS games_with_dlc,

    SUM(CASE WHEN dg.microtransactions = 1 THEN 1 ELSE 0 END) AS games_with_microtransactions,

    SUM(CASE WHEN dg.online_multi = 1 THEN 1 ELSE 0 END) AS games_with_online_multiplayer,

    ROUND(
        100.0 * SUM(CASE WHEN dg.dlc_released = 1 THEN 1 ELSE 0 END)
        / COUNT(*),
        2
    ) AS pct_dlc,

    ROUND(
        100.0 * SUM(CASE WHEN dg.microtransactions = 1 THEN 1 ELSE 0 END)
        / COUNT(*),
        2
    ) AS pct_microtransactions,

    ROUND(
        100.0 * SUM(CASE WHEN dg.online_multi = 1 THEN 1 ELSE 0 END)
        / COUNT(*),
        2
    ) AS pct_online_multiplayer

INTO warehouse.dm_feature_trends

FROM warehouse.fact_game_sales fs

INNER JOIN warehouse.dim_game dg
    ON fs.game_key = dg.game_key

INNER JOIN warehouse.dim_date dd
    ON fs.date_key = dd.date_key

GROUP BY

    dd.release_year;