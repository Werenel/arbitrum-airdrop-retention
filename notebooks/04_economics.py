"""Stage 4: cost, extra fees and payback. Reads saved results, writes data/35_economics.csv."""
from pathlib import Path

import pandas as pd

D = Path(__file__).resolve().parent.parent / "data"
NET_SHARE = (63_900_479 - 44_584_742) / 63_900_479  # Arbitrum Token Flow Report, Mar 2023 - Mar 2024

price = pd.read_csv(D / "prices_daily.csv", parse_dates=["day"])
arb = price[price.asset == "ARB"].set_index("day").vwap_usd
eth = price[price.asset == "ETH"].set_index("day").vwap_usd.resample("W-MON", closed="left", label="left").mean()
days = pd.read_csv(D / "33_claims_by_day.csv", parse_dates=["day"]).set_index("day")
cost_sql = pd.read_csv(D / "30_airdrop_cost.csv")
net = pd.read_csv(D / "34_network_fees_by_week.csv", parse_dates=["week"]).set_index("week").fee_eth
fx = pd.read_csv(D / "31_extra_fees.csv").set_index(["comparison", "cap", "rewarded"])
eff = pd.read_csv(D / "25_effect.csv").set_index(["comparison", "outcome"])

rows = []
add = lambda k, v, note="": rows.append([k, v, note])
cost = (days.reward_arb * arb.reindex(days.index)).sum()
add("airdrop_cost_usd", cost, "independent recalculation by day")
add("airdrop_cost_usd_sql", cost_sql.reward_usd.sum(), "sql/30")
fees = cost_sql.post_fee_usd.sum()
add("claimer_fees_usd", fees, "all claimers, 2023-03-20 to 2023-12-31")
add("claimer_fees_share_of_cost", fees / cost)
add("claimer_net_profit_usd", fees * NET_SHARE, f"net share {NET_SHARE:.3f}")
post = net[net.index >= "2023-03-20"]
network = (post * eth.reindex(post.index)).sum()
add("network_fees_usd", network, "all senders, same period")
add("network_fees_share_of_cost", network / cost)
add("cost_per_retained_usd", (days.followup_arb * arb.reindex(days.index)).sum() / days.retained.sum(), "all claimers with follow-up")
v1 = eff.loc["v1 low reward"]
floor = (v1.loc["main", "diff_pp"] - v1.loc["placebo", "diff_pp"]) / 100
for comp, name in [("low reward", "v2 low reward (main)"), ("all rewards", "v2 all rewards")]:
    t, k = comp.replace(" ", "_"), eff.loc[(name, "main"), "diff_pp"] / 100
    r = fx.loc[(comp, 1000.0, True)]
    add(f"{t}_cost_per_address_usd", r.reward_usd / r.addresses)
    add(f"{t}_cost_per_extra_retained_usd", r.reward_usd / (r.addresses * k), f"effect {100 * k:.1f} pp")
    if comp == "low reward":
        add(f"{t}_cost_per_extra_retained_usd_high", r.reward_usd / (r.addresses * floor), f"effect {100 * floor:.1f} pp")
    for cap in (100.0, 1000.0, 1e12):
        a, c = fx.loc[(comp, cap, True)], fx.loc[(comp, cap, False)]
        diff, se = a.mean_post_fee - c.mean_post_fee, (a.se_post_fee**2 + c.se_post_fee**2) ** 0.5
        label = "no cap" if cap > 1e6 else f"cap ${cap:.0f}"
        add(f"{t}_extra_fee_per_address_usd ({label})", diff, f"95% CI {diff - 1.96 * se:.2f} to {diff + 1.96 * se:.2f}")
        add(f"{t}_payback_share ({label})", diff / (r.reward_usd / r.addresses))
out = pd.DataFrame(rows, columns=["metric", "value", "note"])
out.to_csv(D / "35_economics.csv", index=False)
print(out.to_string(formatters={"value": "{:,.4f}".format}))
