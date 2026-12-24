-- Stage 4: money per address. Reward in USD at the daily average ARB price on the
-- claim day; fees in USD at the average ETH price of the week.
-- Post = 41 weeks from the claim opening week to the end of 2023.
-- Pre = 27 weeks up to 2023-03-12, before the announcement.
CREATE OR REPLACE TABLE `arb-airdrop-retention-7421.arb_airdrop.address_value` AS
WITH eth AS (
  SELECT DATE_TRUNC(day, WEEK(MONDAY)) AS week, AVG(vwap_usd) AS eth_usd
  FROM `arb-airdrop-retention-7421.arb_airdrop.prices_daily` WHERE asset = 'ETH' GROUP BY week),
fees AS (
  SELECT w.address,
    SUM(IF(w.week >= '2023-03-20', w.fee_eth, 0)) AS post_fee_eth,
    SUM(IF(w.week >= '2023-03-20', w.fee_eth * e.eth_usd, 0)) AS post_fee_usd,
    SUM(IF(w.week <= '2023-03-06', w.fee_eth * e.eth_usd, 0)) AS pre_fee_usd,
    -- First 10 weeks cover the claim rush and the AIDOGE airdrop.
    SUM(IF(w.week BETWEEN '2023-03-20' AND '2023-05-22', w.fee_eth * e.eth_usd, 0)) AS rush_fee_usd
  FROM `arb-airdrop-retention-7421.arb_airdrop.weekly_activity` AS w JOIN eth AS e USING (week)
  GROUP BY w.address)
SELECT u.address, u.is_eligible, u.reward_arb, u.claimed_at IS NOT NULL AS claimed,
  IF(u.claimed_at IS NOT NULL, u.reward_arb * a.vwap_usd, 0) AS reward_usd,
  IFNULL(f.post_fee_eth, 0) AS post_fee_eth, IFNULL(f.post_fee_usd, 0) AS post_fee_usd,
  IFNULL(f.pre_fee_usd, 0) AS pre_fee_usd, IFNULL(f.rush_fee_usd, 0) AS rush_fee_usd
FROM `arb-airdrop-retention-7421.arb_airdrop.users` AS u
LEFT JOIN fees AS f USING (address)
LEFT JOIN `arb-airdrop-retention-7421.arb_airdrop.prices_daily` AS a ON a.asset = 'ARB' AND a.day = DATE(u.claimed_at)
WHERE u.is_eligible OR u.first_week < '2023-02-06';
