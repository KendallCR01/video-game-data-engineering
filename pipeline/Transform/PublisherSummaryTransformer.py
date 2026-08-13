import pandas as pd

from pipeline.Transform.BaseTransformer import BaseTransformer


class PublisherSummaryTransformer(BaseTransformer):
    """
    Transformer especializado para el dataset publisher_summary.

    Responsabilidades:
    - Limpiar datos
    - Manejar valores nulos
    - Convertir tipos de datos
    - Estandarizar texto
    - Crear KPIs derivados

    Hereda transformaciones comunes desde BaseTransformer.
    """

    def transform(self, df):
        """
        Ejecuta el pipeline completo de transformación.

        Flujo:
        1. Transformaciones base
        2. Conversión de tipos
        3. Limpieza de texto
        4. Creación de KPIs

        Parameters
        ----------
        df : pandas.DataFrame

        Returns
        -------
        pandas.DataFrame
        """

        # Reutiliza transformaciones generales
        df = super().transform(df)

        # Transformaciones específicas
        df = self.convert_data_types(df)
        df = self.standardize_text(df)
        df = self.create_kpis(df)

        return df

    def handle_nulls(self, df):
        """
        Maneja valores nulos del dataset.

        Reglas:
        - Texto -> 'Unknown'
        - Numéricos -> 0

        Parameters
        ----------
        df : pandas.DataFrame

        Returns
        -------
        pandas.DataFrame
        """

        # Columnas categóricas
        text_columns = [
            'publisher',
            'publisher_tier',
            'publisher_region'
        ]

        for col in text_columns:

            if col in df.columns:
                df[col] = df[col].fillna('Unknown')

        # Columnas numéricas
        numeric_columns = [
            'titles',
            'total_sales_m',
            'avg_metacritic',
            'goty_wins',
            'avg_revenue_m',
            'pct_sequels'
        ]

        for col in numeric_columns:

            if col in df.columns:
                df[col] = df[col].fillna(0)

        return df

    def convert_data_types(self, df):
        """
        Convierte columnas a tipos correctos.

        Parameters
        ----------
        df : pandas.DataFrame

        Returns
        -------
        pandas.DataFrame
        """

        # Columnas enteras
        integer_columns = [
            'titles',
            'goty_wins'
        ]

        for col in integer_columns:

            if col in df.columns:

                df[col] = pd.to_numeric(
                    df[col],
                    errors='coerce'
                ).fillna(0).astype(int)

        # Columnas decimales
        float_columns = [
            'total_sales_m',
            'avg_metacritic',
            'avg_revenue_m',
            'pct_sequels'
        ]

        for col in float_columns:

            if col in df.columns:

                df[col] = pd.to_numeric(
                    df[col],
                    errors='coerce'
                ).fillna(0)

        return df

    def standardize_text(self, df):
        """
        Limpia y estandariza columnas de texto.

        Acciones:
        - elimina espacios
        - convierte a formato title case

        Parameters
        ----------
        df : pandas.DataFrame

        Returns
        -------
        pandas.DataFrame
        """

        text_columns = [
            'publisher',
            'publisher_tier',
            'publisher_region'
        ]

        for col in text_columns:

            if col in df.columns:

                df[col] = (
                    df[col]
                    .astype(str)
                    .str.strip()
                    .str.title()
                )

        return df

    def create_kpis(self, df):
        """
        Crea KPIs derivados para análisis.

        KPIs:
        - revenue_per_title
        - goty_win_rate

        Parameters
        ----------
        df : pandas.DataFrame

        Returns
        -------
        pandas.DataFrame
        """

        # KPI: revenue promedio por juego
        if (
            'avg_revenue_m' in df.columns and
            'titles' in df.columns
        ):

            df['revenue_per_title'] = (
                df['avg_revenue_m'] /
                df['titles'].replace(0, 1)
            )

        # KPI: tasa de GOTY wins
        if (
            'goty_wins' in df.columns and
            'titles' in df.columns
        ):

            df['goty_win_rate'] = (
                df['goty_wins'] /
                df['titles'].replace(0, 1)
            )

        return df