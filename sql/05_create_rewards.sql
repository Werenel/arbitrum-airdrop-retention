-- Stage 1: one row per eligible address with its ARB reward.
-- Source: the CanClaim events emitted on 2023-03-16 when the list was loaded.
-- The amount is a 256-bit hex number; it is parsed in two 15-digit parts
-- because it does not fit into INT64.
CREATE OR REPLACE TABLE `arb-airdrop-retention-7421.arb_airdrop.rewards`
CLUSTER BY address AS
SELECT
  CONCAT('0x', SUBSTR(topics[SAFE_OFFSET(1)], 27)) AS address,
  CAST(
    (CAST(CAST(CONCAT('0x', SUBSTR(data, -30, 15)) AS INT64) AS BIGNUMERIC) * 1152921504606846976
     + CAST(CAST(CONCAT('0x', SUBSTR(data, -15)) AS INT64) AS BIGNUMERIC))
    / 1000000000000000000 AS FLOAT64) AS reward_arb
FROM `bigquery-public-data.goog_blockchain_arbitrum_one_us.logs`
WHERE block_timestamp >= '2023-03-16'
  AND block_timestamp < '2023-03-17'
  AND address = '0x67a24ce4321ab3af51c2d0a4801c3e111d88c9d9'
  AND topics[SAFE_OFFSET(0)] = '0x87aeeb9eda09a064caef63d00f62c15063631980bfc422ad7dd30c8a79f0cbb7';
