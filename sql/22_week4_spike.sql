-- Stage 2: why were 78% of first-week claimers active in the week of 2023-04-17?
-- Top contracts called by claimers that week (contracts only, no user lists).
SELECT r.to_address, COUNT(DISTINCT r.from_address) AS claimers, COUNT(*) AS ok_txs,
  MIN(r.block_timestamp) AS first_call
FROM `bigquery-public-data.goog_blockchain_arbitrum_one_us.receipts` AS r
JOIN `arb-airdrop-retention-7421.arb_airdrop.claimer_retention` AS c ON c.address = r.from_address
WHERE r.block_timestamp >= '2023-04-17' AND r.block_timestamp < '2023-04-24'
  AND r.status = 1 AND c.claim_week = '2023-03-20'
GROUP BY r.to_address ORDER BY claimers DESC LIMIT 8;
