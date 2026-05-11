import os
import pandas as pd
import matplotlib.pyplot as plt
import seaborn as sns

def generate_graphs():
    current_dir = os.path.dirname(os.path.abspath(__file__))
    base_results_path = os.path.join(current_dir, "..", "resultados")

    cenarios = ["python_com_cache", "python_sem_cache", "ruby_com_cache", "ruby_sem_cache"]
    levels = ["leve", "medio", "pesado"]
    
    all_data = []

    for cen in cenarios:
        for lvl in levels:
            file_name = f"resultado_{lvl}_stats.csv"
            csv_path = os.path.join(base_results_path, cen, file_name)
            
            if os.path.exists(csv_path):
                try:
                    df = pd.read_csv(csv_path)
                    df_agg = df[df["Name"] == "Aggregated"].copy()
                    
                    if not df_agg.empty:
                        df_agg["Cenário"] = cen.replace("_", " ").title().replace("Com", "com").replace("Sem", "sem")
                        df_agg["Carga"] = lvl.capitalize()
                        df_agg["Taxa de Falha (%)"] = (df_agg["Failure Count"] / df_agg["Request Count"]) * 100
                        
                        all_data.append(df_agg)
                except Exception as e:
                    print(f"Erro ao ler {csv_path}: {e}")
            else:
                print(f"Aviso: Arquivo não encontrado: {csv_path}")

    if not all_data:
        print("Nenhum dado encontrado. Verifique se os arquivos CSV estão nos diretórios corretos.")
        return

    combined_df = pd.concat(all_data, ignore_index=True)
    sns.set_theme(style="whitegrid")
    
    carga_order = ["Leve", "Medio", "Pesado"]

    # Gráfico 1: P95
    plt.figure(figsize=(12, 7))

    ax = sns.barplot(
        data=combined_df,
        x="Carga",
        y="95%",
        hue="Cenário",
        order=carga_order,
        palette="viridis"
    )

    plt.title("Percentil 95 (P95)", fontsize=15)
    plt.ylabel("Tempo de Resposta (ms)")
    plt.xlabel("Carga")
    plt.yscale("log")

    plt.legend(
        title="Cenário",
        bbox_to_anchor=(1.05, 1),
        loc='upper left'
    )

    plt.tight_layout()
    plt.savefig(os.path.join(current_dir, "p95_resultados.png"))
    plt.close()

    # Gráfico 2: Taxa de Falha (%)
    plt.figure(figsize=(12, 7))

    ax = sns.barplot(
        data=combined_df,
        x="Carga",
        y="Taxa de Falha (%)",
        hue="Cenário",
        order=carga_order,
        palette="magma"
    )

    plt.title("Taxa de Falha (%)", fontsize=15)
    plt.ylabel("Falhas (%)")
    plt.xlabel("Carga")

    plt.ylim(
        0,
        max(combined_df["Taxa de Falha (%)"].max() * 1.2, 5)
    )

    plt.legend(
        title="Cenário",
        bbox_to_anchor=(1.05, 1),
        loc='upper left'
    )

    plt.tight_layout()
    plt.savefig(os.path.join(current_dir, "falhas_resultados.png"))
    plt.close()
    
    print(f"Processamento concluído. Gráficos salvos em: {current_dir}")

if __name__ == "__main__":
    generate_graphs()