"""Stage 3 chart: weekly activity of rewarded addresses and matched controls."""
import importlib
import sys
from datetime import timedelta
from pathlib import Path

import pandas as pd

sys.path.insert(0, str(Path(__file__).resolve().parent))
base = importlib.import_module("02_retention_charts")
plt, ROOT, BLUE, LIGHT, GRID, MUTED, INK = base.plt, base.ROOT, base.BLUE, "#7fbde4", base.GRID, base.MUTED, base.INK

d = pd.read_csv(ROOT / "data/27_matched_weekly_curve.csv", parse_dates=["week"])
p = d.pivot(index="week", columns="reward_group", values="active_share") * 100
e = pd.read_csv(ROOT / "data/25_effect.csv").set_index(["comparison", "outcome"]).loc[("v2 low reward (main)", "main")]
day = pd.Timestamp

fig, ax = plt.subplots(figsize=(10, 5.8))
fig.subplots_adjust(left=0.07, right=0.96, top=0.77, bottom=0.16)
ax.fill_between([day("2022-09-05"), day("2023-03-02")], 0, 100, color=MUTED, alpha=0.07, lw=0)
ax.text(day("2022-09-12"), 95, "Matched on this period", fontsize=9.5, va="top")
ax.fill_between([day("2023-06-24"), day("2023-07-20")], 0, 40, color=BLUE, alpha=0.10, lw=0)
ax.text(day("2023-07-07"), 43, f"Active at least once in these 4 weeks:\n{e.rate_rewarded:.0%} with a reward, {e.rate_control:.0%} without",
        fontsize=9.5, ha="left", va="bottom")
for g, color, label in [("low", BLUE, "Got 625–875 ARB"), ("none", LIGHT, "Similar addresses, no reward")]:
    ax.plot(p.index, p[g], color=color, lw=2, label=label, solid_capstyle="round", solid_joinstyle="round")
    ax.plot(p.index[-1], p[g].iloc[-1], "o", ms=8, color=color, mec="white", mew=2, zorder=3)
    ax.text(p.index[-1] + timedelta(days=6), p[g].iloc[-1], f"{p[g].iloc[-1]:.0f}%", va="center", fontsize=9.5)
ax.annotate("Claim opens\n23 March", (day("2023-03-20"), p.loc["2023-03-20", "low"]), xytext=(-12, -4),
            textcoords="offset points", ha="right", va="center", fontsize=9.5)
ax.set(ylim=(0, 100), xlim=(day("2022-09-01"), day("2024-01-14")))
ax.set_yticks(range(0, 101, 25), [f"{v}%" for v in range(0, 101, 25)])
ax.xaxis.set_major_locator(base.matplotlib.dates.MonthLocator(interval=2))
ax.xaxis.set_major_formatter(base.matplotlib.dates.DateFormatter("%b %Y"))
ax.grid(axis="y", color=GRID, lw=1)
ax.set_axisbelow(True)
ax.tick_params(length=0)
ax.legend(loc="lower left", bbox_to_anchor=(-0.01, 1.0), ncol=2, frameon=False, fontsize=10)
base.titles(fig, "Rewarded addresses stayed more active than similar addresses without a reward",
            f"Share of addresses active in the week. {int(e.rewarded):,} rewarded, {int(e.controls):,} controls weighted to match them",
            "Source: BigQuery public Arbitrum One data, sql/27. Not a randomised test: groups may differ in ways we cannot see.")
fig.savefig(ROOT / "images/03_rewarded_vs_control.png")
