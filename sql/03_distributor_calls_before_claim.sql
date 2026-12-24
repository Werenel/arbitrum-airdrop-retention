-- Stage 1: when was the recipient list loaded into the distributor?
-- Calls to the contract before claiming opened on 2023-03-23.
SELECT
  DATE(block_timestamp) AS day,
  status,
  COUNT(*) AS txs,
  COUNT(DISTINCT from_address) AS senders
FROM `bigquery-public-data.goog_blockchain_arbitrum_one_us.receipts`
WHERE block_timestamp >= '2023-02-06'
  AND block_timestamp < '2023-03-23'
  AND to_address = '0x67a24ce4321ab3af51c2d0a4801c3e111d88c9d9'
GROUP BY day, status
ORDER BY day, status;
