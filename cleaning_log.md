# Cleaning Log: Café Sales Data

Dataset: Dirty Cafe Sales (Kaggle), 10,000 rows, 8 columns
Tools: SQL (SQLite) in DBeaver

Working rule: the raw table (`raw_cafe_sales`) is never edited. All cleaning happens on a copy, so every step can be re-run from the original.

---

## Ticket 1: Profiling

### Starting size
- **10,000 rows.** Recorded so every later step can report how many rows it changed.

### Item
- 8 valid items: Coffee, Cake, Cookie, Salad, Smoothie, Sandwich, Juice, Tea
- 3 invalid values found with `SELECT DISTINCT`:

| Value | Rows |
|---|---|
| blank (`''`) | 333 |
| ERROR | 292 |
| UNKNOWN | 344 |
| **Total unusable** | **969 (~9.7%)** |

- Blanks are stored as empty strings, not NULL (checked `= ''` and `IS NULL` separately: 333 vs 0). This matters for later `UPDATE` statements, because `= ''` does not match NULLs.
- **Why count each type separately:** they point to different causes. Blank means nothing was entered or it was lost in export, ERROR suggests a system failure, and UNKNOWN means something was recorded but not identified. For a real business, each needs a different fix.
- **Decision:** don't delete these rows yet. Deleting would undercount sales by ~10%. Try to recover the item from other columns in the same row first.

### Payment Method and Location
| Column | Valid values | Unusable (blank / ERROR / UNKNOWN) |
|---|---|---|
| Payment Method | Cash, Credit Card, Digital Wallet | **3,178 (~32%)** |
| Location | In-store, Takeaway | **3,961 (~40%)** |

- Note: my first count included only ERROR and UNKNOWN (599 / 696) and missed the blank values. I corrected it by checking blanks separately. Blanks were the largest problem in both columns.
- **Decision:** keep these rows and label missing values as `'Unknown'`. Deleting them would remove up to 40% of sales, even though their item, price and date may be valid. They are excluded only when analysing payment method or location.

### Duplicate transactions
- `GROUP BY "Transaction ID" HAVING COUNT(*) > 1` returned no rows, so **0 duplicate IDs**.
- Caveat: unique IDs don't rule out the same sale being entered twice under different IDs. Worth checking on real business data.

### Summary
| Check | Result | Plan |
|---|---|---|
| Rows | 10,000 | |
| Item unusable | 969 (~9.7%) | Recover where possible |
| Payment Method unusable | 3,178 (~32%) | Label 'Unknown' |
| Location unusable | 3,961 (~40%) | Label 'Unknown' |
| Duplicate IDs | 0 | Nothing to do |

**Next (Ticket 2):** profile Quantity, Price Per Unit, Total Spent and Transaction Date, then start cleaning.

---

## Ticket 2: Profiling numbers and dates

### Numeric columns
| Column | Unusable (blank / ERROR / UNKNOWN) | Valid range | Check |
|---|---|---|---|
| Quantity | 479 | 1–5 | No zero, negative or extreme values |
| Price Per Unit | 533 | £1.00–£5.00 (6 prices) | No impossible prices |
| Total Spent | 502 | £1–£25 | Max matches 5 × £5 = £25 |

- Columns are stored as text, so values were converted with `CAST(... AS REAL)` before using MIN/MAX. Text sorting would put '10' before '5'.
- Note: my first Total Spent check returned a minimum of 0. Junk values had slipped through because I joined `!=` conditions with `OR`, which lets every row pass. I fixed it with `NOT IN ('', 'ERROR', 'UNKNOWN')`.

### Transaction Date
- 460 unusable values
- Range: **2023-01-01 to 2023-12-31**, one full year with no future or out-of-range dates. Dates in `YYYY-MM-DD` format sort correctly as text, so no conversion was needed.

### Recovery rule 1: each item has one fixed price
`GROUP BY Item, "Price Per Unit"` showed every item always has the same price:

| Price | Item | Can a missing Item be recovered from price? |
|---|---|---|
| £1.00 | Cookie | Yes |
| £1.50 | Tea | Yes |
| £2.00 | Coffee | Yes |
| £5.00 | Salad | Yes |
| £3.00 | Cake or Juice | No (shared) |
| £4.00 | Sandwich or Smoothie | No (shared) |

### Recovery rule 2: Quantity × Price = Total Spent
- Checked every row where all three values are valid: **0 mismatches**.
- So any one missing value can be calculated from the other two (Total = Qty × Price, Price = Total ÷ Qty, Qty = Total ÷ Price).
- The rules chain: a recovered price can then recover a missing item using rule 1.

### Plan for Ticket 3 (cleaning)
1. Create a working copy of the raw table
2. Standardise all junk values ('', ERROR, UNKNOWN) to NULL
3. Recover missing Quantity / Price / Total using rule 2
4. Recover missing Items from unique prices using rule 1
5. Label remaining missing Payment Method and Location as 'Unknown'
6. Decide what to do with rows that still can't be fixed, and record the before/after counts

---

## Ticket 3: Cleaning

Script: `03_cleaning.sql`. All changes were made on a working copy (`clean_cafe_sales`), so the raw table stayed untouched. Before every UPDATE or DELETE, I ran a `SELECT COUNT(*)` with the same WHERE and checked that the number of changed rows matched.

