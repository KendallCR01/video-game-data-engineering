import pandas as pd

from pipeline.Transform.BaseTransformer import BaseTransformer


class YearlyTrendsTransformer(BaseTransformer):
    """
    Transformer especializado para el dataset yearly_trends.

    Responsabilidades:
    - Limpiar datos
    - Manejar valores nulos
    - Convertir tipos de datos
    - Estandarizar información
    - Crear KPIs derivados

    Hereda transformaciones comunes desde BaseTransformer.
    """

    def transform(self, df):
        """
        Ejecuta el pipeline completo de transformación.

        Flujo:
        1. Transformaciones base
        2. Conversión de tipos
        3. Estandarización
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
        df = self.create_kpis(df)

        return df

    def handle_nulls(self, df):
        """
        Maneja valores nulos del dataset.

        Reglas:
        - Numéricos -> 0

        Parameters
        ----------
        df : pandas.DataFrame

        Returns
        -------
        pandas.DataFrame
        """

        numeric_columns = [
            'year',
            'titles_released',
            'total_sales_m',
            'avg_metacritic',
            'avg_user_score',
            'pct_online',
            'pct_microtrans',
            'pct_dlc',
            'avg_launch_price',
            'goty_games',
            'avg_htlb'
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
            'year',
            'titles_released',
            'goty_games'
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
            'avg_user_score',
            'pct_online',
            'pct_microtrans',
            'pct_dlc',
            'avg_launch_price',
            'avg_htlb'
        ]

        for col in float_columns:

            if col in df.columns:

                df[col] = pd.to_numeric(
                    df[col],
                    errors='coerce'
                ).fillna(0)

        return df

    def create_kpis(self, df):
        """
        Crea KPIs derivados para análisis temporal.

        KPIs:
        - sales_per_game
        - goty_rate
        - online_dlc_ratio

        Parameters
        ----------
        df : pandas.DataFrame

        Returns
        -------
        pandas.DataFrame
        """

        # KPI: ventas promedio por juego
        if (
            'total_sales_m' in df.columns and
            'titles_released' in df.columns
        ):

            df['sales_per_game'] = (
                df['total_sales_m'] /
                df['titles_released'].replace(0, 1)
            )

        # KPI: porcentaje de juegos GOTY
        if (
            'goty_games' in df.columns and
            'titles_released' in df.columns
        ):

            df['goty_rate'] = (
                df['goty_games'] /
                df['titles_released'].replace(0, 1)
            )

        # KPI: ratio online vs DLC
        if (
            'pct_online' in df.columns and
            'pct_dlc' in df.columns
        ):

            df['online_dlc_ratio'] = (
                df['pct_online'] /
                df['pct_dlc'].replace(0, 1)
            )

        return df