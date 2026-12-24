-- Stage 1: which events did the distributor emit while the list was loaded?
-- topics[0] is the event signature hash, topics[1] the indexed address.
SELECT
  DATE(block_timestamp) AS day,
  topics[SAFE_OFFSET(0)] AS event_hash,
  ARRAY_LENGTH(topics) AS n_topics,
  COUNT(*) AS events,
  COUNT(DISTINCT topics[SAFE_OFFSET(1)]) AS addresses,
  MIN(data) AS min_data,
  MAX(data) AS max_data
FROM `bigquery-public-data.goog_blockchain_arbitrum_one_us.logs`
WHERE block_timestamp >= '2023-03-16'
  AND block_timestamp < '2023-03-17'
  AND address = '0x67a24ce4321ab3af51c2d0a4801c3e111d88c9d9'
GROUP BY day, event_hash, n_topics
ORDER BY events DESC;
