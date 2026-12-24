-- Stage 2: share of claimers active in each week around the claim, by reward size.
-- Only addresses that claimed in the first calendar week, so every group is
-- followed over the same weeks.
WITH base AS (
  SELECT address, claim_week,
    CASE WHEN reward_arb < 1000 THEN '1) 625-875' WHEN reward_arb < 2000 THEN '2) 1,125-1,875'
         WHEN reward_arb < 4000 THEN '3) 2,000-3,750' ELSE '4) 4,000-10,250' END AS reward_group
  FROM `arb-airdrop-retention-7421.arb_airdrop.claimer_retention` WHERE claim_week = '2023-03-20'),
sizes AS (SELECT reward_group, COUNT(*) AS claimers FROM base GROUP BY reward_group)
SELECT b.reward_group, DATE_DIFF(w.week, b.claim_week, DAY) / 7 AS k,
  ANY_VALUE(s.claimers) AS claimers, COUNT(*) AS active
FROM base AS b
JOIN sizes AS s USING (reward_group)
JOIN `arb-airdrop-retention-7421.arb_airdrop.weekly_activity` AS w USING (address)
WHERE w.ok_txs - IFNULL(w.ok_claim_txs, 0) > 0
GROUP BY reward_group, k ORDER BY reward_group, k;
