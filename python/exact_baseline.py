import pandas as pd
import matplotlib.pyplot as plt

df = pd.read_csv("../results/exact_baseline.csv", dtype={"passenger_count": "string"})

df["exact_sum"] = pd.to_numeric(df["exact_sum"], errors="coerce")

df["passenger_count"] = df["passenger_count"].fillna("NULL")
df.loc[df["passenger_count"].str.upper() == "NULL", "passenger_count"] = "NULL"

x = range(len(df))
labels = df["passenger_count"].tolist()

plt.figure(figsize=(10, 6))

plt.plot(x, df["exact_sum"], marker="o")

plt.xticks(x, labels)
plt.xlabel("Passenger Count")
plt.ylabel("Exact Sum")
plt.title("Exact Sum by Passenger Count")
plt.grid(True)

plt.savefig("../results/exact_baseline.png", dpi=300, bbox_inches="tight")

plt.show()
