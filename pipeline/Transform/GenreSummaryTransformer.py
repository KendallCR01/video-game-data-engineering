import pandas as pd

from pipeline.Transform.BaseTransformer import BaseTransformer


class GenreSummaryTransformer(BaseTransformer):
    """
    Transformer especializado para el dataset genre_summary.

    Responsabilidades:
    - Limpiar datos
    - Manejar nulos
    - Convertir tipos de datos
    - Estandarizar texto
    - Crear KPIs derivados

    Hereda de BaseTransformer para reutilizar
    transformaciones comunes.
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

        # Reutiliza transformaciones base
        df = super().transform(df)

        # Transformaciones específicas
        df = self.convert_data_types(df)
        df = self.standardize_text(df)
        df = self.create_kpis(df)

        return df

    def handle_nulls(self, df):
        """
        Maneja valores nulos.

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
            'genre'
        ]

        for col in text_columns:

            if col in df.columns:
                df[col] = df[col].fillna('Unknown')

        # Columnas numéricas
        numeric_columns = [
            'titles',
            'total_sales_m',
            'avg_sales_m',
            'avg_metacritic',
            'avg_user_score',
            'pct_goty_nom',
            'avg_htlb_main',
            'pct_online',
            'pct_dlc',
            'pct_microtrans'
        ]

        for col in numeric_columns:

            if col in df.columns:
                df[col] = df[col].fillna(0)

        return df

    def convert_data_types(self, df):
        """
        Convierte columnas al tipo correcto.

        Parameters
        ----------
        df : pandas.DataFrame

        Returns
        -------
        pandas.DataFrame
        """

        # Columnas enteras
        integer_columns = [
            'titles'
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
            'avg_sales_m',
            'avg_metacritic',
            'avg_user_score',
            'pct_goty_nom',
            'avg_htlb_main',
            'pct_online',
            'pct_dlc',
            'pct_microtrans'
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
        Limpia columnas de texto.

        Parameters
        ----------
        df : pandas.DataFrame

        Returns
        -------
        pandas.DataFrame
        """

        text_columns = [
            'genre'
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
        - sales_per_title
        - goty_rate_percentage

        Parameters
        ----------
        df : pandas.DataFrame

        Returns
        -------
        pandas.DataFrame
        """

        # KPI: ventas promedio por título
        if (
            'total_sales_m' in df.columns and
            'titles' in df.columns
        ):

            df['sales_per_title'] = (
                df['total_sales_m'] /
                df['titles'].replace(0, 1)
            )

        # KPI: porcentaje GOTY en %
        if 'pct_goty_nom' in df.columns:

            df['goty_nom_percentage'] = (
                df['pct_goty_nom'] * 100
            )

        return df