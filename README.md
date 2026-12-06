# cafe-sales-data-cleaning
SQL data cleaning project on a messy café sales dataset (10,000 transactions): profiling, cleaning and documenting decisions.
Café Sales Data Cleaning (SQL)


A hands-on project where I clean a messy café sales dataset (10,000 transactions from Kaggle) using SQL in DBeaver + SQLite. 


🏆 Headline: cleaning recovered £4,278.50 of sales (about 5% of revenue) that would have been missed by simply ignoring the bad rows.

📊 Interactive dashboard (Tableau Public): https://public.tableau.com/app/profile/subash.tamang7485/viz/CafeSales2023-SQLcleaningandanalysis/CafSales2023whatthedatatellstheowner

⚠️ Note: this is a synthetic (artificially generated) Kaggle dataset. Payment methods and locations are split almost perfectly evenly, which real cafés never are, so patterns may not reflect real customer behaviour.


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


Ticket 4: Validation ✅


- Ran 7 checks on the cleaned data, and all passed: row count reconciles (10,000 − 26 = 9,974), only dates have gaps, no invalid values, sensible ranges, and Quantity × Price = Total on every row
- Found and fixed a hidden format bug: Cookie's price was stored as both "1" and "1.0", which would have split it into two groups in reports
- Measured the value of cleaning: £89,042 revenue vs £84,763.50 if the bad rows were ignored, so +£4,278.50 (+5%)
- Built the final table cafe_sales_final with proper data types (INTEGER, REAL, DATE) and clean column names


Ticket 5: Analysis ✅


- Headline KPIs: 9,974 transactions, £89,042 revenue, £8.93 average order value (about 3 items per order)
- Coffee is the most popular item but only 6th by revenue. Salad brings in 21% of all revenue.
- Sales are flat across the year: February only looks lowest because it has fewer days (compared per day)
- Tuesday is the quietest day but has the highest spend per order


Top 3 recommendations:
1. Run a targeted offer to bring in new customers on Tuesday (quietest day, highest spend per order), and test it for 4 weeks
2. Offer a £1 cookie with every order. Even 1 in 3 customers saying yes would add about 3.7% revenue (~£3,300 a year).
3. Keep Salad prominent and in stock, and use Coffee as a hook in bundle deals


Full details: analysis_findings.md


Ticket 6: Dashboard ✅


- Built an interactive dashboard in Tableau Public from the cleaned data (cafe_sales_final.csv)
- 3 KPI cards (revenue, transactions, average order value), plus revenue by item, monthly trend and transactions by weekday
- Used calculated fields (Tableau's version of CASE WHEN) to highlight the key bar in each chart, with titles that state the finding
- Bar charts start at zero, so small differences aren't exaggerated. The monthly chart excludes the 460 transactions with no date.


View it here: https://public.tableau.com/app/profile/subash.tamang7485/viz/CafeSales2023-SQLcleaningandanalysis/CafSales2023whatthedatatellstheowner


Ticket 7: Report for the owner ✅

Wrote a one-page report in plain English for a café owner: the headline, three actions with realistic £ impact, key numbers and the synthetic-data caveat.

📄 Read it here: [owner_report.md](owner_report.md)

Next: Power BI version of the dashboard, then Project 2.


Skills: SQL (COUNT, DISTINCT, WHERE, IN, NOT IN, GROUP BY, HAVING, MIN/MAX, CAST, CREATE TABLE AS, UPDATE, DELETE, CASE WHEN, SUM, INSERT INTO ... SELECT, data types, AVG, ORDER BY, strftime), data analysis, writing business recommendations, Tableau dashboards, data profiling, documenting cleaning decisions

Files: 01_profiling.sql, 02_profiling_numbers.sql, 03_cleaning.sql, 04_validation.sql, cafe_sales_clean.csv, cafe_sales_final.csv, 05_analysis.sql, cleaning_log.md (cleaning steps and reasoning), analysis_findings.md (analysis and recommendations), owner_report.md (one-page report for the café owner)
