-- Stage 3: one row per address active before the snapshot (2023-02-06).
-- Features use only weeks before the announcement of 2023-03-16. Outcomes use
-- calendar windows equal for everybody. All eligible addresses are kept, claimed or
-- not, because the decision to claim is itself a sign of being active.
CREATE OR REPLACE TABLE `arb-airdrop-retention-7421.arb_airdrop.comparison_base` AS
WITH w AS (
  SELECT address, week, ok_txs - IFNULL(ok_claim_txs, 0) AS txs,
         active_days, distinct_receivers, fee_eth
  FROM `arb-airdrop-retention-7421.arb_airdrop.weekly_activity`
  WHERE ok_txs - IFNULL(ok_claim_txs, 0) > 0
),
f AS (
  SELECT
    w.address,
    CASE WHEN ANY_VALUE(r.reward_arb) IS NULL THEN 'none'
         WHEN ANY_VALUE(r.reward_arb) < 1000 THEN 'low' ELSE 'higher' END AS reward_group,
    COUNTIF(week < '2023-02-06') AS pre_weeks,
    COUNT(DISTINCT IF(week < '2023-02-06', DATE_TRUNC(week, MONTH), NULL)) AS pre_months,
    SUM(IF(week < '2023-02-06', txs, 0)) AS pre_txs,
    SUM(IF(week < '2023-02-06', active_days, 0)) AS pre_days,
    SUM(IF(week < '2023-02-06', distinct_receivers, 0)) AS pre_receivers,
    SUM(IF(week < '2023-02-06', fee_eth, 0)) AS pre_fee_eth,
    MIN(week) AS first_week,
    DATE_DIFF(DATE '2023-02-06', MAX(IF(week < '2023-02-06', week, NULL)), DAY) / 7 AS weeks_since_last,
    -- After the snapshot, before the announcement: used for matching in version 2.
    COUNTIF(week BETWEEN '2023-02-06' AND '2023-02-27') AS feb_weeks,
    -- Placebo for version 1 (4 weeks) and for version 2 (the last clean week).
    COUNTIF(week BETWEEN '2023-02-13' AND '2023-03-06') AS placebo_weeks,
    COUNTIF(week = '2023-03-06') AS placebo_last_week,
    -- Main outcome: weeks 14-17 after claiming opened. Late: last 4 weeks of 2023.
    COUNTIF(week BETWEEN '2023-06-26' AND '2023-07-17') AS main_weeks,
    COUNTIF(week BETWEEN '2023-12-04' AND '2023-12-25') AS late_weeks
  FROM w LEFT JOIN `arb-airdrop-retention-7421.arb_airdrop.rewards` AS r USING (address)
  GROUP BY w.address
  HAVING pre_weeks > 0)
SELECT *,
  first_week >= '2022-10-03' AS new_since_oct,
  CASE WHEN pre_weeks <= 4 THEN pre_weeks WHEN pre_weeks <= 6 THEN 5
       WHEN pre_weeks <= 9 THEN 7 WHEN pre_weeks <= 14 THEN 10 ELSE 15 END AS weeks_bin,
  pre_months AS months_bin,
  CASE WHEN weeks_since_last <= 2 THEN 1 WHEN weeks_since_last <= 4 THEN 3
       WHEN weeks_since_last <= 8 THEN 5 WHEN weeks_since_last <= 13 THEN 9 ELSE 14 END AS recency_bin,
  CASE WHEN pre_txs <= 3 THEN 1 WHEN pre_txs <= 10 THEN 4 WHEN pre_txs <= 25 THEN 11
       WHEN pre_txs <= 100 THEN 26 ELSE 101 END AS txs_bin,
  CASE WHEN pre_receivers <= 4 THEN 1 WHEN pre_receivers <= 10 THEN 5
       WHEN pre_receivers <= 25 THEN 11 ELSE 26 END AS receivers_bin,
  CASE WHEN pre_fee_eth < 0.0005 THEN 0 WHEN pre_fee_eth < 0.001 THEN 1
       WHEN pre_fee_eth < 0.002 THEN 2 WHEN pre_fee_eth < 0.004 THEN 3
       WHEN pre_fee_eth < 0.01 THEN 4 ELSE 5 END AS fee_bin,
  feb_weeks AS feb_bin
FROM f;
