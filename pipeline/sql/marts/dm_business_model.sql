-- =====================================================
-- DATA MART: BUSINESS MODEL PERFORMANCE
-- Pregunta de negocio:
-- ¿Qué genera más revenue:
-- 1. Juegos gratuitos con microtransacciones
-- 2. Juegos de pago sin microtransacciones?
--
-- Nota:
-- Se compara revenue estimado, no beneficio neto,
-- porque no tenemos costos de desarrollo ni marketing.
-- =====================================================

DROP TABLE IF EXISTS warehouse.dm_business_model;

;WITH game_business_model AS (

    SELECT

        dg.game_id,
        dg.title,

        price.launch_price_usd,

        dg.microtransactions,

        fs.global_sales,
        fs.estimated_revenue,
        fs.critic_review,
        fs.user_review,

        CASE

            WHEN price.launch_price_usd = 0
                 AND dg.microtransactions = 1
                THEN 'Free with Microtransactions'

            WHEN price.launch_price_usd > 0
                 AND dg.microtransactions = 0
                THEN 'Paid without Microtransactions'

        END AS business_model

    FROM warehouse.fact_game_sales fs

    INNER JOIN warehouse.dim_game dg
        ON fs.game_key = dg.game_key

    INNER JOIN dbo.stg_games sg
        ON dg.game_id = sg.game_id

    CROSS APPLY (

        SELECT TRY_CONVERT(
            DECIMAL(10, 2),
            REPLACE(
                CONVERT(VARCHAR(50), sg.launch_price_usd),
                ',',
                '.'
            )
        ) AS launch_price_usd

    ) price

    WHERE

        price.launch_price_usd IS NOT NULL

        AND (

            (
                price.launch_price_usd = 0
                AND dg.microtransactions = 1
            )

            OR

            (
                price.launch_price_usd > 0
                AND dg.microtransactions = 0
            )

        )
)

SELECT

    business_model,

    COUNT(*) AS total_games,

    ROUND(
        AVG(launch_price_usd),
        2
    ) AS avg_launch_price_usd,

    ROUND(
        SUM(global_sales),
        2
    ) AS total_global_sales_million,

    ROUND(
        AVG(global_sales),
        2
    ) AS avg_global_sales_per_game_million,

    ROUND(
        SUM(estimated_revenue),
        2
    ) AS total_estimated_revenue_million_usd,

    ROUND(
        AVG(estimated_revenue),
        2
    ) AS avg_revenue_per_game_million_usd,

    ROUND(
        AVG(critic_review),
        2
    ) AS avg_metacritic_score,

    ROUND(
        AVG(user_review),
        2
    ) AS avg_user_score

INTO warehouse.dm_business_model

FROM game_business_model

WHERE business_model IS NOT NULL

GROUP BY business_model;