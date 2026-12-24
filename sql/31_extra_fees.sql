-- Stage 4: fees of rewarded addresses against matched controls (same bins and
-- weights as stage 3). A few very heavy senders can move an average, so fees are
-- also shown with a cap per address.
WITH comparisons AS (SELECT 'low reward' AS comparison UNION ALL SELECT 'all rewards'),
base AS (
  SELECT c.comparison, b.*, b.reward_group != 'none' AS rewarded
  FROM `arb-airdrop-retention-7421.arb_airdrop.comparison_base` AS b CROSS JOIN comparisons AS c
  WHERE b.reward_group IN ('none', 'low') OR c.comparison = 'all rewards'),
bins AS (
  SELECT comparison, new_since_oct, weeks_bin, months_bin, recency_bin, txs_bin, receivers_bin, fee_bin, feb_bin,
    COUNTIF(rewarded) AS n_t, COUNTIF(NOT rewarded) AS n_c
  FROM base GROUP BY 1, 2, 3, 4, 5, 6, 7, 8, 9
  HAVING n_t > 0 AND n_c >= 5),
matched AS (
  SELECT b.comparison, b.rewarded, IF(b.rewarded, 1, n_t / n_c) AS weight,
    b.main_weeks >= 1 AS retained, v.claimed, v.reward_usd, v.post_fee_usd, v.pre_fee_usd, v.rush_fee_usd
  FROM base AS b
  JOIN bins USING (comparison, new_since_oct, weeks_bin, months_bin, recency_bin, txs_bin, receivers_bin, fee_bin, feb_bin)
  JOIN `arb-airdrop-retention-7421.arb_airdrop.address_value` AS v USING (address)),
capped AS (
  SELECT m.*, cap, LEAST(post_fee_usd, cap) AS post, LEAST(pre_fee_usd, cap) AS pre, LEAST(rush_fee_usd, cap) AS rush
  FROM matched AS m CROSS JOIN UNNEST([100.0, 1000.0, 1e12]) AS cap),
means AS (
  SELECT comparison, rewarded, cap, SUM(weight * post) / SUM(weight) AS m FROM capped GROUP BY 1, 2, 3)
SELECT c.comparison, c.cap, c.rewarded, COUNT(*) AS addresses, COUNTIF(c.claimed) AS claimed,
  ROUND(SUM(c.reward_usd)) AS reward_usd,
  SUM(IF(c.retained, c.weight, 0)) / SUM(c.weight) AS retained_share,
  ANY_VALUE(means.m) AS mean_post_fee,
  SQRT(SUM(POW(c.weight * (c.post - means.m), 2))) / SUM(c.weight) AS se_post_fee,
  SUM(c.weight * c.pre) / SUM(c.weight) AS mean_pre_fee,
  SUM(c.weight * c.rush) / SUM(c.weight) AS mean_rush_fee
FROM capped AS c JOIN means USING (comparison, rewarded, cap)
GROUP BY 1, 2, 3 ORDER BY 1, 2, 3;
