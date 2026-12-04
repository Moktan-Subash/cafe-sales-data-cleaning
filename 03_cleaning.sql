--Data cleaning

--create a new clean table

CREATE TABLE clean_cafe_sales as select * from raw_cafe_sales;

select * from clean_cafe_sales;

--remove junk values like empty, error, unknown to  NULL for column item.
select count(*) from clean_cafe_sales where Item IN ('','ERROR','UNKNOWN');
UPDATE  clean_cafe_sales SET Item=NULL where Item IN ('','ERROR','UNKNOWN');

select count(*) from clean_cafe_sales where Quantity  IN ('','ERROR','UNKNOWN');
UPDATE  clean_cafe_sales SET Quantity=NULL where Quantity IN ('','ERROR','UNKNOWN');

select count(*) from clean_cafe_sales where "Price Per Unit"  IN ('','ERROR','UNKNOWN');
UPDATE  clean_cafe_sales SET "Price Per Unit"=NULL where "Price Per Unit" IN ('','ERROR','UNKNOWN');

select count(*) from clean_cafe_sales where "Total Spent" IN ('','ERROR','UNKNOWN');
UPDATE  clean_cafe_sales SET "Total Spent"=NULL where "Total Spent" IN ('','ERROR','UNKNOWN');

select count(*) from clean_cafe_sales where "Payment Method" IN ('','ERROR','UNKNOWN');
UPDATE  clean_cafe_sales SET "Payment Method"=NULL where "Payment Method" IN ('','ERROR','UNKNOWN');

select count(*) from clean_cafe_sales where Location IN ('','ERROR','UNKNOWN');
UPDATE  clean_cafe_sales SET "Location"=NULL where "Location" IN ('','ERROR','UNKNOWN');

select count(*) from clean_cafe_sales where "Transaction Date" IN ('','ERROR','UNKNOWN');
UPDATE  clean_cafe_sales SET "Transaction Date"=NULL where "Transaction Date" IN ('','ERROR','UNKNOWN');


SELECT COUNT (*) from clean_cafe_sales where Item IN ('','ERROR','UNKNOWN') or "Payment Method" in ('','ERROR','UNKNOWN') or Quantity in ('','ERROR','UNKNOWN') or "Price Per Unit" in ('','ERROR','UNKNOWN')
or "Total Spent" in ('','ERROR','UNKNOWN') or Location in ('','ERROR','UNKNOWN') or "Transaction Date" in ('','ERROR','UNKNOWN');


----Recovers number if missing in any column either quantity, price per unit and total spent , if any two are null then the coressponding column cannot be recovered so, we recover what we can.

--#1 recover quantity
UPDATE  clean_cafe_sales
set Quantity = cast("Total Spent" as real)/cast("Price Per unit" as real) where Quantity is NULL 
AND "price Per Unit" IS  NOT NULL  and "Total Spent"  is not null;


--#2 recover price per unit
update clean_cafe_sales
set "Price Per Unit" = cast("Total Spent" as REAL)/cast(quantity as INTEGER) WHERE "Price Per Unit" is NULL
AND "Total Spent" is NOT NULL  AND Quantity is not NULL;



--#3 recover total spent
update clean_cafe_sales
set "Total Spent" = cast(Quantity as INTEGER)* cast("Price Per Unit" as real) WHERE  "Total Spent" is NULL 
AND "Price Per Unit" is not null and Quantity  is not null;


SELECT COUNT(*) from clean_cafe_sales where "Price Per Unit" Is null;


--recover missing price; so we r trying to find the missing price with the item , 
select DISTINCT Item   from clean_cafe_sales;
select DISTINCT Item, "Price Per Unit" FROM  clean_cafe_sales;

UPDATE clean_cafe_sales 
set"Price Per Unit"=
Case Item
when 'Coffee' then 2.0
when 'Cake' then 3.0
when 'Juice' then 3.0
when 'Sandwich' then 4.0
when 'Smoothie' then 4.0
when 'Salad' then 5.0
when 'Tea' then 1.5
when 'Cookie' then 1
END where "Price Per Unit" is  NULL  and Item is NOT NULL;

-- recover missing 489 items those have no duplicate price per unit.

select COUNT (*) from clean_cafe_sales
where Item is Null and "Price Per Unit" is not NULL and (cast("Price Per Unit" as real) in (1.5,1,2.0,5.0));


UPDATE clean_cafe_sales
set Item = case cast ("Price Per Unit" as real)
	when 1.5 then 'Tea'
	when 1 then 'Cookie'
	when 2.0 then 'Coffee'
	when 5.0 then 'Salad'
end
where Item is null and "Price Per Unit" is not null and (cast("Price Per Unit" as real)in (1.5,1,2.0,5.0));


--we have recovered lots of data in  price, quantity, item, price per unit...so we r trying to calculate the math...after those recoveroies for example now
--the item may have quantity we could calculate the total


UPDATE  clean_cafe_sales
set Quantity = cast("Total Spent" as real)/cast("Price Per unit" as real) where Quantity is NULL 
AND "price Per Unit" IS  NOT NULL  and "Total Spent"  is not null;


--#2 recover price per unit
update clean_cafe_sales
set "Price Per Unit" = cast("Total Spent" as REAL)/cast(quantity as INTEGER) WHERE "Price Per Unit" is NULL
AND "Total Spent" is NOT NULL  AND Quantity is not NULL;



--#3 recover total spent
update clean_cafe_sales
set "Total Spent" = cast(Quantity as INTEGER)* cast("Price Per Unit" as real) WHERE  "Total Spent" is NULL 
AND "Price Per Unit" is not null and Quantity  is not null;


---NULL count for each of 7 column
SELECT 
sum(case when Item is null then 1 else 0 END) AS item_nulls,
sum(case when quantity is null then 1 else 0 end) as qnty_nulls,
sum(case when "Price per unit" is null then 1 else 0 end) as ppu_nulls,
sum(case when "Total Spent" is null then 1 else 0 end) as total_nulls,
sum(case when "Transaction Date" is null then 1 else 0 end) as td_nulls,
sum(case when "payment method" is null then 1 else 0 end) as pm_nulls,
sum (case when Location is null then 1 else 0 end) as location_null from clean_cafe_sales;


---delete all the missing quantity or price
select COUNT (*) FROM clean_cafe_sales WHERE quantity is null or "Total Spent" is null;
DELETE  from clean_cafe_sales where Quantity is null or "Total Spent" is null;

SELECT COUNT (*) from clean_cafe_sales where item is null;


--update or label the item with the PPU is 3 or 4 to corresponding label eith jucie/cake or sandwich/smoothe

UPDATE clean_cafe_sales
set item = case cast("Price Per Unit" as real)
when 3.0 then 'Juice/Cake'
when 4.0 then 'Sandwich/Smoothie'
end where Item is NULL;

UPDATE  clean_cafe_sales
set"Payment Method" ='Unknown' where "Payment Method" is NULL;

UPDATE clean_cafe_sales
set Location = 'Unknown' where Location is NULL;


SELECT COUNT (*) from clean_cafe_sales where "Payment Method" is 'Unknown';
SELECT COUNT (*) from clean_cafe_sales where item in ('Juice/Cake', 'Sandwich/Smoothie') GROUP BY Item ;

