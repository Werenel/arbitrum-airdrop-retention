-- Independent check of the claimed total: tokens left in the distributor when it was
-- closed. Transaction hash: https://docs.arbitrum.foundation/deployment-addresses
SELECT
  block_timestamp, log_index, address,
  ARRAY_TO_STRING(topics, ' ') AS topics, data
FROM `bigquery-public-data.goog_blockchain_arbitrum_one_us.logs`
WHERE block_timestamp >= '2023-09-23'
  AND block_timestamp < '2023-09-27'
  AND transaction_hash = '0xa2477f2f1d7824501520a88b50835ad283e7472e0fa5e67005452528bf740175'
ORDER BY log_index;
