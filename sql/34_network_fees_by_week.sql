-- Stage 4: fees paid by all senders in the network, per week.
SELECT week, SUM(fee_eth) AS fee_eth
FROM `arb-airdrop-retention-7421.arb_airdrop.weekly_activity` GROUP BY week ORDER BY week;