### Step 1: Standardise junk to NULL
Every `''`, `ERROR` and `UNKNOWN` value was set to NULL, so "missing" has one meaning. Updated rows matched the profiling counts exactly (Item 969, Quantity 479, Price 533, Total 502, Payment 3,178, Location 3,961, Date 460). A follow-up check found 0 junk values left.

### Step 2: Recover numbers (rule 2: Quantity × Price = Total)
Where exactly one of the three was missing, it was calculated from the other two:

| Column | Recovered |
|---|---|
| Quantity (Total ÷ Price) | 441 |
| Price Per Unit (Total ÷ Quantity) | 495 |
| Total Spent (Quantity × Price) | 462 |

### Step 3: Recover Price from Item (rule 1)
Each item has one fixed price, so missing prices were filled from the item with `CASE`: **32 recovered**.

### Step 4: Recover Item from a unique price (rule 1, reversed)
Only possible for prices that belong to one item (£1 Cookie, £1.50 Tea, £2 Coffee, £5 Salad): **489 recovered**. Missing items fell from 969 to 480.

### Step 5: Second maths pass
The new prices from Step 3 left some rows with only one missing number, so rule 2 ran again: **15 quantities and 17 totals recovered**.

### Step 6: Decisions on what was left
| Issue | Decision | Reason |
|---|---|---|
| 26 rows still missing Quantity or Total | **Deleted** (0.26%) | No revenue can be calculated, and item and price were also missing |
| 474 items with a shared price | Labelled `Juice/Cake` (247) and `Sandwich/Smoothie` (227) | Keeps the revenue and the partial information. Guessing one item would invent sales. |
| Payment Method missing | Labelled `Unknown` (3,168) | Rest of the row is valid. Excluded only from payment analysis. |
| Location missing | Labelled `Unknown` (3,952) | Same reason |
| Transaction Date missing | **Kept as NULL** (460) | Included in totals, excluded from time-based analysis. No other column can recover a date. |

Deleting the 26 rows first also removed the 6 rows that had no price at all, so every remaining missing item had a £3 or £4 price.

Labels use consistent capitalisation (`'Unknown'`, not `'UNKNOWN'`), so a deliberate label can't be confused with the original junk value.

### Result
| | Before | After |
|---|---|---|
| Rows | 10,000 | **9,974** |
| Missing Item | 969 | 0 (489 recovered, 474 labelled) |
| Missing Quantity / Price / Total | 479 / 533 / 502 | 0 / 0 / 0 |
| Missing Payment Method | 3,178 | 0 (labelled 'Unknown') |
| Missing Location | 3,961 | 0 (labelled 'Unknown') |
| Missing Transaction Date | 460 | 460 (kept on purpose) |

**1,951 values recovered using business rules instead of being deleted.** The clean table is exported as `cafe_sales_clean.csv`.


---

## Ticket 4: Validation

Script: `04_validation.sql`. Seven checks to prove the cleaning was correct before any analysis is built on it.

| # | Check | Result |
|---|---|---|
| 1 | Row count reconciles | ✅ 9,974 = 10,000 − 26 deleted |
| 2 | NULLs | ✅ Only Transaction Date has NULLs (460, kept on purpose) |
| 3 | Valid values | ✅ Item has exactly 10 values (8 items + 2 labels), Payment Method 4, Location 3. Each column's counts sum to 9,974. No typos, casing differences or leftover junk. |
| 4 | Ranges | ✅ Quantity 1–5, Price £1–£5, Total £1–£25, dates 2023-01-01 to 2023-12-31. The ~1,400 calculated values created no impossible numbers. |
| 5 | Business rules | ✅ Quantity × Price = Total on all 9,974 rows (0 mismatches). Each item has exactly one price. |
| 6 | Revenue impact | ✅ See headline below |
| 7 | Data types | ✅ Final table `cafe_sales_final` with proper types and snake_case column names |

### Issue found and fixed during validation
Grouping by item and price showed **Cookie twice**: `'1'` (6 rows) and `'1.0'` (1,205 rows). The value was the same (£1), but stored in two text formats, because one line of the cleaning `CASE` used `1` instead of `1.0`. Calculations were unaffected, but it would have split Cookie in any grouping by price and made filters miss rows. Rebuilding the table with `price_per_unit` as a proper `REAL` type fixed it, and re-running the check confirmed Cookie appears once.

### 🏆 Headline: revenue recovered by cleaning
| | Revenue |
|---|---|
| Raw data, valid totals only (what you'd get by ignoring bad rows) | £84,763.50 |
| Cleaned data | **£89,042.00** |
| **Recovered** | **£4,278.50 (+5.0%)** |

> **Cleaning recovered £4,278.50 of sales (about 5%) that would otherwise have been missing from the café's revenue.** For a real business, a 5% understatement could change decisions about staffing, stock, or whether a month was profitable.

### ⚠️ Note: synthetic dataset
Payment methods split almost perfectly evenly (Cash 2,254 / Credit Card 2,268 / Digital Wallet 2,284), and so do locations (In-store 3,006 / Takeaway 3,016). Real cafés are never this balanced. This dataset was artificially generated for cleaning practice, so **patterns in later analysis may not reflect real customer behaviour**.

### Final table
`cafe_sales_final` (9,974 rows), with columns `transaction_id`, `item`, `quantity` (INTEGER), `price_per_unit` (REAL), `total_spent` (REAL), `payment_method`, `location`, `transaction_date` (DATE). Exported as `cafe_sales_final.csv` for the dashboard.

**Next (Ticket 5):** analysis on `cafe_sales_final`.
