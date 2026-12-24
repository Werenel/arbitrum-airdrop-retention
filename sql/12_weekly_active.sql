-- Active addresses per week, split by group. Active = at least one successful tx
-- other than the claim itself.
SELECT
  w.week, COUNT(*) AS active_addresses,
  COUNTIF(u.claimed_at IS NOT NULL) AS active_claimers,
  COUNTIF(u.is_eligible AND u.claimed_at IS NULL) AS active_eligible_not_claimed,
  COUNTIF(NOT u.is_eligible) AS active_not_eligible,
  COUNTIF(u.first_week = w.week) AS first_seen_this_week,
  SUM(w.ok_txs) AS ok_txs, ROUND(SUM(w.fee_eth), 2) AS fee_eth
FROM `arb-airdrop-retention-7421.arb_airdrop.weekly_activity` AS w
JOIN `arb-airdrop-retention-7421.arb_airdrop.users` AS u USING (address)
WHERE w.ok_txs - IFNULL(w.ok_claim_txs, 0) > 0
GROUP BY w.week ORDER BY w.week;
