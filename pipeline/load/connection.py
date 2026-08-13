from sqlalchemy import create_engine


def create_sql_server_engine():

    server = 'KENDALL'
    database = 'gaming_dw'

    connection_string = (
        f'mssql+pyodbc://@{server}/{database}'
        '?driver=ODBC+Driver+17+for+SQL+Server'
        '&trusted_connection=yes'
    )

    engine = create_engine(connection_string)

    return engine