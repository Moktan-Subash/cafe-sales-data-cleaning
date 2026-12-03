
--setup:rename table
ALTER TABLE dirty_cafe_sales RENAME TO raw_cafe_sales;


--check data 
SELECT * from raw_cafe_sales LIMIT 10;



--Q1: Row count
SELECT COUNT (*) FROM raw_cafe_sales;


--Q2: Distinct items
SELECT DISTINCT Item from raw_cafe_sales;


--Q3: count blank items values: do individually for is null and '' becuase its a different mater and then combine
SELECT COUNT (*) FROM raw_cafe_sales WHERE Item IS NULL or Item='';


--Q4: Error and unknown
SELECT COUNT (*) FROM raw_cafe_sales WHERE Item ='UNKNOWN' or Item ='ERROR' OR Item=''; 

--Q5: junkies in payment method and location
SELECT DISTINCT  "Payment Method" FROM raw_cafe_sales;
SELECT  COUNT(*) FROM raw_cafe_sales WHERE "Payment Method" ='UNKNOWN' or "Payment Method" ='ERROR' or "Payment Method" ='';
SELECT  COUNT(*) FROM raw_cafe_sales WHERE "Payment Method" ='';
SELECT DISTINCT  "Location" from raw_cafe_sales;
SELECT COUNT (*) FROM  raw_cafe_sales WHERE Location='UNKNOWN' or Location = 'ERROR' or Location  IS NULL or Location = ''; 

SELECT COUNT (*) FROM  raw_cafe_sales WHERE  Location='' or Location IS NULL; 



--Q6: duplicate transaction ids
SELECT "Transaction ID", COUNT (*) FROM raw_cafe_sales GROUP BY "Transaction ID" HAVING COUNT(*)>1;
