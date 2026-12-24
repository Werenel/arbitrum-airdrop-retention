-- Stage 0: is the 2023 data complete? Rows and days covered per month.
-- Reads only block_timestamp to stay cheap (adding `status` doubles the bytes).
SELECT
  FORMAT_TIMESTAMP('%Y-%m', block_timestamp) AS month,
  COUNT(*) AS txs,
  COUNT(DISTINCT DATE(block_timestamp)) AS days_with_data,
  COUNT(DISTINCT TIMESTAMP_TRUNC(block_timestamp, HOUR)) AS hours_with_data
FROM `bigquery-public-data.goog_blockchain_arbitrum_one_us.receipts`
WHERE block_timestamp >= '2023-01-01'
  AND block_timestamp < '2024-01-01'
GROUP BY month
ORDER BY month;
