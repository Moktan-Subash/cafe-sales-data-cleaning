# Café Sales 2023: What the Data Tells the Owner

> ⚠️ Note: this is a synthetic (computer-generated) practice dataset from Kaggle. Its patterns are unusually even, so treat this report as a demonstration of the method.

## The headline

**Your till records were missing £4,278.50 of sales (about 5% of 2023's takings). Once fixed, the café made £89,042.**

**Quickest win: offer a £1 cookie with every order. If just 1 in 3 customers say yes, that's about £3,300 more a year.**

## Three things to do

**1. The average order is £8.93, about 3 items.**
Train staff to offer a £1 cookie with every order. If 1 in 3 customers say yes, sales rise about 3.7% (around £3,300 a year), with no new costs.

**2. Salad brings in the most money: £19,095 a year (21% of sales). Coffee sells the most cups but earns only £7,808.**
Put Salad at the top of the menu board and never let it run out. Use Coffee to sell more food, for example "Coffee + Sandwich for £5.50".

**3. Tuesday is your quietest day (1,308 sales), but Tuesday customers spend the most: £9.20 per order on average.**
Bring more people in on Tuesdays with an offer like "bring a friend, 2nd coffee half price". Try it for 4 weeks and compare sales with the weeks before.

## 2023 at a glance

| Measure | 2023 |
| --- | --- |
| Revenue | £89,042 |
| Transactions | 9,974 (about 27 a day) |
| Average order | £8.93 |
| Items sold | 30,170 (about 3 per order) |

Sales were steady all year, at about £230–£245 a day every month.

📊 [Interactive dashboard (Tableau Public)](https://public.tableau.com/app/profile/subash.tamang7485/viz/CafeSales2023-SQLcleaningandanalysis/CafSales2023whatthedatatellstheowner)

## About this analysis

I cleaned 10,000 sales records in SQL, recovering 1,951 missing values with business rules instead of deleting them. Only 26 empty rows were removed. Full steps: [cleaning_log.md](cleaning_log.md) and [analysis_findings.md](analysis_findings.md).

With a real café's till data, the same steps would show that café's actual quiet days and best sellers.
