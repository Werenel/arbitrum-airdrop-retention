# 🪂 Did the Arbitrum Airdrop Pay Off?

**Arbitrum gave away tokens worth $1.47B. Did the bonus keep users, and did they pay it back?**

- **It probably kept people active.** Four months later, 35% of addresses with a small reward were still active, against 17% of similar addresses without one. The plausible effect is 13 to 18 percentage points.
- **It did not pay for itself in fees.** Through December 2023, claimers paid $14.7M in network fees, about $1 for every $100 given away.

📊 **[Interactive dashboard on Tableau Public](https://public.tableau.com/app/profile/bohdan.chopovskyi/viz/DidtheArbitrumAirdropPayOff/ArbitrumAirdrop)**

🛠 **Tools:** SQL (BigQuery) · Python (Pandas, NumPy, Matplotlib) · Tableau

[![Tableau dashboard: key figures, weekly activity, retention by earlier activity, airdrop value and fees, retention by farm sign](images/05_dashboard.png)](https://public.tableau.com/app/profile/bohdan.chopovskyi/viz/DidtheArbitrumAirdropPayOff/ArbitrumAirdrop)

## ❓ The question

In March 2023 the Arbitrum network gave ARB tokens to 625,143 addresses. This project treats the airdrop as a bonus campaign, the kind that mobile apps, fintech, e-commerce and iGaming companies run, and asks:

1. Who stayed active, and who took the bonus and left?
2. Did the bonus keep more people than there would have been without it?
3. What did one retained user cost, and did fees cover it?
4. How much of the bonus went to account farms?

## 📌 Summary

| Metric | Value |
|---|---|
| 👥 Addresses that claimed | 582,955 of 625,143 (93.3%) |
| 🔁 Claimers active in month 4 | 42.2% (22.1% if two active weeks are required) |
| 🎯 Small rewards against similar addresses, month 4 | 35.0% against 16.8% |
| 📅 Same comparison, December 2023 | 23.3% against 11.0% |
| 💰 Market value of the claimed tokens | $1,467M |
| 🧾 Fees paid by claimers, 20 March to 31 December 2023 | $14.7M (1.0% of the value) |
| 📈 Cost of one extra retained address | $5,100 to $7,300 (rewards of 625–875 ARB) |
| 🤖 Claimers with a sign of account farming | 12.0%, with 8.2% of the value |

"Active in month 4" means at least one successful transaction in weeks 14 to 17 after the claim week. The claim itself does not count. Retention shares leave out 2,430 late claimers (0.4%), because their weeks 14 to 17 are outside the data.

## 📈 Key findings

### 1. Rewarded addresses stayed more active than similar ones

The groups are matched on activity before the announcement, so their lines move together there. In month 4, 35.0% of addresses with a small reward were active, against 16.8% of similar addresses without one. By December 2023 the gap was smaller: 23.3% against 11.0%.

![Weekly activity of rewarded addresses and similar addresses without a reward](images/03_rewarded_vs_control.png)

### 2. Earlier activity matters more than reward size

Addresses that were active in all four weeks before the claim stayed in 60–88% of cases. Addresses with no activity in those weeks stayed in 23–29% of cases, and a larger reward did not go with higher retention there.

![Retention by reward size and earlier activity](images/02_retention_by_reward_and_activity.png)

### 3. Fees did not cover the cost

Even the fees of the whole network, $57M over the same period, are 3.9% of the value given away. Fees are not the only possible goal of an airdrop. This project does not measure publicity, governance or long-term growth.

![Airdrop cost and fees](images/04_cost_vs_fees.png)

### 4. Farms do not explain the result

Two signs were used: ten or more addresses with exactly the same apps on the same days before the snapshot, and 10 to 500 claimers sending ARB to one address in the first week. Without these addresses the difference is 18.5 to 20.3 points instead of 18.2.

## ⚙️ How it works

1. **Data.** All user transactions on Arbitrum One from 5 September 2022 to 31 December 2023, from the BigQuery public dataset `goog_blockchain_arbitrum_one_us`. The result covers 12.3 million sending addresses.
2. **Rewards.** The recipient list and amounts come from events that the distributor contract emitted on 16 March 2023.
3. **Comparison group.** Addresses with 625–875 ARB were compared with addresses that got nothing but behaved alike before the airdrop was announced: active weeks and months, last active week, transactions, contracts used, fees, and activity in February 2023. Controls were weighted to match the rewarded group. A match was found for 83% of it.
4. **Placebo test.** The groups were also compared before the announcement, when there should be no difference. A first version failed this test with a gap of 8.1 points. After adding February activity, a gap of 1.5 points was left for the last week before the announcement. The low end of the 13–18 range takes the first version and subtracts its gap.
5. **Money.** Each reward is valued at the average ARB price on its claim day. Fees are converted at the weekly average ETH price.

### 🔬 Checks

- The claimed total was confirmed by the tokens left in the contract when it closed: the two figures differ by 0.01%.
- Retention, the effect and the cost were each calculated in two separate ways with matching results.
- Every hour of 2023 has data, and the weekly table has no duplicates.

## ⚠️ Limitations

- This is not a randomised test. The groups may differ in ways the data does not show, so the effect is an estimate, not proof.
- An address is not a person. One person can own many addresses, in both groups.
- The effect is measured for small rewards and may differ for large ones.
- Addresses without a reward may have left because others got one. That would make the effect look larger.
- The effect includes what came with the reward, such as the AIDOGE token airdrop in April 2023, which was open to ARB recipients.
- $1.47B is a market value, not money spent. Selling all the tokens at once would have brought less.
- The extra-fee estimate, about $9 per address, caps fees at $1,000 per address. Without the cap a few very active addresses dominate the average and no gain is visible.
- Farm signs are suspicions. One receiving address may belong to a service, and careful farms are missed. No address lists are published.

## 📚 Related work

- Messias, Yaish and Livshits, [Airdrops: Giving Money Away Is Harder Than It Seems](https://arxiv.org/abs/2312.02752). They find that short activity spikes on Arbitrum did not turn into lasting involvement. This project adds a comparison group and a cost per retained address.
- SixDegree, [Chapter 1: Retention](https://paragraph.com/@sixdegreelab-3/chapter-1-retention-a-review-by-sixdegree-of-airdrop-and-liquidity-mining) (September 2023). They counted recipients who made any transaction on the network in the fourth month and got 42% for Arbitrum. This project gets 42.2% with separate code and a slightly different window. They had no comparison group, so they did not estimate how much of it was due to the airdrop. The summary at the top of their article gives under 20% for the set of projects; the 42% comes from its section on Arbitrum.

## 💡 What this means

- **Judge a bonus by extra users, not by all who stayed.** 42% of claimers stayed, but part of them would have stayed anyway.
- **Do not count on a larger bonus to win back inactive users.** Among recipients with no recent activity, larger rewards did not go with higher retention.
- **Set the goal before the campaign.** Fees could not repay this one, so its value has to come from something else, and that needs its own metric.

## 📂 Repository

| Folder | Content |
|---|---|
| `sql/` | BigQuery queries in the order they were run, and `run_query.py`, which checks the size of a query before running it |
| `notebooks/` | Python scripts for the effect, costs, charts, dashboard tables and the Tableau workbook |
| `data/` | Saved query results used for every number above |
| `data/tableau/` | Small tables for the dashboard |
| `tableau/` | Dashboard workbook, `arbitrum_airdrop.twbx`. It opens in Tableau Public and is built by `notebooks/06_build_workbook.py` |
| `images/` | Charts and a picture of the dashboard |

The charts and calculations can be repeated from the saved results without BigQuery:

```
python -m venv .venv
.venv/Scripts/python -m pip install -r requirements.txt
.venv/Scripts/python notebooks/03_effect.py
.venv/Scripts/python notebooks/04_economics.py
.venv/Scripts/python notebooks/03_effect_chart.py
```

To rerun the queries, replace the project name in `sql/` with your own. All queries together read about 200 GB, which fits the free BigQuery tier.

**Sources:** BigQuery public blockchain data, [Arbitrum contract addresses](https://docs.arbitrum.foundation/deployment-addresses), Binance daily prices, [Arbitrum Token Flow Report](https://online.flippingbook.com/view/939461097/6).

---
👤 **Bohdan Chopovskyi** · [LinkedIn](https://www.linkedin.com/in/bohdan-chopovskyi-2b678242b) · [Tableau Public](https://public.tableau.com/app/profile/bohdan.chopovskyi/vizzes)
