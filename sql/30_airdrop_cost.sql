-- Stage 4: what the airdrop cost and what all claimers paid in fees.
SELECT
  CASE WHEN reward_arb < 1000 THEN '1) 625-875' WHEN reward_arb < 2000 THEN '2) 1,125-1,875'
       WHEN reward_arb < 4000 THEN '3) 2,000-3,750' ELSE '4) 4,000-10,250' END AS reward_group,
  COUNT(*) AS claimers, ROUND(SUM(reward_arb)) AS reward_arb, ROUND(SUM(reward_usd)) AS reward_usd,
  COUNTIF(reward_usd IS NULL) AS missing_price,
  ROUND(SUM(post_fee_usd)) AS post_fee_usd, ROUND(SUM(rush_fee_usd)) AS rush_fee_usd,
  ROUND(SUM(pre_fee_usd)) AS pre_fee_usd, ROUND(SUM(post_fee_eth), 1) AS post_fee_eth,
  ROUND(APPROX_QUANTILES(post_fee_usd, 100)[OFFSET(50)], 2) AS median_post_fee_usd,
  ROUND(APPROX_QUANTILES(post_fee_usd, 1000)[OFFSET(999)], 0) AS p999_post_fee_usd,
  COUNTIF(post_fee_usd * 0.3 >= reward_usd) AS paid_back_at_30pct
FROM `arb-airdrop-retention-7421.arb_airdrop.address_value` WHERE claimed
GROUP BY reward_group ORDER BY reward_group;
