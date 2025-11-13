import pandas as pd
import matplotlib.pyplot as plt

df = pd.read_csv("../results/compare_payment.csv")

df = df.sort_values("payment_type")

plt.figure()
plt.plot(df["payment_type"], df["cvopt_rel_err_pct"], marker="o", label="CVOPT")
plt.plot(df["payment_type"], df["adaptive_rel_err_pct"], marker="o", label="Adaptive CVOPT")

plt.xlabel("Payment Type")
plt.ylabel("Relative Error (%)")
plt.title("Relative Error by Payment Type")
plt.legend()
plt.grid(True)

plt.savefig("../results/compare_payment.png", dpi=300, bbox_inches="tight")

plt.show()
