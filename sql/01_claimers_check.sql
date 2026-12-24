-- Stage 0: how many addresses called the ARB distributor, split by success?
-- Expected: successful senders below 625,143 eligible addresses.
-- receipts is used instead of transactions because only receipts has `status`.
-- Address verified: https://docs.arbitrum.foundation/deployment-addresses
SELECT
  status,
  COUNT(*) AS txs,
  COUNT(DISTINCT from_address) AS senders
FROM `bigquery-public-data.goog_blockchain_arbitrum_one_us.receipts`
WHERE block_timestamp >= '2023-03-23'
  AND block_timestamp < '2023-09-25'
  AND to_address = '0x67a24ce4321ab3af51c2d0a4801c3e111d88c9d9'
GROUP BY status;
