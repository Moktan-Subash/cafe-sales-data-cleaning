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
