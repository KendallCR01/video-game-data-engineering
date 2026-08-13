

CREATE TABLE warehouse.fact_game_sales (

    fact_key INT IDENTITY(1,1) PRIMARY KEY,

    game_key INT,
    platform_key INT,
    publisher_key INT,
    date_key INT,

    global_sales FLOAT,
    na_sales_mil FLOAT,
    eu_sales_mil FLOAT,
    jp_sales_mil FLOAT,
    other_sales_mil FLOAT,

    estimated_revenue FLOAT,

    critic_review FLOAT,
    user_review FLOAT,

    FOREIGN KEY (game_key)
        REFERENCES warehouse.dim_game(game_key),

    FOREIGN KEY (platform_key)
        REFERENCES warehouse.dim_platform(platform_key),

    FOREIGN KEY (publisher_key)
        REFERENCES warehouse.dim_publisher(publisher_key),

    FOREIGN KEY (date_key)
        REFERENCES warehouse.dim_date(date_key)
);