-- Stage 2: is it the reward or earlier activity? Retention by reward size inside
-- groups with the same number of active weeks in the 4 weeks before the claim.
SELECT
  active_weeks_before_4,
  CASE WHEN reward_arb < 1000 THEN '1) 625-875' WHEN reward_arb < 2000 THEN '2) 1,125-1,875'
       WHEN reward_arb < 4000 THEN '3) 2,000-3,750' ELSE '4) 4,000-10,250' END AS reward_group,
  COUNT(*) AS claimers,
  COUNTIF(active_weeks_14_17 >= 1) AS retained,
  COUNTIF(active_weeks_14_17 >= 2) AS retained_strict,
  ROUND(AVG(active_weeks_before), 2) AS avg_active_weeks_before
FROM `arb-airdrop-retention-7421.arb_airdrop.claimer_retention`
WHERE has_followup
GROUP BY 1, 2 ORDER BY 1, 2;
