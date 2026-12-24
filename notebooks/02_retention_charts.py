"""Stage 2 charts. Reads only saved query results from data/."""
from pathlib import Path

import matplotlib
import matplotlib.dates
matplotlib.use("Agg")
import matplotlib.pyplot as plt
import pandas as pd
from matplotlib.colors import LinearSegmentedColormap

ROOT = Path(__file__).resolve().parent.parent
INK, MUTED, GRID, BLUE = "#333333", "#666666", "#e6e6e6", "#2a5783"
plt.rcParams.update({
    "font.family": "sans-serif", "font.sans-serif": ["Segoe UI", "Arial", "DejaVu Sans"],
    "text.color": INK, "axes.labelcolor": MUTED, "xtick.color": MUTED, "ytick.color": MUTED,
    "axes.spines.top": False, "axes.spines.right": False, "axes.spines.left": False,
    "axes.edgecolor": GRID, "figure.facecolor": "white", "savefig.dpi": 160,
})


def titles(fig, title, subtitle, source):
    fig.text(0.04, 0.955, title, fontsize=15, fontweight="semibold", va="top")
    fig.text(0.04, 0.89, subtitle, fontsize=10.5, color=MUTED, va="top")
    fig.text(0.04, 0.02, source, fontsize=8.5, color=MUTED)


def weekly_curve():
    d = pd.read_csv(ROOT / "data/17_claimer_curve.csv")
    n = d.drop_duplicates("reward_group")["claimers"].sum()
    s = d.groupby("k")["active"].sum() / n * 100
    fig, ax = plt.subplots(figsize=(10, 5.6))
    fig.subplots_adjust(left=0.07, right=0.96, top=0.79, bottom=0.16)
    ax.fill_between([13.5, 17.5], 0, 34, color=BLUE, alpha=0.10, lw=0)
    ax.plot(s.index, s, color=BLUE, lw=2, solid_capstyle="round", solid_joinstyle="round")
    for k, text, dx, dy, ha in [
        (0, f"Claim week: {s[0]:.0f}%\n(claim itself not counted)", -1.2, -2, "right"),
        (4, f"{s[4]:.0f}%: AIDOGE token airdrop,\nopen only to ARB recipients", 1.2, 5, "left"),
        (40, f"{s[40]:.0f}%", 0, 4, "center")]:
        ax.plot(k, s[k], "o", ms=8, color=BLUE, mec="white", mew=2, zorder=3)
        ax.text(k + dx, s[k] + dy, text, ha=ha, va="center", fontsize=9.5)
    ax.text(15.5, 37, "Retention window\nweeks 14–17", ha="center", fontsize=9.5)
    ax.set(ylim=(0, 100), xlim=(-28.5, 41.5), xlabel="Weeks from the claim week")
    ax.set_yticks(range(0, 101, 25), [f"{v}%" for v in range(0, 101, 25)])
    ax.set_xticks(range(-28, 41, 4))
    ax.grid(axis="y", color=GRID, lw=1)
    ax.set_axisbelow(True)
    ax.tick_params(length=0)
    titles(fig, "Activity spiked around the claim, then faded within about three months",
           f"Share of addresses with a successful transaction in the week, {n:,} addresses that claimed in the first week",
           "Source: BigQuery public Arbitrum One data, sql/17. An address is not a person. No control group: not a causal effect.")
    fig.savefig(ROOT / "images/02_weekly_activity_around_claim.png")


def reward_heatmap():
    d = pd.read_csv(ROOT / "data/20_reward_vs_prior_activity.csv")
    d["pct"] = d["retained"] / d["claimers"] * 100
    t = d.pivot(index="active_weeks_before_4", columns="reward_group", values="pct")
    cmap = LinearSegmentedColormap.from_list("b", ["#d6ebf7", "#a9d3ec", "#6fa8d1", "#4e79a7", "#2a5783"])
    fig, ax = plt.subplots(figsize=(8.6, 5.6))
    fig.subplots_adjust(left=0.17, right=0.96, top=0.79, bottom=0.16)
    ax.pcolormesh(t.values, cmap=cmap, vmin=20, vmax=90, edgecolors="white", linewidth=2)
    for i in range(t.shape[0]):
        for j in range(t.shape[1]):
            v = t.iat[i, j]
            ax.text(j + .5, i + .5, f"{v:.0f}%", ha="center", va="center", fontsize=12,
                    color="white" if v >= 65 else INK)
    ax.set_xticks([x + .5 for x in range(4)], [c.split(") ")[1].replace("-", "–") + " ARB" for c in t.columns])
    ax.set_yticks([y + .5 for y in range(5)], ["None", "1 week", "2 weeks", "3 weeks", "All 4 weeks"])
    ax.set(xlabel="Reward size", ylabel="Active weeks in the 4 weeks before the claim")
    ax.tick_params(length=0)
    ax.spines["bottom"].set_visible(False)
    titles(fig, "Earlier activity explains retention better than reward size",
           "Share of claimers active in weeks 14–17 after the claim",
           "Source: BigQuery public Arbitrum One data, sql/20. Rewards depended on earlier activity, so this is not a causal effect.")
    fig.savefig(ROOT / "images/02_retention_by_reward_and_activity.png")


if __name__ == "__main__":
    weekly_curve()
    reward_heatmap()
