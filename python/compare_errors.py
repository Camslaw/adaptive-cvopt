import pandas as pd
import matplotlib.pyplot as plt
import numpy as np

BERNOULLI_CSV = "../results/error/bernoulli.csv"
CVOPT_CSV     = "../results/error/cvopt.csv"
ADAPTIVE_CSV  = "../results/error/adaptive-cvopt.csv"

bernoulli_df = pd.read_csv(BERNOULLI_CSV)
cvopt_df     = pd.read_csv(CVOPT_CSV)
adaptive_df  = pd.read_csv(ADAPTIVE_CSV)

bern_1p = bernoulli_df[bernoulli_df["sample"] == "1%"].iloc[0]
bern_mean = float(bern_1p["mean_rel_err_pct"])
bern_max  = float(bern_1p["max_rel_err_pct"])

cvopt_mean = float(cvopt_df["mean_rel_error_pct"].iloc[0])
cvopt_max  = float(cvopt_df["max_rel_error_pct"].iloc[0])

adapt_mean = float(adaptive_df["adaptive_mean_rel_err_pct"].iloc[0])
adapt_max  = float(adaptive_df["adaptive_max_rel_err_pct"].iloc[0])

exact_mean = 0.0
exact_max  = 0.0

methods = ["Exact", "Bernoulli", "CVOPT", "Adaptive CVOPT"]
mean_errors = [exact_mean, bern_mean, cvopt_mean, adapt_mean]
max_errors  = [exact_max,  bern_max,  cvopt_max,  adapt_max]

x = np.arange(len(methods))
width = 0.35

fig, ax = plt.subplots(figsize=(8, 5))

mean_bars = ax.bar(x - width/2, mean_errors, width, label="Mean Relative Error (%)")
max_bars  = ax.bar(x + width/2, max_errors,  width, label="Max Relative Error (%)")

ax.set_xlabel("Method")
ax.set_ylabel("Relative Error (%)")
ax.set_title("Relative Error Comparison: Exact vs Bernoulli vs CVOPT vs Adaptive CVOPT")
ax.set_xticks(x)
ax.set_xticklabels(methods)
ax.legend()

def add_labels(bars):
    for bar in bars:
        h = bar.get_height()
        ax.annotate(f"{h:.2f}",
                    xy=(bar.get_x() + bar.get_width()/2, h),
                    xytext=(0, 3),
                    textcoords="offset points",
                    ha="center", va="bottom", fontsize=8)

add_labels(mean_bars)
add_labels(max_bars)

fig.tight_layout()

output_file = "../results/plots/compare_errors.png"
plt.savefig(output_file, dpi=300)
print(f"Saved plot to {output_file}")

plt.pause(0.001)
plt.show()
