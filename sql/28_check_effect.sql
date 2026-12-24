-- Independent check of notebooks/03_effect.py: same rates computed per address in SQL.
WITH bins AS (
  SELECT new_since_oct, weeks_bin, months_bin, recency_bin, txs_bin, receivers_bin, fee_bin, feb_bin,
    COUNTIF(reward_group = 'low') AS n_t, COUNTIF(reward_group = 'none') AS n_c
  FROM `arb-airdrop-retention-7421.arb_airdrop.comparison_base`
  GROUP BY 1, 2, 3, 4, 5, 6, 7, 8
  HAVING n_t > 0 AND n_c >= 5),
matched AS (
  SELECT b.address, b.reward_group, b.main_weeks, b.late_weeks, b.placebo_last_week,
    IF(b.reward_group = 'low', 1, n_t / n_c) AS weight
  FROM `arb-airdrop-retention-7421.arb_airdrop.comparison_base` AS b
  JOIN bins USING (new_since_oct, weeks_bin, months_bin, recency_bin, txs_bin, receivers_bin, fee_bin, feb_bin)
  WHERE b.reward_group IN ('low', 'none'))
SELECT reward_group, COUNT(*) AS addresses, ROUND(SUM(weight)) AS weighted_n,
  ROUND(SUM(weight * placebo_last_week) / SUM(weight), 4) AS placebo_last,
  ROUND(SUM(IF(main_weeks >= 1, weight, 0)) / SUM(weight), 4) AS main,
  ROUND(SUM(IF(main_weeks >= 2, weight, 0)) / SUM(weight), 4) AS main_strict,
  ROUND(SUM(IF(late_weeks >= 1, weight, 0)) / SUM(weight), 4) AS late
FROM matched GROUP BY reward_group;
