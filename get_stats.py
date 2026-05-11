import os
import pandas as pd

base_results_path = "resultados"
cenarios = ["python_com_cache", "python_sem_cache", "ruby_com_cache", "ruby_sem_cache"]
levels = ["leve", "medio", "pesado"]

print("=== P95 e Taxa de Falha ===")
for cen in cenarios:
    for lvl in levels:
        csv_path = os.path.join(base_results_path, cen, f"resultado_{lvl}_stats.csv")
        try:
            df = pd.read_csv(csv_path)
            df_agg = df[df["Name"] == "Aggregated"]
            if not df_agg.empty:
                fails = df_agg["Failure Count"].values[0]
                reqs = df_agg["Request Count"].values[0]
                p95 = df_agg["95%"].values[0]
                print(f"{cen} ({lvl}): Requests={reqs}, Failures={fails}, Falha%={(fails/reqs)*100:.2f}%, P95={p95}ms")
        except:
            pass
