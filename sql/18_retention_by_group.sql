-- Stage 2: retention of claimers, total and by reward size and claim timing.
WITH b AS (
  SELECT *,
    CASE WHEN reward_arb < 1000 THEN '1) 625-875' WHEN reward_arb < 2000 THEN '2) 1,125-1,875'
         WHEN reward_arb < 4000 THEN '3) 2,000-3,750' ELSE '4) 4,000-10,250' END AS reward_group,
    CASE WHEN claimed_at < '2023-03-24 13:00:00' THEN '1) first 24 hours'
         WHEN claimed_at < '2023-03-30 13:00:00' THEN '2) days 2-7'
         WHEN claimed_at < '2023-04-23' THEN '3) rest of month 1' ELSE '4) later' END AS claim_timing
  FROM `arb-airdrop-retention-7421.arb_airdrop.claimer_retention` WHERE has_followup)
SELECT cut, segment, COUNT(*) AS claimers,
  COUNTIF(active_weeks_14_17 >= 1) AS retained, COUNTIF(active_weeks_14_17 >= 2) AS retained_strict,
  COUNTIF(active_weeks_before_4 >= 1) AS active_4w_before_claim,
  COUNTIF(active_weeks_after = 0) AS never_active_after_claim_week,
  SUM(reward_arb) AS reward_arb, SUM(IF(active_weeks_14_17 >= 1, reward_arb, 0)) AS reward_arb_retained
FROM b, UNNEST([STRUCT('total' AS cut, 'all' AS segment), ('reward', reward_group),
  ('timing', claim_timing), ('tier', FORMAT('%05d', CAST(reward_arb AS INT64)))])
GROUP BY cut, segment ORDER BY cut, segment;
