-- Quality check: duplicates, gaps and odd values in weekly_activity.
SELECT
  COUNT(*) AS n_rows,
  COUNT(*) - COUNT(DISTINCT CONCAT(address, CAST(week AS STRING))) AS duplicate_rows,
  COUNT(DISTINCT address) AS addresses,
  COUNT(DISTINCT week) AS weeks,
  COUNTIF(address IS NULL OR LENGTH(address) != 42) AS bad_address,
  COUNTIF(fee_eth IS NULL) AS null_fee, COUNTIF(fee_eth = 0) AS zero_fee,
  COUNTIF(ok_txs = 0) AS weeks_with_only_failed,
  SUM(ok_txs) AS ok_txs, SUM(failed_txs) AS failed_txs,
  ROUND(SUM(fee_eth), 1) AS fee_eth, MAX(ok_txs) AS max_txs_one_address_week
FROM `arb-airdrop-retention-7421.arb_airdrop.weekly_activity`;
