-- Stage 5: how many claimers share one ARB receiver? Shows where exchanges start.
SELECT CASE WHEN n = 1 THEN 'a) 1' WHEN n < 10 THEN 'b) 2-9' WHEN n < 20 THEN 'c) 10-19'
    WHEN n < 50 THEN 'd) 20-49' WHEN n < 100 THEN 'e) 50-99' WHEN n <= 500 THEN 'f) 100-500' ELSE 'g) 500+' END AS senders_per_receiver,
  COUNT(*) AS receivers, SUM(n) AS claimers, MAX(n) AS largest
FROM (SELECT receiver, COUNT(DISTINCT address) AS n FROM `arb-airdrop-retention-7421.arb_airdrop.arb_collection` GROUP BY receiver)
GROUP BY 1 ORDER BY 1;
