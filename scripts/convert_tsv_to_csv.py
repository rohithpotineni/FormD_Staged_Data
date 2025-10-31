import os
import pandas as pd

# Folder containing your Form D .tsv files
BASE = "/Users/rajanirohith/Downloads/2025Q2_fd/data"

# Loop through every .tsv file in the data folder
for file in os.listdir(BASE):
    if file.endswith(".tsv"):
        tsv_path = os.path.join(BASE, file)
        csv_path = os.path.join(BASE, file.replace(".tsv", ".csv"))

        print(f"🔄 Converting {file} → {os.path.basename(csv_path)} ...")
        try:
            # Read the TSV (tab-separated) file
            df = pd.read_csv(tsv_path, sep='\t', dtype=str, low_memory=False)
            # Save it as CSV
            df.to_csv(csv_path, index=False)
            print(f"✅ Saved: {csv_path} ({len(df)} rows, {len(df.columns)} columns)")
        except Exception as e:
            print(f"❌ Error converting {file}: {e}")

print("🎉 All TSV files converted to CSV!")
