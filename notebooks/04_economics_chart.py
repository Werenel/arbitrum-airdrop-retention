"""Stage 4 chart: what the airdrop cost and what came back in fees."""
import importlib
import sys
from pathlib import Path

import pandas as pd

sys.path.insert(0, str(Path(__file__).resolve().parent))
base = importlib.import_module("02_retention_charts")
plt = base.plt

v = pd.read_csv(base.ROOT / "data/35_economics.csv").set_index("metric").value
bars = [("Airdrop cost\n(ARB at claim-day price)", v.airdrop_cost_usd),
        ("Fees paid by the\nwhole network", v.network_fees_usd),
        ("Fees paid by\nARB claimers", v.claimer_fees_usd),
        ("Network profit from\nclaimers (about 30%)", v.claimer_net_profit_usd)][::-1]
fig, ax = plt.subplots(figsize=(10, 4.6))
fig.subplots_adjust(left=0.20, right=0.93, top=0.77, bottom=0.13)
ax.barh([b[0] for b in bars], [b[1] / 1e6 for b in bars], color=base.BLUE, height=0.42)
for i, (_, x) in enumerate(bars):
    ax.text(x / 1e6 + 12, i, f"${x / 1e6:,.0f}M", va="center", fontsize=11)
ax.set_xlim(0, 1600)
ax.set_xticks([])
ax.tick_params(length=0, labelsize=10, labelcolor=base.INK)
ax.spines["bottom"].set_visible(False)
base.titles(fig, r"For every \$100 of ARB given away, claimers paid about \$1 in fees",
            "Fees from the week of 20 March to 31 December 2023, all fees of claimers included, not only the extra ones",
            "Sources: BigQuery public Arbitrum One data, Binance daily prices, Arbitrum Token Flow Report (profit share).")
fig.savefig(base.ROOT / "images/04_cost_vs_fees.png")
