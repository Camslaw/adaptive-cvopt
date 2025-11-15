import re
import matplotlib.pyplot as plt
import numpy as np

EXACT_CSV     = "../results/speed/exact.csv"
BERN_1P_CSV   = "../results/speed/bernoulli1.csv"
CVOPT_CSV     = "../results/speed/cvopt.csv"
ADAPTIVE_CSV  = "../results/speed/adaptive-cvopt.csv"

def extract_execution_time_ms(path: str) -> float:
    pattern = re.compile(r"Execution Time:\s*([0-9.]+)\s*ms")
    with open(path, "r", encoding="utf-8") as f:
        for line in f:
            match = pattern.search(line)
            if match:
                return float(match.group(1))
    raise ValueError(f"Could not find 'Execution Time' in file: {path}")

def main():
    exact_time_ms    = extract_execution_time_ms(EXACT_CSV)
    bern_1p_time_ms  = extract_execution_time_ms(BERN_1P_CSV)
    cvopt_time_ms    = extract_execution_time_ms(CVOPT_CSV)
    adaptive_time_ms = extract_execution_time_ms(ADAPTIVE_CSV)

    methods  = ["Exact", "Bernoulli", "CVOPT", "Adaptive CVOPT"]
    runtimes = [exact_time_ms, bern_1p_time_ms, cvopt_time_ms, adaptive_time_ms]

    x = np.arange(len(methods))

    fig, ax = plt.subplots(figsize=(8, 6))
    bars = ax.bar(x, runtimes)

    ax.set_xlabel("Method")
    ax.set_ylabel("Execution Time (ms, log scale)")
    ax.set_title("Runtime Comparison: Exact vs Bernoulli vs CVOPT vs Adaptive CVOPT")
    ax.set_xticks(x)
    ax.set_xticklabels(methods)

    ax.set_yscale("log")

    for bar, runtime in zip(bars, runtimes):
        height = bar.get_height()
        ax.annotate(f"{runtime:.4f} ms",
                    xy=(bar.get_x() + bar.get_width() / 2, height),
                    xytext=(0, 5),
                    textcoords="offset points",
                    ha="center", va="bottom", fontsize=8)

    fig.tight_layout()

    output_file = "../results/plots/compare_speed.png"
    plt.savefig(output_file, dpi=300)
    print(f"Saved runtime plot to: {output_file}")

    plt.pause(0.001)
    plt.show()

if __name__ == "__main__":
    main()
