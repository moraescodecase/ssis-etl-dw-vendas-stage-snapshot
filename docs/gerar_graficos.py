"""Gráficos do README, calculados do script da área de stage (database/01_criacao_stage_origem.zip).

pip install -r docs/requirements.txt
python docs/gerar_graficos.py
"""

import re
import zipfile
from pathlib import Path

import matplotlib.pyplot as plt
import pandas as pd

RAIZ = Path(__file__).resolve().parent.parent
SAIDA = RAIZ / "docs"
AZUL, CINZA, TINTA, TINTA_SUAVE = "#2a78d6", "#b9b8b2", "#0b0b0b", "#52514e"
plt.rcParams["text.parse_math"] = False  # "$" é cifrão, não fórmula


def br(valor: float, casas: int = 1) -> str:
    return f"{valor:,.{casas}f}".replace(",", "_").replace(".", ",").replace("_", ".")


def salvar(fig, nome: str, titulo: str, subtitulo: str, nota: str) -> None:
    """Aplica título, subtítulo e fonte no mesmo lugar em todos os gráficos e salva o PNG."""
    altura = fig.get_figheight()
    fig.get_layout_engine().set(rect=(0, 0.42 / altura, 1, 1 - 1.3 / altura))
    fig.text(0.015, 1 - 0.14 / altura, titulo, va="top", fontsize=14, fontweight="bold", color=TINTA)
    fig.text(0.015, 1 - 0.48 / altura, subtitulo, va="top", fontsize=10.5, color=TINTA_SUAVE)
    fig.text(0.015, 0.12 / altura, nota, fontsize=8.5, color=TINTA_SUAVE)
    fig.savefig(SAIDA / f"{nome}.png", dpi=150, facecolor="white")
    plt.close(fig)


def limpar(ax, eixo_valor: str) -> None:
    """Remove o eixo de valores (os números já estão nas marcas) e as bordas."""
    getattr(ax, f"{eixo_valor}axis").set_visible(False)
    ax.spines[["top", "right", "left", "bottom"]].set_visible(False)
    ax.tick_params(length=0, labelsize=10)


def barras_h(ax, nomes, valores, rotulos, cores, folga: float = 1.3) -> None:
    marcas = ax.barh(list(nomes), list(valores), color=cores, height=0.66)
    ax.bar_label(marcas, rotulos, padding=5, fontsize=10, color=TINTA)
    ax.invert_yaxis()
    ax.set_xlim(0, max(valores) * folga)
    limpar(ax, "x")


def barras_v(ax, nomes, valores, rotulos, cores, folga: float = 1.18) -> None:
    marcas = ax.bar(list(nomes), list(valores), color=cores, width=0.68)
    ax.bar_label(marcas, rotulos, padding=3, fontsize=9.5, color=TINTA)
    ax.set_ylim(0, max(valores) * folga)
    limpar(ax, "y")

FONTE = "Fonte: tabelas Vendas e Produto da área de stage (base de exemplo AdventureWorks, em US$)."
CATEGORIAS = {"Bikes": "Bicicletas", "Accessories": "Acessórios", "Clothing": "Vestuário"}


def carregar() -> pd.DataFrame:
    with zipfile.ZipFile(RAIZ / "database" / "01_criacao_stage_origem.zip") as pacote:
        sql = pacote.read("01_criacao_stage_origem.sql")
    sql = sql.decode("utf-16" if sql[:2] in (b"\xff\xfe", b"\xfe\xff") else "utf-8")
    vendas = pd.DataFrame(re.findall(r"INSERT \[dbo\]\.\[Vendas\][^\n]*?VALUES \((\d+), \d+, (\d+), ([\d.]+)", sql),
                          columns=["produto", "data", "valor"])
    texto = r"N'(?:[^']|'')*'"
    produtos = pd.DataFrame(
        re.findall(rf"INSERT \[dbo\]\.\[Produto\][^\n]*?VALUES \((\d+), {texto}, {texto}, -?\d+, {texto}, "
                   r"-?\d+, N'([^']*)'", sql), columns=["produto", "categoria"])
    df = vendas.merge(produtos, on="produto", how="left", validate="many_to_one")
    df["valor"] = df["valor"].astype(float)
    df["mes"] = pd.to_datetime(df["data"], format="%Y%m%d").dt.to_period("M")
    return df


def mensal(df: pd.DataFrame) -> None:
    serie = df.groupby("mes")["valor"].sum() / 1e6
    fig, ax = plt.subplots(figsize=(11, 4.2), layout="constrained")
    ax.bar(range(len(serie)), serie, width=0.72,
           color=[AZUL if m == serie.idxmax() else CINZA for m in serie.index])
    pico = serie.argmax()
    ax.text(pico, serie.max() + 0.03, f"{br(serie.max(), 2)} mi", ha="center", fontsize=10, color=TINTA)
    ax.text(len(serie) - 1, serie.iloc[-1] + 0.03, "*", ha="center", fontsize=12, color=TINTA)
    ax.set_xticks([i for i, m in enumerate(serie.index) if m.month == 1 or i == 0],
                  [f"{m.month:02d}/{m.year}" for i, m in enumerate(serie.index) if m.month == 1 or i == 0])
    ax.set_ylim(0, serie.max() * 1.15)
    limpar(ax, "y")
    salvar(fig, "vendas_mensais", "As vendas crescem até junho de 2008",
           f"US$ milhões por mês. {br(len(df), 0)} vendas, total de US$ {br(df['valor'].sum() / 1e6, 2)} milhões",
           FONTE + "\n* Julho de 2008 só tem acessórios e vestuário.")


def categorias(df: pd.DataFrame) -> None:
    tabela = df.groupby("categoria")["valor"].agg(receita="sum", vendas="size").sort_values("receita", ascending=False)
    parte = tabela / tabela.sum() * 100
    fig, eixos = plt.subplots(1, 2, figsize=(10, 3.6), layout="constrained")
    for ax, coluna, nome in [(eixos[0], "receita", "Receita"), (eixos[1], "vendas", "Quantidade de vendas")]:
        barras_h(ax, [CATEGORIAS[c] for c in parte.index], parte[coluna],
                 [f"{br(v)}%" for v in parte[coluna]], [AZUL, CINZA, CINZA])
        ax.set_title(nome, loc="left", fontsize=10.5, color=TINTA)
    salvar(fig, "receita_categoria", "Bicicletas são um quarto das vendas e quase toda a receita",
           "Participação de cada categoria", FONTE)


def main() -> None:
    plt.switch_backend("Agg")
    df = carregar()
    mensal(df)
    categorias(df)


if __name__ == "__main__":
    main()
