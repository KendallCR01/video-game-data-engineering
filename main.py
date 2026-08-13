from pathlib import Path

from pipeline.extract import read_file

from pipeline.Transform.GamesTransformer import GamesTransformer
from pipeline.Transform.GenreSummaryTransformer import GenreSummaryTransformer
from pipeline.Transform.PlatformSummaryTransformer import PlatformSummaryTransformer
from pipeline.Transform.PublisherSummaryTransformer import PublisherSummaryTransformer
from pipeline.Transform.YearlyTrendsTransformer import YearlyTrendsTransformer

from pipeline.load.connection import create_sql_server_engine
from pipeline.load.loader import load_to_sql
from pipeline.load.sql_executor import execute_sql_file


# =========================================================
# PROJECT PATHS
# =========================================================

RAW_DATA_DIR = Path("data/raw")
SQL_DIR = Path("pipeline/sql")
MARTS_DIR = SQL_DIR / "marts"


# =========================================================
# DATASETS CONFIGURATION
# =========================================================
# Cada elemento contiene:
# archivo fuente, tabla staging y transformer correspondiente.

DATASETS = [
    (
        "games.csv",
        "stg_games",
        GamesTransformer,
    ),
    (
        "genre_summary.csv",
        "stg_genre_summary",
        GenreSummaryTransformer,
    ),
    (
        "platform_summary.csv",
        "stg_platform_summary",
        PlatformSummaryTransformer,
    ),
    (
        "publisher_summary.csv",
        "stg_publisher_summary",
        PublisherSummaryTransformer,
    ),
    (
        "yearly_trends.csv",
        "stg_yearly_trends",
        YearlyTrendsTransformer,
    ),
]


# El orden es importante debido a las dependencias
# entre dimensiones, tabla de hechos y claves foráneas.

WAREHOUSE_SCRIPTS = [
    "create_schema.sql",
    "create_dimensions.sql",
    "create_fact_table.sql",
    "load_dimensions.sql",
    "load_fact_table.sql",
]


MART_SCRIPTS = [
    "dm_platform_profitability.sql",
    "dm_metacritic_sales.sql",
    "dm_publisher_performance.sql",
    "dm_genre_quality_sales.sql",
    "dm_feature_trends.sql",
    "dm_review_duration.sql",
    "dm_region_genre.sql",
    "dm_business_model.sql",
]


def process_dataset(
    engine,
    file_name,
    table_name,
    transformer_class,
):
    """
    Procesa un único dataset.

    Flujo:
    1. Extrae el archivo.
    2. Aplica su transformación.
    3. Carga el resultado en SQL Server staging.
    """

    file_path = RAW_DATA_DIR / file_name

    dataframe = read_file(file_path)

    transformer = transformer_class()

    transformed_dataframe = transformer.transform(
        dataframe
    )

    load_to_sql(
        df=transformed_dataframe,
        table_name=table_name,
        engine=engine,
    )


def load_staging_tables(engine):
    """
    Procesa y carga todos los datasets en las tablas staging.
    """

    for (
        file_name,
        table_name,
        transformer_class,
    ) in DATASETS:

        process_dataset(
            engine=engine,
            file_name=file_name,
            table_name=table_name,
            transformer_class=transformer_class,
        )

    print("All staging tables loaded successfully.")


def execute_scripts(
    engine,
    directory,
    script_names,
):
    """
    Ejecuta una lista de scripts SQL en el orden definido.
    """

    for script_name in script_names:

        script_path = directory / script_name

        execute_sql_file(
            engine,
            script_path,
        )


def build_data_warehouse(engine):
    """
    Crea y carga el Data Warehouse.

    Incluye:
    - Schema
    - Dimensiones
    - Tabla de hechos
    - Carga dimensional
    - Carga de hechos
    """

    execute_scripts(
        engine=engine,
        directory=SQL_DIR,
        script_names=WAREHOUSE_SCRIPTS,
    )

    print("Data warehouse loaded successfully.")


def build_data_marts(engine):
    """
    Construye los Data Marts destinados al análisis
    y consumo desde Power BI.
    """

    execute_scripts(
        engine=engine,
        directory=MARTS_DIR,
        script_names=MART_SCRIPTS,
    )

    print("All data marts created successfully.")


def main():
    """
    Orquesta el pipeline completo:

    Archivos CSV
        -> Transformaciones
        -> Staging
        -> Data Warehouse
        -> Data Marts
        -> Power BI
    """

    engine = create_sql_server_engine()

    try:
        load_staging_tables(engine)
        build_data_warehouse(engine)
        build_data_marts(engine)

        print("Pipeline executed successfully.")

    except Exception as error:
        print(f"Pipeline failed: {error}")
        raise

    finally:
        engine.dispose()


if __name__ == "__main__":
    main()