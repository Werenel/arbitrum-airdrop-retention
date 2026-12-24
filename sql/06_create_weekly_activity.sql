-- Stage 1: one row per sender address and week (Monday start), 69 full weeks.
-- Rare counters are NULL instead of 0 to save storage (free tier: 10 GB).
-- Not partitioned on purpose: the sandbox deletes partitions older than 60 days.
-- Excluded: 0x...0a4b05, the network's own sender of one system tx per block.
CREATE OR REPLACE TABLE `arb-airdrop-retention-7421.arb_airdrop.weekly_activity`
CLUSTER BY address AS
SELECT
  from_address AS address,
  DATE_TRUNC(DATE(block_timestamp), WEEK(MONDAY)) AS week,
  COUNTIF(status = 1) AS ok_txs,
  NULLIF(COUNTIF(status = 0), 0) AS failed_txs,
  NULLIF(COUNTIF(status = 1
    AND to_address = '0x67a24ce4321ab3af51c2d0a4801c3e111d88c9d9'), 0) AS ok_claim_txs,
  MIN(IF(status = 1
    AND to_address = '0x67a24ce4321ab3af51c2d0a4801c3e111d88c9d9',
    block_timestamp, NULL)) AS claimed_at,
  COUNT(DISTINCT IF(status = 1, DATE(block_timestamp), NULL)) AS active_days,
  COUNT(DISTINCT IF(status = 1, to_address, NULL)) AS distinct_receivers,
  -- Failed transactions also pay a fee, so they are included.
  SUM(CAST(gas_used AS FLOAT64) * CAST(effective_gas_price AS FLOAT64)) / 1e18 AS fee_eth
FROM `bigquery-public-data.goog_blockchain_arbitrum_one_us.receipts`
WHERE block_timestamp >= '2022-09-05'
  AND block_timestamp < '2024-01-01'
  AND from_address != '0x00000000000000000000000000000000000a4b05'
GROUP BY address, week;
