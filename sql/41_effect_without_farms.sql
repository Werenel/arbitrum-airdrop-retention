-- Stage 5: the stage 3 comparison (625-875 ARB vs none) without suspected farms.
-- Behaviour groups can be found on both sides. Token collection is visible only for
-- claimers, so the last version removes more from the rewarded side.
WITH base AS (
  SELECT version, b.*
  FROM `arb-airdrop-retention-7421.arb_airdrop.comparison_base` AS b
  LEFT JOIN `arb-airdrop-retention-7421.arb_airdrop.farm_flags` AS f USING (address)
  CROSS JOIN UNNEST(['1) all addresses', '2) without behaviour groups', '3) without any farm sign']) AS version
  WHERE b.reward_group IN ('low', 'none')
    AND (STARTS_WITH(version, '1') OR IFNULL(f.behaviour_size, 0) < 10)
    AND (NOT STARTS_WITH(version, '3') OR IFNULL(f.collection_size, 0) < 10)),
bins AS (
  SELECT version, new_since_oct, weeks_bin, months_bin, recency_bin, txs_bin, receivers_bin, fee_bin, feb_bin,
    COUNTIF(reward_group = 'low') AS n_t, COUNTIF(reward_group = 'none') AS n_c
  FROM base GROUP BY 1, 2, 3, 4, 5, 6, 7, 8, 9 HAVING n_t > 0 AND n_c >= 5),
matched AS (
  SELECT b.*, IF(b.reward_group = 'low', 1, n_t / n_c) AS weight
  FROM base AS b
  JOIN bins USING (version, new_since_oct, weeks_bin, months_bin, recency_bin, txs_bin, receivers_bin, fee_bin, feb_bin))
SELECT version, reward_group, COUNT(*) AS addresses,
  ROUND(SUM(weight * placebo_last_week) / SUM(weight), 4) AS placebo_last,
  ROUND(SUM(IF(main_weeks >= 1, weight, 0)) / SUM(weight), 4) AS main,
  ROUND(SUM(IF(main_weeks >= 2, weight, 0)) / SUM(weight), 4) AS main_strict,
  ROUND(SUM(IF(late_weeks >= 1, weight, 0)) / SUM(weight), 4) AS late
FROM matched GROUP BY 1, 2 ORDER BY 1, 2;
