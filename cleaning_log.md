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
