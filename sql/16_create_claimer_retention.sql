-- Stage 2: one row per claimer with retention flags.
-- Week 0 is the calendar week of the claim. The claim itself is not activity.
-- Weeks 14-17 must fit into the data, so later claimers get has_followup = FALSE.
CREATE OR REPLACE TABLE `arb-airdrop-retention-7421.arb_airdrop.claimer_retention` AS
SELECT
  u.address,
  ANY_VALUE(u.reward_arb) AS reward_arb,
  ANY_VALUE(u.claimed_at) AS claimed_at,
  ANY_VALUE(c.claim_week) AS claim_week,
  ANY_VALUE(DATE_ADD(c.claim_week, INTERVAL 17 WEEK) <= '2023-12-25') AS has_followup,
  COUNTIF(k BETWEEN 14 AND 17 AND active) AS active_weeks_14_17,
  COUNTIF(k BETWEEN -4 AND -1 AND active) AS active_weeks_before_4,
  COUNTIF(k < 0 AND active) AS active_weeks_before,
  COUNTIF(k >= 1 AND active) AS active_weeks_after,
  MAX(IF(active, k, NULL)) AS last_active_k
FROM `arb-airdrop-retention-7421.arb_airdrop.users` AS u
CROSS JOIN UNNEST([STRUCT(DATE_TRUNC(DATE(u.claimed_at), WEEK(MONDAY)) AS claim_week)]) AS c
LEFT JOIN (
  SELECT address, week, ok_txs - IFNULL(ok_claim_txs, 0) > 0 AS active
  FROM `arb-airdrop-retention-7421.arb_airdrop.weekly_activity`) AS w USING (address)
CROSS JOIN UNNEST([DATE_DIFF(w.week, c.claim_week, DAY) / 7]) AS k
WHERE u.claimed_at IS NOT NULL
GROUP BY u.address;
