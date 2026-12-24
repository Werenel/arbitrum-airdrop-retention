-- Quality check: rewards table against the published totals (625,143 and 1.162B ARB).
SELECT
  COUNT(*) AS n_rows, COUNT(DISTINCT address) AS addresses,
  COUNTIF(address IS NULL OR LENGTH(address) != 42) AS bad_address,
  COUNTIF(reward_arb IS NULL) AS null_reward,
  MIN(reward_arb) AS min_arb, MAX(reward_arb) AS max_arb,
  ROUND(SUM(reward_arb)) AS total_arb, COUNT(DISTINCT reward_arb) AS tiers
FROM `arb-airdrop-retention-7421.arb_airdrop.rewards`;
