import pandas as pd
import matplotlib.pyplot as plt

df = pd.read_csv("../results/bernoulli_baseline.csv")

df["mean_rel_err_pct"] = pd.to_numeric(df["mean_rel_err_pct"], errors="coerce")
df["max_rel_err_pct"]  = pd.to_numeric(df["max_rel_err_pct"], errors="coerce")

x = range(len(df))
labels = df["sample"].tolist()

plt.figure(figsize=(10, 6))

plt.plot(x, df["mean_rel_err_pct"], marker="o", label="Mean Relative Error (%)")
plt.plot(x, df["max_rel_err_pct"], marker="o", label="Max Relative Error (%)")

plt.xticks(x, labels)
plt.xlabel("Sample Rate")
plt.ylabel("Relative Error (%)")
plt.title("Bernoulli Baseline Error Summary")
plt.grid(True)
plt.legend()

plt.savefig("../results/bernoulli_baseline.png", dpi=300, bbox_inches="tight")

plt.show()
