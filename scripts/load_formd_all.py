import os
import pandas as pd

BASE = "/Users/rajanirohith/Downloads/2025Q2_fd/data"

# --- Helper function to read CSV safely ---
def read_csv_safely(filename):
    path = os.path.join(BASE, filename)
    if not os.path.exists(path):
        print(f"⚠️ File not found: {filename}")
        return pd.DataFrame()
    df = pd.read_csv(path, dtype=str, low_memory=False)
    print(f"✅ Loaded {filename} — {len(df)} rows, {len(df.columns)} columns")
    return df

print("\n🚀 Starting Form D Loader")

# --- Load all Form D CSVs ---
files = {
    "submission": "FORMDSUBMISSION.csv",
    "issuers": "ISSUERS.csv",
    "offering": "OFFERING.csv",
    "recipients": "RECIPIENTS.csv",
    "relatedpersons": "RELATEDPERSONS.csv",
    "signatures": "SIGNATURES.csv"
}

dfs = {name: read_csv_safely(fname) for name, fname in files.items()}

# --- Normalize column names ---
for name, df in dfs.items():
    df.columns = [c.strip().lower() for c in df.columns]

# --- Join on a common identifier ---
# Form D files share accession_number or submission_id fields; adjust if your CSV headers differ.
submission_key = "accession_number" if "accession_number" in dfs["submission"].columns else "submission_id"

df_master = dfs["submission"]

for key in ["issuers", "offering", "recipients", "relatedpersons", "signatures"]:
    if submission_key in dfs[key].columns:
        df_master = pd.merge(df_master, dfs[key], on=submission_key, how="left")

# --- Save the combined cleaned dataset ---
out_path = os.path.join(BASE, "FormD_cleaned.csv")
df_master.to_csv(out_path, index=False)
print(f"\n💾 Saved combined dataset → {out_path}")
print(f"Rows: {len(df_master)}, Columns: {len(df_master.columns)}")

print("\n🎉 Form D staged data ready for PostgreSQL or AI use!")
