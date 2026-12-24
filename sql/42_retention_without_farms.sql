-- Stage 5: claimer retention and money, suspected farms against the rest.
SELECT
  CASE WHEN f.behaviour_size >= 10 AND f.collection_size >= 10 THEN '1) both signs'
       WHEN f.behaviour_size >= 10 THEN '2) same behaviour only'
       WHEN f.collection_size >= 10 THEN '3) token collection only' ELSE '4) no farm sign' END AS farm_sign,
  COUNT(*) AS claimers, COUNTIF(c.active_weeks_14_17 >= 1) AS retained,
  COUNTIF(c.active_weeks_14_17 >= 2) AS retained_strict,
  ROUND(SUM(f.reward_usd)) AS reward_usd, ROUND(AVG(f.reward_arb)) AS avg_reward_arb
FROM `arb-airdrop-retention-7421.arb_airdrop.claimer_retention` AS c JOIN `arb-airdrop-retention-7421.arb_airdrop.farm_flags` AS f USING (address)
WHERE c.has_followup GROUP BY 1 ORDER BY 1;
