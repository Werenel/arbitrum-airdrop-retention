-- Stage 3: weekly active share of matched groups. Controls are weighted to the
-- rewarded group (625-875 ARB) inside each bin.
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
  WHERE b.reward_group IN ('low', 'none')),
sizes AS (SELECT reward_group, SUM(weight) AS total FROM matched GROUP BY reward_group)
SELECT m.reward_group, w.week, SUM(m.weight) / ANY_VALUE(s.total) AS active_share
FROM matched AS m
JOIN sizes AS s USING (reward_group)
JOIN `arb-airdrop-retention-7421.arb_airdrop.weekly_activity` AS w USING (address)
WHERE w.ok_txs - IFNULL(w.ok_claim_txs, 0) > 0
GROUP BY m.reward_group, w.week ORDER BY w.week, m.reward_group;
