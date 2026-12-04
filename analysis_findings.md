# Analysis Findings: Café Sales 2023

Script: `05_analysis.sql`. All queries run on `cafe_sales_final` (9,974 cleaned transactions).

> ⚠️ **Synthetic data:** this Kaggle dataset is artificially generated. Sales are spread unusually evenly across items, months, weekdays, payment methods and locations, so treat these findings as a **demonstration of the method** rather than real customer behaviour.

---

## 1. Headline KPIs
| KPI | Value | What it means |
|---|---|---|
| Transactions | 9,974 | About 27 sales a day |
| Items sold | 30,170 | About 3 items per order |
| Revenue | £89,042 | Total for the year |
| Average order value | **£8.93** | What a typical customer spends |

## 2. Best sellers: popularity vs revenue
| Item | Units sold | Rank | Revenue | Rank |
|---|---|---|---|---|
| Coffee | 3,904 | **1** | £7,808 | **6** |
| Salad | 3,819 | 2 | £19,095 | **1** |
| Tea | 3,650 | 3 | £5,475 | 7 |
| Cookie | 3,598 | 4 | £3,598 | 8 |
| Juice | 3,505 | 5 | £10,515 | 4 |
| Cake | 3,468 | 6 | £10,404 | 5 |
| Sandwich | 3,429 | 7 | £13,716 | 2 |
| Smoothie | 3,336 | 8 | £13,344 | 3 |

*Excludes the "Juice/Cake" (757 units, £2,271) and "Sandwich/Smoothie" (704 units, £2,816) groups, where the exact item couldn't be recovered during cleaning.*

**Key finding:** the most popular item isn't the most valuable. Coffee sells the most units but ranks 6th by revenue (£2 each). Salad brings in **21% of all revenue** (£5 each).

## 3. Monthly trend
- Highest month: **June** (£7,353). Lowest total: **February** (£6,644).
- February only looks lowest because it has fewer days. Per day, it's £237 vs June's £245, and January (£234/day) is actually lower.
- Every month falls between about **£230 and £245 per day**, so there is no seasonal pattern.

*460 transactions with no recorded date are excluded from time-based analysis.*

## 4. Day of week
| | Day | Transactions | Avg order value |
|---|---|---|---|
| Busiest | Friday | 1,383 | £8.92 |
| Quietest | Tuesday | 1,308 | **£9.20** (highest of the week) |

Tuesday has the fewest customers but the biggest orders. The gap between the busiest and quietest day is small (about 6%).

## 5. Location and payment method
| Location | Transactions | Avg order value |
|---|---|---|
| In-store | 3,006 | £9.03 |
| Takeaway | 3,016 | £8.80 |
| Unknown | 3,952 | £8.94 |

| Payment | Transactions | Avg order value |
|---|---|---|
| Cash | 2,254 | £9.05 |
| Credit Card | 2,268 | £9.01 |
| Digital Wallet | 2,284 | £8.93 |
| Unknown | 3,168 | £8.77 |

- In-store customers spend about 23p more per order than takeaway customers. Location is unknown for 40% of transactions, so this is based on the remaining 60%.
- Payment methods show no meaningful difference.

---

## 💡 Top 3 insights and recommended actions

**1. Tuesday is the quietest day (1,308 sales) but has the highest spend per order (£9.20)**
→ Run a targeted offer to bring in new Tuesday customers (e.g. "bring a friend, 2nd coffee half price") rather than a blanket discount, which would lower the spend from existing customers. Test it for 4 weeks and compare.

**2. The average order is £8.93, about 3 items per order**
→ Train staff to offer a £1 cookie with every order. Even if only 1 in 3 customers says yes, that's about **+3.7% revenue (around £3,300 a year)** with no new customers.

**3. Salad brings in 21% of revenue (£19,095), while Coffee is the most popular item but only 6th by revenue**
→ Keep Salad prominent on the menu and always in stock. Use Coffee as a hook in bundles (e.g. Coffee + Sandwich deal) to grow the order size.
