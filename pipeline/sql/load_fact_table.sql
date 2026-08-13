-- =====================================================
-- LOAD FACT GAME SALES
-- =====================================================

SET NOCOUNT ON;

BEGIN TRY

    BEGIN TRANSACTION;

    -- Elimina la carga anterior antes de reconstruirla
    TRUNCATE TABLE warehouse.fact_game_sales;

    INSERT INTO warehouse.fact_game_sales (
        game_key,
        platform_key,
        publisher_key,
        date_key,

        global_sales,
        na_sales_mil,
        eu_sales_mil,
        jp_sales_mil,
        other_sales_mil,

        estimated_revenue,

        critic_review,
        user_review
    )
    SELECT
        dg.game_key,
        dp.platform_key,
        dpub.publisher_key,
        dd.date_key,

        g.global_sales_million,
        g.na_sales_million,
        g.eu_sales_million,
        g.jp_sales_million,
        g.other_sales_million,

        g.estimated_revenue_million_usd,

        g.metacritic_score,
        g.user_score

    FROM dbo.stg_games AS g

    INNER JOIN warehouse.dim_game AS dg
        ON LTRIM(RTRIM(g.game_id))
         = LTRIM(RTRIM(dg.game_id))

    INNER JOIN warehouse.dim_platform AS dp
        ON LTRIM(RTRIM(g.platform))
         = LTRIM(RTRIM(dp.platform_name))

    INNER JOIN warehouse.dim_publisher AS dpub
        ON LTRIM(RTRIM(g.publisher))
         = LTRIM(RTRIM(dpub.publisher_name))

    INNER JOIN warehouse.dim_date AS dd
        ON g.[year] = dd.release_year;

    COMMIT TRANSACTION;

END TRY

BEGIN CATCH

    IF @@TRANCOUNT > 0
        ROLLBACK TRANSACTION;

    THROW;

END CATCH;