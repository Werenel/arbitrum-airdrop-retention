"""Stage 3: difference between rewarded and similar unrewarded addresses.

Exact matching on coarse bins of pre-snapshot activity. Controls in each bin are
weighted to the number of rewarded addresses in the same bin (ATT weights).
Reads data/24_comparison_strata.csv, writes data/25_effect.csv and data/26_balance.csv.
"""
from pathlib import Path

import numpy as np
import pandas as pd

ROOT = Path(__file__).resolve().parent.parent
KEYS_V1 = ["new_since_oct", "weeks_bin", "months_bin", "recency_bin", "txs_bin", "receivers_bin", "fee_bin"]
KEYS_V2 = KEYS_V1 + ["feb_bin"]  # adds activity in February 2023, before the announcement
OUTCOMES_V1 = ["placebo", "placebo_last", "main", "main_strict", "late", "late_strict"]
OUTCOMES_V2 = ["placebo_last", "main", "main_strict", "late", "late_strict"]
COVS = ["weeks", "lntxs", "lndays", "lnfee", "recency", "feb"]
MIN_CONTROLS = 5  # a bin needs at least this many controls to be used


def pair(d, treated_groups, keys):
    num = [c for c in d.columns if c not in KEYS_V2 + ["reward_group"]]
    t = d[d.reward_group.isin(treated_groups)].groupby(keys)[num].sum()
    c = d[d.reward_group == "none"].groupby(keys)[num].sum()
    m = t.add_suffix("_t").join(c.add_suffix("_c"), how="left").fillna(0)
    return t, c, m[m.n_c >= MIN_CONTROLS]


def effect(m, y):
    w = m.n_t / m.n_t.sum()
    pt, pc = m[f"{y}_t"] / m.n_t, m[f"{y}_c"] / m.n_c
    # Agresti-style shrink so bins with 0% or 100% do not get zero variance.
    vt = (m[f"{y}_t"] + 1) / (m.n_t + 2)
    vc = (m[f"{y}_c"] + 1) / (m.n_c + 2)
    se = np.sqrt((w**2 * (vt * (1 - vt) / m.n_t + vc * (1 - vc) / m.n_c)).sum())
    return (w * pt).sum(), (w * pc).sum(), se


def balance(t, c, m, name):
    rows = []
    w = m.n_t / m.n_t.sum()
    for v in COVS:
        mt, mc = t[f"s_{v}"].sum() / t.n.sum(), c[f"s_{v}"].sum() / c.n.sum()
        sd = np.sqrt(t[f"ss_{v}"].sum() / t.n.sum() - mt**2)
        at = (w * m[f"s_{v}_t"] / m.n_t).sum()
        ac = (w * m[f"s_{v}_c"] / m.n_c).sum()
        rows.append([name, v, (mt - mc) / sd, (at - ac) / sd])
    return rows


def main():
    d = pd.read_csv(ROOT / "data/24_comparison_strata.csv")
    d["new_since_oct"] = d["new_since_oct"].astype(str).str.lower() == "true"
    recent = d[d.new_since_oct]
    comparisons = {
        "v1 low reward": (d, ["low"], KEYS_V1, OUTCOMES_V1),
        "v2 low reward (main)": (d, ["low"], KEYS_V2, OUTCOMES_V2),
        "v2 all rewards": (d, ["low", "higher"], KEYS_V2, OUTCOMES_V2),
        "v2 low reward, first seen since Oct 2022": (recent, ["low"], KEYS_V2, OUTCOMES_V2),
    }
    out, bal = [], []
    for name, (data, groups, keys, outcomes) in comparisons.items():
        t, c, m = pair(data, groups, keys)
        bal += balance(t, c, m, name)
        for y in outcomes:
            pt, pc, se = effect(m, y)
            out.append(dict(
                comparison=name, outcome=y, rewarded=int(m.n_t.sum()), controls=int(m.n_c.sum()),
                matched_share=m.n_t.sum() / t.n.sum(),
                ess_controls=m.n_t.sum()**2 / (m.n_t**2 / m.n_c).sum(),
                raw_rewarded=t[y].sum() / t.n.sum(), raw_control=c[y].sum() / c.n.sum(),
                rate_rewarded=pt, rate_control=pc, diff_pp=100 * (pt - pc),
                lo_pp=100 * (pt - pc - 1.96 * se), hi_pp=100 * (pt - pc + 1.96 * se)))
    out = pd.DataFrame(out)
    bal = pd.DataFrame(bal, columns=["comparison", "feature", "std_diff_before", "std_diff_after"])
    out.round(4).to_csv(ROOT / "data/25_effect.csv", index=False)
    bal.round(4).to_csv(ROOT / "data/26_balance.csv", index=False)
    pd.set_option("display.width", 240, "display.max_columns", 30)
    print(out.round(3).to_string())
    print(bal.pivot(index="feature", columns="comparison", values="std_diff_after").round(3).to_string())


if __name__ == "__main__":
    main()
