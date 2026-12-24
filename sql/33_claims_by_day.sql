-- Stage 4: ARB claimed per day. With data/prices_daily.csv it lets us recompute
-- the cost outside BigQuery. followup_* covers claimers with a full weeks 14-17 window.
SELECT DATE(u.claimed_at) AS day, COUNT(*) AS claimers, SUM(u.reward_arb) AS reward_arb,
  COUNTIF(c.has_followup) AS followup_claimers,
  SUM(IF(c.has_followup, u.reward_arb, 0)) AS followup_arb,
  COUNTIF(c.has_followup AND c.active_weeks_14_17 >= 1) AS retained
FROM `arb-airdrop-retention-7421.arb_airdrop.users` AS u JOIN `arb-airdrop-retention-7421.arb_airdrop.claimer_retention` AS c USING (address)
GROUP BY day ORDER BY day;
