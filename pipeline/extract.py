from pathlib import Path
import pandas as pd


def read_file(file_path):

    file = Path(file_path)

    if file.suffix == '.csv':
        return pd.read_csv(file, sep=';')

    elif file.suffix in ['.xlsx', '.xls']:
        return pd.read_excel(file)

    elif file.suffix == '.json':
        return pd.read_json(file)

    else:
        raise ValueError(f'Unsupported file type: {file.suffix}')