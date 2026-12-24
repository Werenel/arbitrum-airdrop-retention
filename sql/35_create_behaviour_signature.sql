-- Stage 5: behaviour fingerprint per address before the snapshot.
-- Same signature = the same set of (day, contract) pairs.
CREATE OR REPLACE TABLE `arb-airdrop-retention-7421.arb_airdrop.behaviour_signature` AS
WITH pairs AS (
  SELECT from_address AS address, DATE(block_timestamp) AS day, to_address
  FROM `bigquery-public-data.goog_blockchain_arbitrum_one_us.receipts`
  WHERE block_timestamp >= '2022-09-05' AND block_timestamp < '2023-02-06'
    AND status = 1
    AND from_address != '0x00000000000000000000000000000000000a4b05'
  GROUP BY 1, 2, 3)
SELECT address, COUNT(*) AS n_pairs, COUNT(DISTINCT day) AS n_days,
  COUNT(DISTINCT to_address) AS n_contracts,
  FARM_FINGERPRINT(STRING_AGG(CONCAT(CAST(day AS STRING), IFNULL(to_address, '-'))
    ORDER BY day, to_address LIMIT 500)) AS signature
FROM pairs GROUP BY address;
