import pandas as pd
import os

BASE = "/Users/rajanirohith/Downloads/2025Q2_fd/data"

files = {
    "submission": "FORMDSUBMISSION.csv",
    "issuers": "ISSUERS.csv",
    "offering": "OFFERING.csv",
    "recipients": "RECIPIENTS.csv",
    "related": "RELATEDPERSONS.csv",
    "signatures": "SIGNATURES.csv"
}

dfs = {}
for name, fname in files.items():
    path = os.path.join(BASE, fname)
    if os.path.exists(path):
        df = pd.read_csv(path)
        df.columns = df.columns.str.strip().str.lower()  # normalize column names
        dfs[name] = df
        print(f"✅ Loaded {fname} — {len(df)} rows, {len(df.columns)} columns")
    else:
        print(f"⚠️ Missing {fname}")

# Merge stepwise using 'accessionnumber' key
merged = dfs["submission"]
merged = merged.merge(dfs["issuers"], on="accessionnumber", how="left", suffixes=("", "_issuer"))
merged = merged.merge(dfs["offering"], on="accessionnumber", how="left", suffixes=("", "_offering"))
merged = merged.merge(dfs["recipients"], on="accessionnumber", how="left", suffixes=("", "_recipients"))
merged = merged.merge(dfs["related"], on="accessionnumber", how="left", suffixes=("", "_related"))
merged = merged.merge(dfs["signatures"], on="accessionnumber", how="left", suffixes=("", "_signatures"))

# Clean and export
merged.fillna("", inplace=True)
out = os.path.join(BASE, "FormD_COMBINED_MASTER.csv")
merged.to_csv(out, index=False)

print(f"\n💾 Saved combined Form D master → {out}")
print(f"Rows: {len(merged)}, Columns: {len(merged.columns)}")

