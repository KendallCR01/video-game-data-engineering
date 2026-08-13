def load_to_sql(
    df,
    table_name,
    engine,
    schema='dbo',
    if_exists='replace'
):
    """
    Carga un DataFrame hacia SQL Server.

    Parameters
    ----------
    df : pandas.DataFrame

    table_name : str
        Nombre de la tabla destino.

    engine :
        SQLAlchemy engine.

    schema : str
        Schema SQL Server.

    if_exists : str
        replace | append | fail
    """

    df.to_sql(
        name=table_name,
        con=engine,
        schema=schema,
        if_exists=if_exists,
        index=False
    )

    print(
        f'Table {table_name} loaded successfully.'
    )