-- =====================================================
-- DATA MART: REGIONAL SALES BY GENRE
-- Pregunta de negocio:
-- ¿Qué regiones dominan las ventas de ciertos géneros?
-- =====================================================

DROP TABLE IF EXISTS warehouse.dm_region_genre;

WITH genre_regional_sales AS (
    SELECT
        dge.genre_name,

        COUNT(*) AS total_games,

        SUM(fs.na_sales_mil) AS na_sales_million,
        SUM(fs.eu_sales_mil) AS eu_sales_million,
        SUM(fs.jp_sales_mil) AS jp_sales_million,
        SUM(fs.other_sales_mil) AS other_sales_million,

        SUM(fs.na_sales_mil)
        + SUM(fs.eu_sales_mil)
        + SUM(fs.jp_sales_mil)
        + SUM(fs.other_sales_mil) AS regional_sales_total,

        SUM(fs.global_sales) AS global_sales_million

    FROM warehouse.fact_game_sales fs

    INNER JOIN warehouse.dim_game dg
        ON fs.game_key = dg.game_key

    INNER JOIN warehouse.dim_genre dge
        ON dg.genre_key = dge.genre_key

    GROUP BY
        dge.genre_name
)

SELECT
    genre_name,
    total_games,

    ROUND(na_sales_million, 2) AS na_sales_million,
    ROUND(eu_sales_million, 2) AS eu_sales_million,
    ROUND(jp_sales_million, 2) AS jp_sales_million,
    ROUND(other_sales_million, 2) AS other_sales_million,
    ROUND(global_sales_million, 2) AS global_sales_million,

    ROUND(
        100.0 * na_sales_million
        / NULLIF(regional_sales_total, 0),
        2
    ) AS na_sales_percentage,

    ROUND(
        100.0 * eu_sales_million
        / NULLIF(regional_sales_total, 0),
        2
    ) AS eu_sales_percentage,

    ROUND(
        100.0 * jp_sales_million
        / NULLIF(regional_sales_total, 0),
        2
    ) AS jp_sales_percentage,

    ROUND(
        100.0 * other_sales_million
        / NULLIF(regional_sales_total, 0),
        2
    ) AS other_sales_percentage,

    CASE
        WHEN na_sales_million >= eu_sales_million
             AND na_sales_million >= jp_sales_million
             AND na_sales_million >= other_sales_million
            THEN 'North America'

        WHEN eu_sales_million >= na_sales_million
             AND eu_sales_million >= jp_sales_million
             AND eu_sales_million >= other_sales_million
            THEN 'Europe'

        WHEN jp_sales_million >= na_sales_million
             AND jp_sales_million >= eu_sales_million
             AND jp_sales_million >= other_sales_million
            THEN 'Japan'

        ELSE 'Other'
    END AS dominant_region

INTO warehouse.dm_region_genre

FROM genre_regional_sales;