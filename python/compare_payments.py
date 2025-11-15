# compare the cvopt vs adaptive cvopt relative errors by payment type
#!/usr/bin/env python3

import pandas as pd
import matplotlib.pyplot as plt
import numpy as np

def main():
    # Load the data
    df = pd.read_csv("../results/error/compare-payments.csv")

    # Convert numeric columns
    df["bern_1p_rel_err_pct"] = df["bern_1p_rel_err_pct"].astype(float)
    df["cvopt_rel_err_pct"] = df["cvopt_rel_err_pct"].astype(float)
    df["adaptive_rel_err_pct"] = df["adaptive_rel_err_pct"].astype(float)

    # Add Exact baseline
    df["exact_rel_err_pct"] = 0.0

    # X-axis: payment types
    payment_types = df["payment_type"].astype(str)
    x = np.arange(len(payment_types))

    # Set figure
    plt.figure(figsize=(10, 6))

    # Plot methods as lines
    plt.plot(x, df["exact_rel_err_pct"], marker="o", label="Exact")
    plt.plot(x, df["bern_1p_rel_err_pct"], marker="o", label="Bernoulli 1%")
    plt.plot(x, df["cvopt_rel_err_pct"], marker="o", label="CVOPT")
    plt.plot(x, df["adaptive_rel_err_pct"], marker="o", label="Adaptive CVOPT")

    # Labels and title
    plt.xlabel("Payment Type")
    plt.ylabel("Relative Error (%)")
    plt.title("Relative Error by Payment Type: Exact vs Bernoulli 1% vs CVOPT vs Adaptive CVOPT")
    plt.xticks(x, payment_types)

    # Add grid (helps readability)
    plt.grid(alpha=0.3)

    # Legend
    plt.legend()

    # Tight layout
    plt.tight_layout()

    # Save figure
    output_path = "../results/plots/error_comparison.png"
    plt.savefig(output_path, dpi=300)
    print(f"Saved plot to: {output_path}")

    # Show plot
    plt.show()

if __name__ == "__main__":
    main()
