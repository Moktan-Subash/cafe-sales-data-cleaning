# cafe-sales-data-cleaning
SQL data cleaning project on a messy café sales dataset (10,000 transactions): profiling, cleaning and documenting decisions like a real analyst.
Café Sales Data Cleaning (SQL)

A hands-on project where I clean a messy café sales dataset (10,000 transactions from Kaggle) using SQL in DBeaver + SQLite. I'm working on it ticket by ticket, the way a junior analyst would at work.

Ticket 1: Profiling ✅
Before fixing anything, I measured the mess:

9.7% of rows have no usable item (blank, ERROR or UNKNOWN)
32% of rows have an invalid payment method, and 40% an invalid location
0 duplicate transaction IDs

Key decision: different columns need different fixes. Missing items will be recovered where possible. Rows with a missing location or payment method are kept and labelled "Unknown", because deleting them would lose up to 40% of sales.

Next: profile the numbers and dates, then clean.

Skills: SQL (COUNT, DISTINCT, WHERE, IN, GROUP BY, HAVING), data profiling, documenting cleaning decisions
