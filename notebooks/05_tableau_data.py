"""Stage 6: small tidy tables for the Tableau dashboard, built from saved results in data/."""
from pathlib import Path

import pandas as pd

D = Path(__file__).resolve().parent.parent / "data"
OUT = D / "tableau"
OUT.mkdir(exist_ok=True)


def save(df, name):
    df.to_csv(OUT / name, index=False)
    print(name, df.shape)


eff = pd.read_csv(D / "25_effect.csv").set_index(["comparison", "outcome"])
eco = pd.read_csv(D / "35_economics.csv").set_index("metric").value
tot = pd.read_csv(D / "18_retention_by_group.csv").set_index(["cut", "segment"]).loc[("total", "all")]
main = eff.loc[("v2 low reward (main)", "main")]
v1 = eff.loc["v1 low reward"]

w = pd.read_csv(D / "27_matched_weekly_curve.csv")
w["address_group"] = w.reward_group.map({"low": "Got 625-875 ARB", "none": "Similar addresses, no reward"})
save(w[["week", "address_group", "active_share"]], "weekly_activity.csv")

m = pd.read_csv(D / "20_reward_vs_prior_activity.csv")
m["reward_size"] = m.reward_group.str[3:] + " ARB"
m["reward_order"] = m.reward_group.str[0].astype(int)
m["weeks_active_before"] = m.active_weeks_before_4.map({0: "None", 1: "1 week", 2: "2 weeks", 3: "3 weeks", 4: "All 4 weeks"})
m["retention"] = m.retained / m.claimers
save(m[["weeks_active_before", "active_weeks_before_4", "reward_size", "reward_order", "claimers", "retained", "retention"]],
     "retention_matrix.csv")

save(pd.DataFrame([
    [1, "Airdrop cost (ARB at claim-day price)", eco.airdrop_cost_usd],
    [2, "Fees paid by the whole network", eco.network_fees_usd],
    [3, "Fees paid by ARB claimers", eco.claimer_fees_usd],
    [4, "Network profit from claimers (about 30%)", eco.claimer_net_profit_usd],
], columns=["item_order", "item", "usd"]), "cost_vs_fees.csv")

f = pd.read_csv(D / "42_retention_without_farms.csv")
f["sign_order"] = f.farm_sign.str[0].astype(int)
f["farm_sign"] = f.farm_sign.str[3:].map({
    "both signs": "Both farm signs", "same behaviour only": "Same actions on the same days",
    "token collection only": "Tokens sent to one address", "no farm sign": "No farm sign"})
f["retention"] = f.retained / f.claimers
f["share_of_claimers"] = f.claimers / f.claimers.sum()
save(f[["sign_order", "farm_sign", "claimers", "share_of_claimers", "retention", "reward_usd"]], "farm_signs.csv")

save(pd.DataFrame([
    [1, "Claimers active in month 4", tot.retained / tot.claimers, "share"],
    [2, "Rewarded addresses active in month 4", main.rate_rewarded, "share"],
    [3, "Similar addresses without a reward", main.rate_control, "share"],
    [4, "Plausible effect, low (pp)", v1.loc["main", "diff_pp"] - v1.loc["placebo", "diff_pp"], "pp"],
    [5, "Plausible effect, high (pp)", main.diff_pp, "pp"],
    [6, "Airdrop cost", eco.airdrop_cost_usd, "usd"],
    [7, "Claimer fees as share of cost", eco.claimer_fees_share_of_cost, "share"],
    [8, "Cost per extra retained address, low", eco.low_reward_cost_per_extra_retained_usd, "usd"],
    [9, "Cost per extra retained address, high", eco.low_reward_cost_per_extra_retained_usd_high, "usd"],
], columns=["kpi_order", "kpi", "value", "unit"]), "kpi.csv")
print(pd.read_csv(OUT / "kpi.csv").to_string())
