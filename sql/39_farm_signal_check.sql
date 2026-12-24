-- Stage 5: are behaviour groups real? If one owner runs a group, its addresses should
-- send ARB to one receiver far more often than unrelated addresses do.
WITH f AS (
  SELECT f.signature, f.behaviour_size, a.address, a.receiver
  FROM `arb-airdrop-retention-7421.arb_airdrop.farm_flags` AS f JOIN `arb-airdrop-retention-7421.arb_airdrop.arb_collection` AS a USING (address)
  WHERE f.claimed AND f.behaviour_size >= 10),
g AS (
  SELECT signature, COUNT(DISTINCT address) AS senders FROM f GROUP BY signature HAVING senders >= 5),
top AS (
  SELECT signature, MAX(n) AS same_receiver FROM (
    SELECT signature, receiver, COUNT(DISTINCT address) AS n FROM f GROUP BY 1, 2) GROUP BY 1)
SELECT COUNT(*) AS groups_checked, SUM(senders) AS addresses,
  COUNTIF(same_receiver / senders >= 0.5) AS groups_with_common_receiver,
  SUM(same_receiver) AS addresses_to_main_receiver
FROM g JOIN top USING (signature);
