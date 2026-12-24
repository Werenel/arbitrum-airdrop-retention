-- Independent check of retention for the first claim week, without claimer_retention
-- or users: claimers come from weekly_activity and rewards directly.
WITH c AS (
  SELECT DISTINCT address
  FROM `arb-airdrop-retention-7421.arb_airdrop.weekly_activity` JOIN `arb-airdrop-retention-7421.arb_airdrop.rewards` USING (address)
  WHERE week = '2023-03-20' AND ok_claim_txs > 0
    AND claimed_at >= '2023-03-23 13:00:00'),
r AS (
  SELECT address, COUNT(*) AS weeks
  FROM `arb-airdrop-retention-7421.arb_airdrop.weekly_activity`
  WHERE week IN ('2023-06-26', '2023-07-03', '2023-07-10', '2023-07-17')
    AND ok_txs > IFNULL(ok_claim_txs, 0)
  GROUP BY address)
SELECT 'independent' AS method, COUNT(*) AS claimers,
  COUNTIF(r.weeks >= 1) AS retained, COUNTIF(r.weeks >= 2) AS retained_strict
FROM c LEFT JOIN r USING (address)
UNION ALL
SELECT 'claimer_retention', COUNT(*), COUNTIF(active_weeks_14_17 >= 1), COUNTIF(active_weeks_14_17 >= 2)
FROM `arb-airdrop-retention-7421.arb_airdrop.claimer_retention` WHERE claim_week = '2023-03-20';
