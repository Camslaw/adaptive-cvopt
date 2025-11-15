import pandas as pd
import matplotlib.pyplot as plt
import numpy as np

# ------------------------------------------------------
# 1. Configure file paths (edit these if your filenames differ)
# ------------------------------------------------------
BERNOULLI_CSV = "../results/error/bernoulli.csv"      # contains sample, mean_rel_err_pct, max_rel_err_pct
CVOPT_CSV     = "../results/error/cvopt.csv"          # contains mean_rel_error_pct, max_rel_error_pct
ADAPTIVE_CSV  = "../results/error/adaptive-cvopt.csv"       # contains adaptive_mean_rel_err_pct, adaptive_max_rel_err_pct

# ------------------------------------------------------
# 2. Load CSVs
# ------------------------------------------------------
bernoulli_df = pd.read_csv(BERNOULLI_CSV)
cvopt_df     = pd.read_csv(CVOPT_CSV)
adaptive_df  = pd.read_csv(ADAPTIVE_CSV)

# ------------------------------------------------------
# 3. Extract the relevant rows / values
#    - Bernoulli: use the 1% row
#    - CVOPT: single-row CSV
#    - Adaptive CVOPT: single-row CSV
#    - Exact: relative error is 0 by definition
# ------------------------------------------------------

# Bernoulli 1%
bern_1p = bernoulli_df[bernoulli_df["sample"] == "1%"].iloc[0]
bern_mean = float(bern_1p["mean_rel_err_pct"])
bern_max  = float(bern_1p["max_rel_err_pct"])

# CVOPT (1% stratified)
cvopt_mean = float(cvopt_df["mean_rel_error_pct"].iloc[0])
cvopt_max  = float(cvopt_df["max_rel_error_pct"].iloc[0])

# Adaptive CVOPT
adapt_mean = float(adaptive_df["adaptive_mean_rel_err_pct"].iloc[0])
adapt_max  = float(adaptive_df["adaptive_max_rel_err_pct"].iloc[0])

# Exact baseline (no approximation error)
exact_mean = 0.0
exact_max  = 0.0

# ------------------------------------------------------
# 4. Build a comparison table for plotting
# ------------------------------------------------------
methods = ["Exact", "Bernoulli 1%", "CVOPT 1%", "Adaptive CVOPT"]
mean_errors = [exact_mean, bern_mean, cvopt_mean, adapt_mean]
max_errors  = [exact_max,  bern_max,  cvopt_max,  adapt_max]

# ------------------------------------------------------
# 5. Plot grouped bar chart
# ------------------------------------------------------
x = np.arange(len(methods))          # positions for each method
width = 0.35                         # width of each bar

fig, ax = plt.subplots(figsize=(8, 5))

mean_bars = ax.bar(x - width/2, mean_errors, width, label="Mean Relative Error (%)")
max_bars  = ax.bar(x + width/2, max_errors,  width, label="Max Relative Error (%)")

# Labels & title
ax.set_xlabel("Method")
ax.set_ylabel("Relative Error (%)")
ax.set_title("Relative Error Comparison: Exact vs Bernoulli vs CVOPT vs Adaptive CVOPT")
ax.set_xticks(x)
ax.set_xticklabels(methods)
ax.legend()

# Optional: add value labels on top of bars
def add_labels(bars):
    for bar in bars:
        height = bar.get_height()
        ax.annotate(f"{height:.2f}",
                    xy=(bar.get_x() + bar.get_width() / 2, height),
                    xytext=(0, 3),  # offset above bar
                    textcoords="offset points",
                    ha="center", va="bottom", fontsize=8)

add_labels(mean_bars)
add_labels(max_bars)

fig.tight_layout()

# ------------------------------------------------------
# 6. Save plot to file
# ------------------------------------------------------
output_file = "../results/plots/relative_error_comparison.png"
plt.savefig(output_file, dpi=300)
plt.close()

print(f"Saved plot to {output_file}")
