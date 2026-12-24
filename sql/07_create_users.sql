-- Stage 1: one row per address: every sender in the period plus every eligible address.
-- first_week is the first week seen since 2022-09-05, not the true first use.
-- Claiming was open from 2023-03-23 13:00 UTC until the contract was closed at
-- 2023-09-25 02:20:03 UTC (sql/13, sql/14). A successful call outside that window
-- is not a claim: before it only read functions work, after it the contract is gone.
CREATE OR REPLACE TABLE `arb-airdrop-retention-7421.arb_airdrop.users`
CLUSTER BY address AS
WITH opening_week AS (
  -- Exact first call after opening, for addresses that also called before it.
  SELECT from_address AS address, MIN(block_timestamp) AS claimed_at
  FROM `bigquery-public-data.goog_blockchain_arbitrum_one_us.receipts`
  WHERE block_timestamp >= '2023-03-23 13:00:00'
    AND block_timestamp < '2023-03-27'
    AND to_address = '0x67a24ce4321ab3af51c2d0a4801c3e111d88c9d9'
    AND status = 1
  GROUP BY address
),
a AS (
  SELECT
    address,
    MIN(IF(ok_txs > 0, week, NULL)) AS first_week,
    MAX(IF(ok_txs > 0, week, NULL)) AS last_week,
    COUNTIF(ok_txs > 0) AS active_weeks,
    SUM(ok_txs) AS ok_txs,
    SUM(fee_eth) AS fee_eth,
    MIN(IF(claimed_at >= '2023-03-23 13:00:00'
           AND claimed_at < '2023-09-25 02:20:03', claimed_at, NULL)) AS claimed_at
  FROM `arb-airdrop-retention-7421.arb_airdrop.weekly_activity`
  GROUP BY address
)
SELECT
  address, a.first_week, a.last_week, a.active_weeks, a.ok_txs, a.fee_eth,
  r.reward_arb,
  r.address IS NOT NULL AS is_eligible,
  -- Only eligible addresses can claim; other successful calls are admin calls.
  IF(r.address IS NOT NULL,
     LEAST(IFNULL(a.claimed_at, o.claimed_at), IFNULL(o.claimed_at, a.claimed_at)),
     NULL) AS claimed_at
FROM a
FULL OUTER JOIN `arb-airdrop-retention-7421.arb_airdrop.rewards` AS r USING (address)
LEFT JOIN opening_week AS o USING (address);
