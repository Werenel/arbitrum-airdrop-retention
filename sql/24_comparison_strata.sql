-- Stage 3: exact matching on coarse bins. One row per bin combination and group.
-- Effects, weights and confidence intervals are computed from this file in Python.
SELECT
  reward_group, new_since_oct, weeks_bin, months_bin, recency_bin, txs_bin,
  receivers_bin, fee_bin, feb_bin,
  COUNT(*) AS n,
  COUNTIF(placebo_weeks >= 1) AS placebo, COUNTIF(placebo_last_week = 1) AS placebo_last,
  COUNTIF(main_weeks >= 1) AS main, COUNTIF(main_weeks >= 2) AS main_strict,
  COUNTIF(late_weeks >= 1) AS late, COUNTIF(late_weeks >= 2) AS late_strict,
  SUM(pre_weeks) AS s_weeks, SUM(pre_weeks * pre_weeks) AS ss_weeks,
  ROUND(SUM(LN(pre_txs)), 3) AS s_lntxs, ROUND(SUM(POW(LN(pre_txs), 2)), 3) AS ss_lntxs,
  ROUND(SUM(LN(pre_days + 1)), 3) AS s_lndays, ROUND(SUM(POW(LN(pre_days + 1), 2)), 3) AS ss_lndays,
  ROUND(SUM(LN(pre_fee_eth + 1e-6)), 3) AS s_lnfee, ROUND(SUM(POW(LN(pre_fee_eth + 1e-6), 2)), 3) AS ss_lnfee,
  SUM(weeks_since_last) AS s_recency, SUM(weeks_since_last * weeks_since_last) AS ss_recency,
  SUM(feb_weeks) AS s_feb, SUM(feb_weeks * feb_weeks) AS ss_feb
FROM `arb-airdrop-retention-7421.arb_airdrop.comparison_base`
GROUP BY 1, 2, 3, 4, 5, 6, 7, 8, 9;
