-- How much of the activity comes from very heavy senders (bots, exchanges, services)?
SELECT
  CASE WHEN max_week >= 5000 THEN '5000+' WHEN max_week >= 1000 THEN '1000-4999'
       WHEN max_week >= 100 THEN '100-999' ELSE '<100' END AS max_txs_in_a_week,
  COUNT(*) AS addresses, COUNTIF(is_eligible) AS eligible,
  SUM(txs) AS ok_txs, ROUND(SUM(fee)) AS fee_eth
FROM (
  SELECT w.address, MAX(w.ok_txs) AS max_week, SUM(w.ok_txs) AS txs,
         SUM(w.fee_eth) AS fee, ANY_VALUE(u.is_eligible) AS is_eligible
  FROM `arb-airdrop-retention-7421.arb_airdrop.weekly_activity` AS w
  JOIN `arb-airdrop-retention-7421.arb_airdrop.users` AS u USING (address)
  GROUP BY w.address)
GROUP BY 1 ORDER BY addresses DESC;
