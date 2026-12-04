--Ticket5 Analysis (what does the data tell to cafe owner)
--Q1- Headline KPIs

SELECT count(*) as transactions,
SUM(quantity) as item_sold,
ROUND(SUM(total_spent),2) as revenue,
Round(AVG(total_spent ),2) as average_order_value from cafe_sales_final;


--Q2-total items sold per item, ranked from most to least.
select item,SUM(quantity ) as units_sold from cafe_sales_final GROUP by item ORDER by units_sold  DESC;


--q3-Best sellers by revenue (the twist )
select item, ROUND(SUM(total_spent),2) as total_revenues from cafe_sales_final GROUP  by item ORDER by total_revenues DESC;


--q4 Monthly revenue trend
--rename column
ALTER TABLE cafe_sales_final
RENAME COLUMN trasaction_Date TO transaction_date;

SELECT  STRFTIME('%m', transaction_date) as month,
ROUND(SUM(total_spent),2 ) as revenue,
COUNT (*) as transactions
from cafe_sales_final
where transaction_date is not NULL 
GROUP BY "month" 
order by revenue DESC;


--Q5 Day of week pattern revenue, transactions and average order value for each day of the week.
SELECT  STRFTIME('%w', transaction_date) as days,
ROUND(AVG(total_spent),2) as avg_per_day,
COUNT (*) as transactions
from cafe_sales_final
where transaction_date is not null 
GROUP by days;


--Q6: In-store vs Takeaway, and payment methods

SELECT count(*) from cafe_sales_final where location='Unknown';
SELECT
  location AS location,
  COUNT(*) AS transactions,
  ROUND(SUM(total_spent), 2) AS revenue,
  ROUND(AVG(total_spent), 2) AS avg_order_value
FROM cafe_sales_final
GROUP BY location ;
SELECT
  "payment_method" AS payment_methods,
  COUNT(*) AS transactions,
  ROUND(SUM(total_spent), 2) AS revenue,
  ROUND(AVG(total_spent), 2) AS avg_order_value
FROM cafe_sales_final
GROUP BY Payment_method  ;
