from pathlib import Path

import pandas as pd


PROJECT_ROOT = Path(__file__).resolve().parent.parent
RAW_DATA_DIR = PROJECT_ROOT / "data" / "raw"


def inspect_dataset(file_path):

    print("\n" + "=" * 90)
    print(f"DATASET: {file_path.name}")
    print("=" * 90)

    df = pd.read_csv(file_path, low_memory=False)

    print("\n1. DATASET DIMENSIONS")
    print(f"Rows: {df.shape[0]:,}")
    print(f"Columns: {df.shape[1]}")

    print("\n2. COLUMN INFORMATION")

    column_info = pd.DataFrame({
        "column": df.columns,
        "data_type": df.dtypes.astype(str).values,
        "missing_values": df.isnull().sum().values,
        "missing_percentage": (
            df.isnull().mean().values * 100
        ).round(2),
        "unique_values": df.nunique().values
    })

    print(column_info.to_string(index=False))

    print("\n3. SAMPLE RECORDS")

    print(df.head(3).to_string(index=False))

    print("\n4. EXACT DUPLICATE ROWS")

    print(df.duplicated().sum())


def main():

    csv_files = sorted(RAW_DATA_DIR.glob("*.csv"))

    for file_path in csv_files:
        inspect_dataset(file_path)


if __name__ == "__main__":
    main()