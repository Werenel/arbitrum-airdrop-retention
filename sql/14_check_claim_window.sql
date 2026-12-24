-- When did claiming really open and close? First successful calls by hour at both ends.
SELECT
  TIMESTAMP_TRUNC(claimed_at, HOUR) AS hour,
  COUNT(*) AS addresses,
  MIN(claimed_at) AS first_call, MAX(claimed_at) AS last_call
FROM `arb-airdrop-retention-7421.arb_airdrop.users`
WHERE claimed_at < '2023-03-23 18:00:00' OR claimed_at >= '2023-09-23'
GROUP BY hour ORDER BY hour;
