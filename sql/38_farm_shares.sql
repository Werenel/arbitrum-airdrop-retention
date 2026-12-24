-- Stage 5: how much of the airdrop went to suspected farms, by group size limit.
SELECT min_size, COUNTIF(is_eligible) AS eligible, COUNTIF(claimed) AS claimers,
  ROUND(SUM(reward_usd)) AS reward_usd,
  COUNTIF(claimed AND behaviour_size >= min_size) AS by_behaviour,
  COUNTIF(claimed AND collection_size >= min_size) AS by_collection,
  COUNTIF(claimed AND behaviour_size >= min_size AND collection_size >= min_size) AS by_both,
  COUNTIF(claimed AND (behaviour_size >= min_size OR collection_size >= min_size)) AS by_any,
  ROUND(SUM(IF(behaviour_size >= min_size, reward_usd, 0))) AS usd_behaviour,
  ROUND(SUM(IF(collection_size >= min_size, reward_usd, 0))) AS usd_collection,
  ROUND(SUM(IF(behaviour_size >= min_size OR collection_size >= min_size, reward_usd, 0))) AS usd_any,
  COUNTIF(claimed AND sent_arb_directly) AS sent_arb_directly,
  COUNTIF(NOT is_eligible) AS not_eligible,
  COUNTIF(NOT is_eligible AND behaviour_size >= min_size) AS not_eligible_by_behaviour
FROM `arb-airdrop-retention-7421.arb_airdrop.farm_flags` CROSS JOIN UNNEST([10, 20, 50]) AS min_size
GROUP BY min_size ORDER BY min_size;
