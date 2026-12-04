

--ticket4 validation 
--In this step we r double check if we changes we add is accurate and logical before building a report

--total rows were 10000 and we deleted 26
select count(*) from clean_cafe_sales;


--Q2: NULL check on all columns
select 
sum(case when Item is null then 1 else 0 end) as item_null,
sum(case when Quantity is null then 1 else 0 end) as qnty_null,
sum(case when "Price Per Unit" is null then 1 else 0 end) as PPu_null,
sum( case when "Transaction Date" is null then 1 else 0 end) as Td_null,
sum(case when Location is null then 1 else 0 end ) as location_null,
SUM(case when "Total Spent" is null then 1 else 0 end) as total_null,
sum(case when "Payment Method" is null then 1 else 0 end) as payment_null,
sum(case when "Transaction ID" is null then 1 else 0 end) as tid_null from clean_cafe_sales;




--q3: valid valuse
select  Item,COUNT(*) from clean_cafe_sales GROUP BY Item;
select  "Payment Method", COUNT(*) from clean_cafe_sales GROUP BY "Payment Method";
select  Location, count(*) from clean_cafe_sales GROUP BY Location;


---q4 min max values
SELECT 
MIN(cast("Total Spent" as REAL)) as totalmin,
MAX(cast("Total Spent" as REAL)) as totalmax,
MIN(cast (Quantity as real )) as minqnty,
MAX(cast (Quantity as real)) as maxqnty,
MIN(cast("Price Per Unit" as REAL)) as ppumin,
MAX(cast("Price Per Unit" as REAL)) as ppumax,
MIN("Transaction Date") as tdmin,
MAX("Transaction Date") as tdmax
from clean_cafe_sales;



--Q5 business rules still hold checking if qnty*priice !=total and each item should have exactly unique price coffee cannot have 3, 2 price

SELECT COUNT (*) from clean_cafe_sales where cast(Quantity as real) *cast("Price per Unit" as real) != cast("Total Spent" as real);



select Item, cast("Price Per Unit" as real), COUNT (*) from clean_cafe_sales  GROUP BY Item,cast("Price Per Unit" as real);

--q6: Revenue impact of cleaning calculate the total valid value from raw table and clean table and their difference is revenue impact..
select count(*) from raw_cafe_sales where "Total Spent";
--here the condition is applied even if we convert total spent as real becuase in sqlite its ok bu tin other DB it causes error..even if we add zero.
select sum(cast ("Total Spent" as real)) from raw_cafe_sales where "Total Spent" NOT IN('','ERROR','UNKNOWN');

select SUM(cast("Total Spent" as real)) from clean_cafe_sales;



--create a final table with proper data types
CREATE TABLE cafe_sales_final(
transastion_id text,
item text,
quantity integer,
Price_per_unit REAL,
total_spent REAL,
Payment_method text,
location text,
trasaction_Date DATE 
);

insert into cafe_sales_final
select 
"Transaction ID",
Item,
cast(Quantity as Integer),
cast("Price Per Unit" as REAL),
cast("Total Spent" as Real),
"Payment Method",
Location,
"Transaction Date" from clean_cafe_sales;


select  item,Price_per_unit  from cafe_sales_final GROUP BY item,Price_per_unit ;
SELECT count(*) from cafe_sales_final;