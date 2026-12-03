--Profiling the numbers

SELECT DISTINCT Quantity  FROM raw_cafe_sales;

SELECT COUNT(*) FROM raw_cafe_sales WHERE Quantity='' or Quantity='ERROR' or Quantity ='UNKNOWN' or Quantity IS NULL;

-- min and max is built in function to get min and max value from quantity and since the the datatype is varchar it needs to cast to integer

SELECT MIN(CAST(Quantity as Integer)), MAX(CAST(Quantity as Integer)) FROM raw_cafe_sales WHERE Quantity!='' or Quantity!='ERROR' or Quantity !='UNKNOWN' or Quantity NOT NULL;

--list all column
SELECT * from raw_cafe_sales LIMIT 10;

--profiling price per unit

SELECT DISTINCT "Price Per Unit" from raw_cafe_sales;

SELECT COUNT(*) FROM raw_cafe_sales WHERE "Price Per Unit" ='' OR "Price Per Unit" ='ERROR' OR "Price Per Unit" ='UNKNOWN' OR "Price Per Unit" IS NULL;


--profiling total spent

SELECT DISTINCT "TOTAL SPENT" from raw_cafe_sales;
SELECT COUNT(*) from  raw_cafe_sales where "total spent" ='' or "total spent" ='UNKNOWN' or "total spent" = 'ERROR';
--here price is float so instead of integerwe use real data typeand we can use NOT IN function

SELECT MIN(cast("Total sPent" as REAL)),MAX(cast("Total sPent" as REAL)) from raw_cafe_sales where "total spent" !='' AND "total spent" !='UNKNOWN' and "total spent" != 'ERROR';

--NOt IN function
SELECT MIN(cast("Total sPent" as REAL)),MAX(cast("Total sPent" as REAL)) from raw_cafe_sales where "Total Spent" NOT IN('','ERROR','UNKNOWN')




--profiling transaction date

select DISTINCT  "transaction date" from raw_cafe_sales;
SELECT COUNT(*) from raw_cafe_sales WHERE  "Transaction Date"= '' or "Transaction Date"= 'ERROR' or "Transaction Date"= 'UNKNOWN';
SELECT MIN("transaction date"),MAX("transaction date") from raw_cafe_sales WHERE "Transaction Date" NOT IN('','ERROR','UNKNOWN');



--item vs price
select "Price Per Unit" ,Item , COUNT(*) FROM raw_cafe_sales where "Price Per Unit" NOT IN('','ERROR','UNKNOWN') AND "Item" NOT IN('','ERROR','UNKNOWN')   GROUP BY "Item","Price Per Unit"; 

--mathcheck 
select COUNT (*) from raw_cafe_sales where cast(quantity as real)*cast("price per unit" as real)!=cast("total spent" as REAL) AND "Price Per Unit" NOT IN('','ERROR','UNKNOWN') and "Total spent" NOT IN('','ERROR','UNKNOWN') and Quantity  NOT IN('','ERROR','UNKNOWN');








