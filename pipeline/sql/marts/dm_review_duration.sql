-- =====================================================
-- DATA MART: REVIEW VS GAME DURATION
-- Pregunta de negocio:
-- ¿Existe relación entre la duración de un videojuego
-- y sus calificaciones de crítica y usuarios?
-- =====================================================

DROP TABLE IF EXISTS warehouse.dm_review_duration;

SELECT

    dg.game_id,
    dg.title,

    dge.genre_name,
    dp.platform_name,
    dd.release_year,

    sg.how_long_to_beat_main_hrs
        AS main_story_hours,

    sg.how_long_to_beat_completionist_hrs
        AS completionist_hours,

    sg.how_long_to_beat_completionist_hrs
        - sg.how_long_to_beat_main_hrs
        AS additional_completion_hours,

    CASE
        WHEN sg.how_long_to_beat_main_hrs < 10
            THEN 'Short'

        WHEN sg.how_long_to_beat_main_hrs < 30
            THEN 'Medium'

        WHEN sg.how_long_to_beat_main_hrs < 60
            THEN 'Long'

        ELSE 'Very Long'
    END AS duration_category,

    fs.critic_review AS metacritic_score,
    fs.user_review AS user_score,

    fs.global_sales AS global_sales_million,
    fs.estimated_revenue AS estimated_revenue_million_usd

INTO warehouse.dm_review_duration

FROM warehouse.fact_game_sales fs

INNER JOIN warehouse.dim_game dg
    ON fs.game_key = dg.game_key

INNER JOIN warehouse.dim_genre dge
    ON dg.genre_key = dge.genre_key

INNER JOIN warehouse.dim_platform dp
    ON fs.platform_key = dp.platform_key

INNER JOIN warehouse.dim_date dd
    ON fs.date_key = dd.date_key

INNER JOIN dbo.stg_games sg
    ON dg.game_id = sg.game_id

WHERE
    sg.how_long_to_beat_main_hrs IS NOT NULL
    AND sg.how_long_to_beat_main_hrs > 0;