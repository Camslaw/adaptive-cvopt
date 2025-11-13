import pandas as pd
import matplotlib.pyplot as plt

df = pd.read_csv("../results/cvopt_baseline.csv")

df["mean_rel_error_pct"] = pd.to_numeric(df["mean_rel_error_pct"], errors="coerce")
df["max_rel_error_pct"]  = pd.to_numeric(df["max_rel_error_pct"], errors="coerce")

labels = ["Mean Relative Error (%)", "Max Relative Error (%)"]
values = [
    df["mean_rel_error_pct"].iloc[0],
    df["max_rel_error_pct"].iloc[0]
]

plt.figure(figsize=(8, 6))

plt.bar(labels, values)

plt.ylabel("Relative Error (%)")
plt.title("CVOPT Baseline Error Summary")
plt.grid(axis="y", linestyle="--", alpha=0.7)

plt.savefig("../results/cvopt_baseline.png", dpi=300, bbox_inches="tight")

plt.show()
