import pandas as pd
from abc import ABC, abstractmethod


class BaseTransformer(ABC):

    def transform(self, df):

        df = self.clean_column_names(df)
        df = self.remove_duplicates(df)
        df = self.handle_nulls(df)

        return df

    def clean_column_names(self, df):

        df.columns = (
            df.columns
            .str.strip()
            .str.lower()
            .str.replace(' ', '_')
        )

        return df

    def remove_duplicates(self, df):

        return df.drop_duplicates()

    @abstractmethod
    def handle_nulls(self, df):
        pass