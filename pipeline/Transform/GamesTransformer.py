import pandas as pd

from pipeline.Transform.BaseTransformer import BaseTransformer


class GamesTransformer(BaseTransformer):
    """
    Transformer especializado para el dataset de videojuegos.

    Responsabilidades:
    - Limpiar datos
    - Manejar nulos
    - Convertir tipos de datos
    - Estandarizar texto
    - Crear KPIs derivados

    Hereda de BaseTransformer para reutilizar
    transformaciones generales.
    """

    def transform(self, df):
        """
        Ejecuta el pipeline completo de transformación.

        Flujo:
        1. Transformaciones base
        2. Conversión de tipos
        3. Estandarización de texto
        4. Creación de KPIs

        Parameters
        ----------
        df : pandas.DataFrame
            DataFrame original.

        Returns
        -------
        pandas.DataFrame
            DataFrame transformado.
        """

        # Ejecuta transformaciones generales
        # definidas en BaseTransformer
        df = super().transform(df)

        # Ejecuta transformaciones específicas
        df = self.convert_data_types(df)
        df = self.standardize_text(df)
        df = self.create_kpis(df)

        return df

    def handle_nulls(self, df):
        """
        Maneja valores nulos del dataset.

        Reglas:
        - Columnas de texto -> 'Unknown'
        - Columnas numéricas -> 0

        Parameters
        ----------
        df : pandas.DataFrame

        Returns
        -------
        pandas.DataFrame
        """

        # Columnas categóricas/texto
        text_columns = [
            'publisher',
            'developer',
            'genre',
            'platform',
            'platform_type',
            'platform_maker',
            'publisher_region',
            'publisher_tier',
            'esrb_rating'
        ]

        for col in text_columns:

            if col in df.columns:
                df[col] = df[col].fillna('Unknown')

        # Columnas numéricas
        numeric_columns = [
            'critic_review',
            'user_review',
            'global_sales',
            'estimated_revenue'
        ]

        for col in numeric_columns:

            if col in df.columns:
                df[col] = df[col].fillna(0)

        return df

    def convert_data_types(self, df):
        """
        Convierte columnas a tipos de datos correctos.

        - Enteros
        - Decimales (float)

        Parameters
        ----------
        df : pandas.DataFrame

        Returns
        -------
        pandas.DataFrame
        """

        # Columnas enteras
        integer_columns = [
            'year',
            'critic_review',
            'user_review',
            'is_sequel',
            'online_multi',
            'dlc_released',
            'microtransactions',
            'loot_boxes',
            'game_pass',
            'vr_support',
            'goty_nominated',
            'goty_won'
        ]

        for col in integer_columns:

            if col in df.columns:

                df[col] = pd.to_numeric(
                    df[col],
                    errors='coerce'
                ).fillna(0).astype(int)

        # Columnas decimales
        float_columns = [
            'global_sales',
            'na_sales_mil',
            'eu_sales_mil',
            'jp_sales_mil',
            'other_sales_mil',
            'estimated_revenue',
            'metacritic_user_score',
            'how_long_to_beat_hours',
            'launch_price'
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
        - convierte a string

        Parameters
        ----------
        df : pandas.DataFrame

        Returns
        -------
        pandas.DataFrame
        """

        text_columns = [
            'title',
            'publisher',
            'developer',
            'genre',
            'platform'
        ]

        for col in text_columns:

            if col in df.columns:

                df[col] = (
                    df[col]
                    .astype(str)
                    .str.strip()
                )

        return df

    def create_kpis(self, df):
        """
        Crea métricas derivadas (KPIs).

        KPIs:
        - sales_per_review
        - revenue_per_million_sales

        Parameters
        ----------
        df : pandas.DataFrame

        Returns
        -------
        pandas.DataFrame
        """

        # KPI: ventas por review
        if (
            'global_sales' in df.columns and
            'critic_review' in df.columns
        ):

            df['sales_per_review'] = (
                df['global_sales'] /
                df['critic_review'].replace(0, 1)
            )

        # KPI: revenue por millón de ventas
        if (
            'estimated_revenue' in df.columns and
            'global_sales' in df.columns
        ):

            df['revenue_per_million_sales'] = (
                df['estimated_revenue'] /
                df['global_sales'].replace(0, 1)
            )

        return df