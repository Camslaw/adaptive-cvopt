import pandas as pd
import matplotlib.pyplot as plt
import numpy as np

def main():
    df = pd.read_csv("../results/error/compare-payments.csv")

    df["bern_1p_rel_err_pct"] = df["bern_1p_rel_err_pct"].astype(float)
    df["cvopt_rel_err_pct"] = df["cvopt_rel_err_pct"].astype(float)
    df["adaptive_rel_err_pct"] = df["adaptive_rel_err_pct"].astype(float)

    df["exact_rel_err_pct"] = 0.0

    payment_types = df["payment_type"].astype(str)
    x = np.arange(len(payment_types))

    plt.figure(figsize=(10, 6))

    plt.plot(x, df["exact_rel_err_pct"], marker="o", label="Exact")
    plt.plot(x, df["bern_1p_rel_err_pct"], marker="o", label="Bernoulli")
    plt.plot(x, df["cvopt_rel_err_pct"], marker="o", label="CVOPT")
    plt.plot(x, df["adaptive_rel_err_pct"], marker="o", label="Adaptive CVOPT")

    plt.xlabel("Payment Type")
    plt.ylabel("Relative Error (%)")
    plt.title("Relative Error by Payment Type: Exact vs Bernoulli vs CVOPT vs Adaptive CVOPT")
    plt.xticks(x, payment_types)

    plt.grid(alpha=0.3)

    plt.legend()

    plt.tight_layout()

    output_path = "../results/plots/compare_payments.png"
    plt.savefig(output_path, dpi=300)
    print(f"Saved plot to: {output_path}")

    plt.show()

if __name__ == "__main__":
    main()
