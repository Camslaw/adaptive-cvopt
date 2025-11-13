import pandas as pd
import matplotlib.pyplot as plt
import numpy as np

df = pd.read_csv("../results/compare_average.csv")

df = df.apply(pd.to_numeric, errors="coerce")

cvopt_mean = df["cvopt_mean_err_pct"].iloc[0]
cvopt_max  = df["cvopt_max_err_pct"].iloc[0]
adapt_mean = df["adaptive_mean_err_pct"].iloc[0]
adapt_max  = df["adaptive_max_err_pct"].iloc[0]

metrics = ["Mean Relative Error (%)", "Max Relative Error (%)"]
cvopt_vals = [cvopt_mean, cvopt_max]
adapt_vals = [adapt_mean, adapt_max]

x = np.arange(len(metrics))
w = 0.35

plt.figure(figsize=(10, 6))

plt.bar(x - w/2, cvopt_vals, width=w, label="CVOPT")
plt.bar(x + w/2, adapt_vals, width=w, label="Adaptive CVOPT")

plt.xticks(x, metrics)
plt.ylabel("Error (%)")
plt.title("Average Relative Error Comparison: CVOPT vs Adaptive CVOPT")
plt.legend()
plt.grid(axis="y", linestyle="--", alpha=0.7)

plt.savefig("../results/compare_average.png", dpi=300, bbox_inches="tight")

plt.show()
