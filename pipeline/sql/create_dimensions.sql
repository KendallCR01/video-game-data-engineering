-- =========================================
-- DROP TABLES IN CORRECT ORDER
-- =========================================

DROP TABLE IF EXISTS warehouse.fact_game_sales;

DROP TABLE IF EXISTS warehouse.dim_game;

DROP TABLE IF EXISTS warehouse.dim_platform;
DROP TABLE IF EXISTS warehouse.dim_publisher;
DROP TABLE IF EXISTS warehouse.dim_genre;
DROP TABLE IF EXISTS warehouse.dim_date;

-- =========================================
-- DIM PLATFORM
-- =========================================

CREATE TABLE warehouse.dim_platform (

    platform_key INT IDENTITY(1,1) PRIMARY KEY,

    platform_name VARCHAR(100),
    platform_type VARCHAR(50),
    platform_maker VARCHAR(100)
);


-- =========================================
-- DIM PUBLISHER
-- =========================================

CREATE TABLE warehouse.dim_publisher (

    publisher_key INT IDENTITY(1,1) PRIMARY KEY,

    publisher_name VARCHAR(255),
    publisher_tier VARCHAR(50),
    publisher_region VARCHAR(50)
);


-- =========================================
-- DIM GENRE
-- =========================================

CREATE TABLE warehouse.dim_genre (

    genre_key INT IDENTITY(1,1) PRIMARY KEY,

    genre_name VARCHAR(100)
);


-- =========================================
-- DIM DATE
-- =========================================

CREATE TABLE warehouse.dim_date (

    date_key INT IDENTITY(1,1) PRIMARY KEY,

    release_year INT
);


-- =========================================
-- DIM GAME
-- =========================================

CREATE TABLE warehouse.dim_game (

    game_key INT IDENTITY(1,1) PRIMARY KEY,

    game_id VARCHAR(100),
    title VARCHAR(255),

    genre_key INT,

    is_sequel BIT,
    online_multi BIT,
    dlc_released BIT,
    microtransactions BIT,

    FOREIGN KEY (genre_key)
        REFERENCES warehouse.dim_genre(genre_key)
);