import glob
import os
import pandas as pd

files = sorted(glob.glob("data/raw/*.csv"))

for path in files:
    df = pd.read_csv(path)
    print(f"\n=== {os.path.basename(path)} ===")
    print(f"Rows: {len(df):,} | Columns: {len(df.columns)}")
    summary = pd.DataFrame({
        "dtype": df.dtypes,
        "null_pct": (df.isna().mean() * 100).round(2)
    })
    print(summary.to_string())
