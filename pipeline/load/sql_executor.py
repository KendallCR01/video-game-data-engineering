from pathlib import Path

from sqlalchemy import text


def execute_sql_file(
    engine,
    file_path
):
    """
    Ejecuta un archivo SQL completo.

    Parameters
    ----------
    engine :
        SQLAlchemy engine

    file_path : str
        Ruta del archivo .sql
    """

    file = Path(file_path)

    with open(file, 'r') as sql_file:

        sql_script = sql_file.read()

    with engine.connect() as connection:

        connection.execute(
            text(sql_script)
        )

        connection.commit()

    print(
        f'{file.name} executed successfully.'
    )