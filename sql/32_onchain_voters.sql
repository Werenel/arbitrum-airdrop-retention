-- Stage 4: who voted on-chain in 2023? Successful direct calls to the governors.
-- Addresses: https://docs.arbitrum.foundation/deployment-addresses
-- Votes on Snapshot happen outside the network and are not visible here.
WITH calls AS (
  SELECT from_address AS address, to_address, COUNT(*) AS txs
  FROM `bigquery-public-data.goog_blockchain_arbitrum_one_us.receipts`
  WHERE block_timestamp >= '2023-03-23' AND block_timestamp < '2024-01-01'
    AND status = 1
    AND to_address IN (
      '0xf07ded9dc292157749b6fd268e37df6ea38395b9', -- Core Governor
      '0x789fc99093b09ad01c34dc7251d0c89ce743e5a4', -- Treasury Governor
      '0x8a1cda8dee421cd06023470608605934c16a05a0', -- Nominee Election Governor
      '0x467923b9ae90bdb36ba88eca11604d45f13b712c') -- Member Election Governor
  GROUP BY 1, 2)
SELECT
  CASE WHEN u.claimed_at IS NOT NULL THEN 'claimer' WHEN u.is_eligible THEN 'eligible, not claimed'
       ELSE 'no reward' END AS address_group,
  COUNT(DISTINCT c.address) AS voters, SUM(c.txs) AS calls,
  COUNT(DISTINCT IF(c.to_address IN ('0xf07ded9dc292157749b6fd268e37df6ea38395b9',
    '0x789fc99093b09ad01c34dc7251d0c89ce743e5a4'), c.address, NULL)) AS proposal_voters
FROM calls AS c LEFT JOIN `arb-airdrop-retention-7421.arb_airdrop.users` AS u USING (address)
GROUP BY 1 ORDER BY voters DESC;
