-- =====================================================
-- LOAD DIMENSIONS
-- Data Warehouse: Gaming
-- =====================================================

SET NOCOUNT ON;

BEGIN TRY

    BEGIN TRANSACTION;

    -- =========================================
    -- LOAD DIM PLATFORM
    -- =========================================

    INSERT INTO warehouse.dim_platform (
        platform_name,
        platform_type,
        platform_maker
    )
    SELECT DISTINCT
        LTRIM(RTRIM(sp.platform)) AS platform_name,
        sp.platform_type,
        sp.platform_maker
    FROM dbo.stg_platform_summary AS sp
    WHERE sp.platform IS NOT NULL
      AND LTRIM(RTRIM(sp.platform)) <> ''
      AND NOT EXISTS (
          SELECT 1
          FROM warehouse.dim_platform AS dp
          WHERE LTRIM(RTRIM(dp.platform_name))
              = LTRIM(RTRIM(sp.platform))
      );


    -- =========================================
    -- LOAD DIM PUBLISHER
    -- =========================================

    INSERT INTO warehouse.dim_publisher (
        publisher_name,
        publisher_tier,
        publisher_region
    )
    SELECT DISTINCT
        LTRIM(RTRIM(sp.publisher)) AS publisher_name,
        sp.publisher_tier,
        sp.publisher_region
    FROM dbo.stg_publisher_summary AS sp
    WHERE sp.publisher IS NOT NULL
      AND LTRIM(RTRIM(sp.publisher)) <> ''
      AND NOT EXISTS (
          SELECT 1
          FROM warehouse.dim_publisher AS dp
          WHERE LTRIM(RTRIM(dp.publisher_name))
              = LTRIM(RTRIM(sp.publisher))
      );


    -- =========================================
    -- LOAD DIM GENRE
    -- =========================================

    INSERT INTO warehouse.dim_genre (
        genre_name
    )
    SELECT DISTINCT
        LTRIM(RTRIM(sg.genre)) AS genre_name
    FROM dbo.stg_genre_summary AS sg
    WHERE sg.genre IS NOT NULL
      AND LTRIM(RTRIM(sg.genre)) <> ''
      AND NOT EXISTS (
          SELECT 1
          FROM warehouse.dim_genre AS dg
          WHERE LTRIM(RTRIM(dg.genre_name))
              = LTRIM(RTRIM(sg.genre))
      );


    -- =========================================
    -- LOAD DIM DATE
    -- =========================================

    INSERT INTO warehouse.dim_date (
        release_year
    )
    SELECT DISTINCT
        sy.[year]
    FROM dbo.stg_yearly_trends AS sy
    WHERE sy.[year] IS NOT NULL
      AND NOT EXISTS (
          SELECT 1
          FROM warehouse.dim_date AS dd
          WHERE dd.release_year = sy.[year]
      );


    -- =========================================
    -- LOAD DIM GAME
    -- =========================================

    ;WITH RankedGames AS (
        SELECT
            sg.game_id,
            sg.title,
            sg.genre,
            sg.is_sequel,
            sg.online_multiplayer,
            sg.dlc_released,
            sg.microtransactions,

            ROW_NUMBER() OVER (
                PARTITION BY sg.game_id
                ORDER BY
                    CASE
                        WHEN sg.title IS NULL THEN 1
                        ELSE 0
                    END,
                    sg.title
            ) AS row_number

        FROM dbo.stg_games AS sg

        WHERE sg.game_id IS NOT NULL
          AND LTRIM(RTRIM(sg.game_id)) <> ''
    ),

    GenreLookup AS (
        SELECT
            genre_name,
            MIN(genre_key) AS genre_key
        FROM warehouse.dim_genre
        GROUP BY genre_name
    )

    INSERT INTO warehouse.dim_game (
        game_id,
        title,
        genre_key,
        is_sequel,
        online_multi,
        dlc_released,
        microtransactions
    )
    SELECT
        LTRIM(RTRIM(rg.game_id)) AS game_id,
        rg.title,
        gl.genre_key,
        rg.is_sequel,
        rg.online_multiplayer,
        rg.dlc_released,
        rg.microtransactions

    FROM RankedGames AS rg

    LEFT JOIN GenreLookup AS gl
        ON LTRIM(RTRIM(rg.genre))
         = LTRIM(RTRIM(gl.genre_name))

    WHERE rg.row_number = 1

      AND NOT EXISTS (
          SELECT 1
          FROM warehouse.dim_game AS dg
          WHERE LTRIM(RTRIM(dg.game_id))
              = LTRIM(RTRIM(rg.game_id))
      );


    COMMIT TRANSACTION;

END TRY

BEGIN CATCH

    IF @@TRANCOUNT > 0
        ROLLBACK TRANSACTION;

    THROW;

END CATCH;