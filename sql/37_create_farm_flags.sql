-- Stage 5: farm flags. Kept only in the private dataset: no address lists are published.
-- Behaviour group: 10+ addresses with exactly the same (day, contract) pairs before
-- the snapshot, over at least 3 days and 3 contracts, so a chance match is unlikely.
-- Collection group: 10-500 claimers sent ARB to the same receiver in the first week.
-- Receivers with more senders are treated as exchanges or services, not farms.
CREATE OR REPLACE TABLE `arb-airdrop-retention-7421.arb_airdrop.farm_flags` AS
WITH sig AS (
  SELECT address, COUNT(*) OVER (PARTITION BY signature) AS behaviour_size, signature
  FROM `arb-airdrop-retention-7421.arb_airdrop.behaviour_signature`
  WHERE n_days >= 3 AND n_contracts >= 3 AND n_pairs >= 5),
rec AS (
  SELECT receiver, COUNT(DISTINCT address) AS senders
  FROM `arb-airdrop-retention-7421.arb_airdrop.arb_collection` GROUP BY receiver),
col AS (
  SELECT c.address, MAX(IF(r.senders BETWEEN 10 AND 500, r.senders, 0)) AS collection_size,
    ARRAY_AGG(IF(r.senders BETWEEN 10 AND 500, c.receiver, NULL) IGNORE NULLS
      ORDER BY r.senders DESC LIMIT 1)[SAFE_OFFSET(0)] AS receiver
  FROM `arb-airdrop-retention-7421.arb_airdrop.arb_collection` AS c JOIN rec AS r USING (receiver) GROUP BY c.address)
SELECT v.address, v.is_eligible, v.claimed, v.reward_arb, v.reward_usd,
  IFNULL(s.behaviour_size, 0) AS behaviour_size, s.signature,
  IFNULL(c.collection_size, 0) AS collection_size, c.receiver,
  c.address IS NOT NULL AS sent_arb_directly
FROM `arb-airdrop-retention-7421.arb_airdrop.address_value` AS v
LEFT JOIN sig AS s USING (address) LEFT JOIN col AS c USING (address);
