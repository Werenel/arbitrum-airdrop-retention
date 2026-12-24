-- Stage 5: where did claimers send ARB in the first week? Direct transfer() calls
-- to the ARB token; the receiver is read from the call data.
CREATE OR REPLACE TABLE `arb-airdrop-retention-7421.arb_airdrop.arb_collection` AS
SELECT t.from_address AS address, CONCAT('0x', SUBSTR(t.input, 35, 40)) AS receiver,
  COUNT(*) AS transfers
FROM `bigquery-public-data.goog_blockchain_arbitrum_one_us.transactions` AS t
JOIN `arb-airdrop-retention-7421.arb_airdrop.users` AS u ON u.address = t.from_address
WHERE t.block_timestamp >= '2023-03-23' AND t.block_timestamp < '2023-03-30'
  AND t.to_address = '0x912ce59144191c1204e64559fe8253a0e49e6548'
  AND STARTS_WITH(t.input, '0xa9059cbb')
  AND u.claimed_at IS NOT NULL
GROUP BY 1, 2;
