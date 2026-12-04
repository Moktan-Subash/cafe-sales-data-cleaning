# cafe-sales-data-cleaning
SQL data cleaning project on a messy café sales dataset (10,000 transactions): profiling, cleaning and documenting decisions.
Café Sales Data Cleaning (SQL)


A hands-on project where I clean a messy café sales dataset (10,000 transactions from Kaggle) using SQL in DBeaver + SQLite. 


Ticket 1: Profiling ✅


Before fixing anything, I measured the mess:


9.7% of rows have no usable item (blank, ERROR or UNKNOWN)
32% of rows have an invalid payment method, and 40% an invalid location
0 duplicate transaction IDs


Key decision: different columns need different fixes. Missing items will be recovered where possible. Rows with a missing location or payment method are kept and labelled "Unknown", because deleting them would lose up to 40% of sales.


Ticket 2: Profiling numbers and dates ✅


- Quantity (1–5), Price (£1–£5) and Total (£1–£25) have no impossible values. About 5% of each column is junk.
- Dates cover one full year: 2023-01-01 to 2023-12-31
- Found two recovery rules: each item has one fixed price, and Quantity × Price = Total Spent in every valid row (0 mismatches)


Key decision: instead of deleting incomplete rows, use these rules to calculate missing numbers and recover missing items where the price is unique.


Ticket 3: Cleaning ✅


- Worked on a copy of the data, checking every UPDATE and DELETE with a matching SELECT count first
- Standardised all junk values (blank, ERROR, UNKNOWN) to NULL
- Recovered 1,951 missing values using the two business rules, instead of deleting them
- Labelled items with shared prices as "Juice/Cake" or "Sandwich/Smoothie", and missing payment methods and locations as "Unknown"
- Deleted only 26 rows (0.26%) that had no quantity or total. Kept 460 rows with missing dates for revenue totals.
- Result: 9,974 clean rows, exported as cafe_sales_clean.csv


Next: Ticket 4, validating the cleaning.


Skills: SQL (COUNT, DISTINCT, WHERE, IN, NOT IN, GROUP BY, HAVING, MIN/MAX, CAST, CREATE TABLE AS, UPDATE, DELETE, CASE WHEN), data profiling, documenting cleaning decisions

Files: 01_profiling.sql, 02_profiling_numbers.sql, 03_cleaning.sql, cafe_sales_clean.csv, cleaning_log.md (detailed findings and reasoning)
