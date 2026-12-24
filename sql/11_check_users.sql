-- Quality check: users table and reconciliation of claimers with query 01.
SELECT
  COUNT(*) AS n_rows, COUNT(DISTINCT address) AS addresses,
  COUNTIF(is_eligible) AS eligible,
  COUNTIF(claimed_at IS NOT NULL) AS claimed,
  ROUND(SUM(IF(claimed_at IS NOT NULL, reward_arb, 0))) AS claimed_arb,
  MIN(claimed_at) AS first_claim, MAX(claimed_at) AS last_claim,
  COUNTIF(claimed_at < '2023-03-23') AS claimed_before_open,
  (SELECT COUNT(DISTINCT w.address) FROM `arb-airdrop-retention-7421.arb_airdrop.weekly_activity` AS w
   LEFT JOIN `arb-airdrop-retention-7421.arb_airdrop.rewards` AS r USING (address)
   WHERE w.ok_claim_txs > 0 AND r.address IS NULL) AS non_eligible_callers
FROM `arb-airdrop-retention-7421.arb_airdrop.users`;
