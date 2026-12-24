-- Claim rate by reward size.
SELECT
  reward_arb, COUNT(*) AS eligible, COUNTIF(claimed_at IS NOT NULL) AS claimed,
  ROUND(COUNTIF(claimed_at IS NOT NULL) / COUNT(*), 4) AS claim_rate,
  COUNTIF(first_week IS NULL) AS no_activity_in_period
FROM `arb-airdrop-retention-7421.arb_airdrop.users`
WHERE is_eligible
GROUP BY reward_arb ORDER BY reward_arb;
