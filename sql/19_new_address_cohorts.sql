-- Stage 2: retention of newly seen addresses by first week, same definition.
-- "New" means first seen since 2022-09-05, so the first cohorts include old users.
SELECT u.first_week, u.is_eligible, COUNT(*) AS addresses,
  COUNTIF(IFNULL(a.weeks, 0) >= 1) AS retained, COUNTIF(IFNULL(a.weeks, 0) >= 2) AS retained_strict
FROM `arb-airdrop-retention-7421.arb_airdrop.users` AS u
LEFT JOIN (
  SELECT w.address, COUNT(*) AS weeks
  FROM `arb-airdrop-retention-7421.arb_airdrop.weekly_activity` AS w JOIN `arb-airdrop-retention-7421.arb_airdrop.users` AS f USING (address)
  WHERE w.ok_txs - IFNULL(w.ok_claim_txs, 0) > 0
    AND DATE_DIFF(w.week, f.first_week, DAY) / 7 BETWEEN 14 AND 17
  GROUP BY w.address) AS a USING (address)
WHERE u.first_week <= DATE_SUB(DATE '2023-12-25', INTERVAL 17 WEEK)
GROUP BY 1, 2 ORDER BY 1, 2;
