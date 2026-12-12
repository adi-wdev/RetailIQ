from pathlib import Path

import pandas as pd


# --------------------------------------------------
# PROJECT PATHS
# --------------------------------------------------

PROJECT_ROOT = Path(__file__).resolve().parent.parent

RAW_DATA_DIR = PROJECT_ROOT / "data" / "raw"
REPORT_DIR = PROJECT_ROOT / "reports"

REPORT_DIR.mkdir(parents=True, exist_ok=True)


# --------------------------------------------------
# DATA PROFILING
# --------------------------------------------------

def profile_dataset(file_path):

    print(f"\nInspecting: {file_path.name}")

    df = pd.read_csv(file_path, low_memory=False)

    row_count, column_count = df.shape

    missing_values = df.isnull().sum()

    total_missing = int(missing_values.sum())

    duplicate_rows = int(df.duplicated().sum())

    memory_usage = (
        df.memory_usage(deep=True).sum() / (1024 ** 2)
    )

    print(f"Rows: {row_count:,}")
    print(f"Columns: {column_count}")
    print(f"Missing values: {total_missing:,}")
    print(f"Duplicate rows: {duplicate_rows:,}")
    print(f"Memory usage: {memory_usage:.2f} MB")

    # Dataset-level summary

    dataset_summary = {
        "dataset": file_path.name,
        "rows": row_count,
        "columns": column_count,
        "total_missing_values": total_missing,
        "duplicate_rows": duplicate_rows,
        "memory_usage_mb": round(memory_usage, 2)
    }

    # Column-level summary

    column_summary = []

    for column in df.columns:

        column_summary.append({
            "dataset": file_path.name,
            "column": column,
            "data_type": str(df[column].dtype),
            "missing_values": int(df[column].isnull().sum()),
            "unique_values": int(df[column].nunique(dropna=True))
        })

    return dataset_summary, column_summary


# --------------------------------------------------
# MAIN EXECUTION
# --------------------------------------------------

def main():

    csv_files = sorted(RAW_DATA_DIR.glob("*.csv"))

    if not csv_files:
        raise FileNotFoundError(
            f"No CSV files found in {RAW_DATA_DIR}"
        )

    dataset_summaries = []

    column_summaries = []

    print("=" * 60)
    print("RETAILIQ - INITIAL DATA QUALITY ASSESSMENT")
    print("=" * 60)

    for file_path in csv_files:

        dataset_summary, column_summary = profile_dataset(
            file_path
        )

        dataset_summaries.append(dataset_summary)

        column_summaries.extend(column_summary)

    # Save reports

    dataset_report = pd.DataFrame(dataset_summaries)

    column_report = pd.DataFrame(column_summaries)

    dataset_report.to_csv(
        REPORT_DIR / "data_inventory.csv",
        index=False
    )

    column_report.to_csv(
        REPORT_DIR / "column_profile.csv",
        index=False
    )

    print("\n" + "=" * 60)
    print("DATA PROFILING COMPLETED")
    print("=" * 60)

    print("\nDataset inventory:")

    print(dataset_report.to_string(index=False))

    print("\nReports saved successfully:")
    print("reports/data_inventory.csv")
    print("reports/column_profile.csv")


if __name__ == "__main__":
    main()