/* ASSIGNMENT 2 */
--Please write responses between the QUERY # and END QUERY blocks
/* SECTION 2 */

-- COALESCE
/* 1. Our favourite manager wants a detailed long list of products, but is afraid of tables! 
We tell them, no problem! We can produce a list with all of the appropriate details. 

Using the following syntax you create our super cool and not at all needy manager a list:

SELECT 
product_name || ', ' || product_size|| ' (' || product_qty_type || ')'
FROM product


But wait! The product table has some bad data (a few NULL values). 
Find the NULLs and then using COALESCE, replace the NULL with a blank for the first column with
nulls, and 'unit' for the second column with nulls. 

**HINT**: keep the syntax the same, but edited the correct components with the string. 
The `||` values concatenate the columns into strings. 
Edit the appropriate columns -- you're making two edits -- and the NULL rows will be fixed. 
All the other rows will remain the same. */
--QUERY 1

-- get rid of space between 'coalesce(product_size' single quotes 
SELECT 
product_name || ', ' || coalesce(product_size, '') || ' (' || coalesce(product_qty_type, 'unit') || ')' AS product_details
FROM product;


--END QUERY


--Windowed Functions
/* 1. Write a query that selects from the customer_purchases table and numbers each customer’s  
visits to the farmer’s market (labeling each market date with a different number). 
Each customer’s first visit is labeled 1, second visit is labeled 2, etc. 

You can either display all rows in the customer_purchases table, with the counter changing on
each new market date for each customer, or select only the unique market dates per customer 
(without purchase details) and number those visits. 
HINT: One of these approaches uses ROW_NUMBER() and one uses DENSE_RANK(). 
Filter the visits to dates before April 29, 2022. */
--QUERY 2 

-- there is something wrong with this ROW_NUMBER query 
-- the counter should not go up if the customer visits the market on the same day more than once
--SELECT
--customer_id
--,market_date
--,ROW_NUMBER() OVER (PARTITION BY customer_id ORDER BY market_date) AS customer_visit
--FROM customer_purchases
--WHERE market_date < '2022-04-29';

-- alt method with dense_rank
-- correct behaviour - counter doesn't advance if the customer visits more than one on the same date
SELECT
* 
,DENSE_RANK() OVER (PARTITION BY customer_id ORDER BY market_date) AS visits_by_customer
FROM customer_purchases
WHERE market_date < '2022-04-29';

-- second alt method works by counting unique visits by market date for each customer
-- but doesn't use 'ROW_NUMBER' or 'DENSE_RANK'
--SELECT 
--customer_id
--,COUNT(DISTINCT market_date) AS customer_visit
--FROM customer_purchases
--WHERE market_date < '2022-04-29'
--GROUP BY customer_id;



--END QUERY


/* 2. Reverse the numbering of the query so each customer’s most recent visit is labeled 1, 
then write another query that uses this one as a subquery (or temp table) and filters the results to 
only the customer’s most recent visit.
HINT: Do not use the previous visit dates filter. */
--QUERY 3

-- this makes the most recent visit as '1' for each customer
-- then selects the market_date for the most recent visit
SELECT 
x.customer_id
,x.market_date

FROM
(
	SELECT
	customer_id
	,market_date
	,ROW_NUMBER() OVER (PARTITION BY customer_id ORDER BY market_date DESC) AS most_recent_visit
	FROM customer_purchases
	--WHERE market_date < '2022-04-29'
) x

WHERE most_recent_visit = 1;


--END QUERY


/* 3. Using a COUNT() window function, include a value along with each row of the 
customer_purchases table that indicates how many different times that customer has purchased that product_id. 

You can make this a running count by including an ORDER BY in the window function if desired.
Filter the visits to dates before April 29, 2022. */
--QUERY 4

-- this counts the distint purchases by customer
-- but doesn't count number of times the customer has purchased a particular product_id
--SELECT
--*
--,COUNT(DISTINCT product_id) AS distinct_customer_purchase
--FROM customer_purchases
--WHERE market_date < '2022-04-29'
--GROUP BY customer_id;

-- try alt method with count()
-- this returns a running total of number of times a customer purchased an item
SELECT
*
,COUNT() OVER (PARTITION BY customer_id, product_id ORDER BY market_date) AS customer_purchase
FROM customer_purchases
WHERE market_date < '2022-04-29';


-- this returns a ruuning total of the product_id purchased per customer_id 
-- but doesn't use the COUNT function
--SELECT
--* 
--,ROW_NUMBER() OVER(PARTITION BY customer_id, product_id ORDER BY product_id) AS prod_purchaed_by_cust
--FROM customer_purchases
--WHERE market_date < '2022-04-29';




--END QUERY


-- String manipulations
/* 1. Some product names in the product table have descriptions like "Jar" or "Organic". 
These are separated from the product name with a hyphen. 
Create a column using SUBSTR (and a couple of other commands) that captures these, but is otherwise NULL. 
Remove any trailing or leading whitespaces. Don't just use a case statement for each product! 

| product_name               | description |
|----------------------------|-------------|
| Habanero Peppers - Organic | Organic     |

Hint: you might need to use INSTR(product_name,'-') to find the hyphens. INSTR will help split the column. */
--QUERY 5
SELECT 
product_name
,TRIM(SUBSTR(product_name, INSTR(product_name, '-')+1, INSTR(product_name, '-'))) AS description

FROM product;



--END QUERY


/* 2. Filter the query to show any product_size value that contain a number with REGEXP. */
--QUERY 6
SELECT 
product_name
,product_size

FROM product
WHERE product_size REGEXP '[0-9]';


--END QUERY


-- UNION
/* 1. Using a UNION, write a query that displays the market dates with the highest and lowest total sales.

HINT: There are a possibly a few ways to do this query, but if you're struggling, try the following: 
1) Create a CTE/Temp Table to find sales values grouped dates; 
2) Create another CTE/Temp table with a rank windowed function on the previous query to create 
"best day" and "worst day"; 
3) Query the second temp table twice, once for the best day, once for the worst day, 
with a UNION binding them. */
--QUERY 7

-- create first temp table - summarize customer purchases by date
-- if table temp.customer_purchases exits, delete it
DROP TABLE IF EXISTS temp.customer_purchases_by_date;

-- make temp table  
CREATE TABLE temp.customer_purchases_by_date AS

SELECT
market_date
,SUM(cost_per_quantity * quantity) AS sales_value
FROM customer_purchases
GROUP BY market_date;

-- create second ranking table based on customer_purchases_by_date
DROP TABLE IF EXISTS temp.customer_purchases_ranking;

-- make temp table  
CREATE TABLE temp.customer_purchases_ranking AS

SELECT
market_date
,sales_value
,RANK() OVER (ORDER BY sales_value DESC) AS sales_rank
FROM customer_purchases_by_date;

-- query the customer_purchases_ranking table for best_day and worst_day with UNION
SELECT 
market_date
,MAX(sales_value) AS [sales]
FROM customer_purchases_ranking

UNION

SELECT 
market_date
,MIN(sales_value) AS [sales]
FROM customer_purchases_ranking


--END QUERY



/* SECTION 3 */

-- Cross Join
/*1. Suppose every vendor in the `vendor_inventory` table had 5 of each of their products to sell to **every** 
customer on record. How much money would each vendor make per product? 
Show this by vendor_name and product name, rather than using the IDs.

HINT: Be sure you select only relevant columns and rows. 
Remember, CROSS JOIN will explode your table rows, so CROSS JOIN should likely be a subquery. 
Think a bit about the row counts: how many distinct vendors, product names are there (x)?
How many customers are there (y). 
Before your final group by you should have the product of those two queries (x*y).  */
--QUERY 8

-- find each unique vendor and product_id in vendor_inventory
-- get vendor_name and product_name

-- make temp table for unique vendor sales 
DROP TABLE IF EXISTS temp.vendor_sales;

CREATE TABLE temp.vendor_sales AS

SELECT DISTINCT
vendor_name
,product_name
,original_price
,original_price * 5 AS per_customer_sales
FROM vendor_inventory as vi
INNER JOIN vendor as v
	ON vi.vendor_id = v.vendor_id
INNER JOIN product as p
	ON vi.product_id = p.product_id

GROUP BY vendor_name, product_name;

-- make another temp table for customer names
DROP TABLE IF EXISTS temp.cust_names;

CREATE TABLE temp.cust_names AS

SELECT
(customer_first_name || ' ' || customer_last_name) AS customer_name
FROM customer;

-- cross join temp.vendor_sales with temp.cust_names
-- sum per_customer_sales for total by vendor bv product
SELECT 
vendor_name
,product_name
,sum(per_customer_sales) AS total_sales
FROM temp.cust_names
CROSS JOIN temp.vendor_sales
GROUP BY vendor_name, product_name;



--END QUERY


-- INSERT
/*1.  Create a new table "product_units". 
This table will contain only products where the `product_qty_type = 'unit'`. 
It should use all of the columns from the product table, as well as a new column for the `CURRENT_TIMESTAMP`.  
Name the timestamp column `snapshot_timestamp`. */
--QUERY 9
DROP TABLE IF EXISTS TEMP.product_units;
CREATE TEMP TABLE TEMP.product_units AS

SELECT *
,CURRENT_TIMESTAMP AS snapshot_timestamp
FROM product
WHERE product_qty_type = 'unit';



--END QUERY


/*2. Using `INSERT`, add a new row to the product_units table (with an updated timestamp). 
This can be any product you desire (e.g. add another record for Apple Pie). */
--QUERY 10
INSERT INTO TEMP.product_units
VALUES('24','Apple Pie - Large','14"','3','unit',CURRENT_TIMESTAMP);



--END QUERY


-- DELETE
/* 1. Delete the older record for whatever product you added. 

HINT: If you don't specify a WHERE clause, you are going to have a bad time.*/
--QUERY 11
DELETE FROM TEMP.product_units
WHERE product_id = 24;

--END QUERY


-- UPDATE
/* 1.We want to add the current_quantity to the product_units table. 
First, add a new column, current_quantity to the table using the following syntax.

ALTER TABLE product_units
ADD current_quantity INT;

Then, using UPDATE, change the current_quantity equal to the last quantity value from the vendor_inventory details.

HINT: This one is pretty hard. 
First, determine how to get the "last" quantity per product. 
Second, coalesce null values to 0 (if you don't have null values, figure out how to rearrange your query so you do.) 
Third, SET current_quantity = (...your select statement...), remembering that WHERE can only accommodate one column. 
Finally, make sure you have a WHERE statement to update the right row, 
	you'll need to use product_units.product_id to refer to the correct row within the product_units table. 
When you have all of these components, you can run the update statement. */
--QUERY 12
ALTER TABLE TEMP.product_units
ADD current_quantity INT;

-- create temp table to hold values
DROP TABLE IF EXISTS TEMP.product_last_qty;
CREATE TEMP TABLE TEMP.product_last_qty AS

-- get last_value quantity for each product_id 
SELECT
product_id
,quantity
,rn_last_qty AS last_qty

FROM
--inner query 
(
	SELECT 
	product_id
	,quantity
	,market_date
	,ROW_NUMBER() OVER(PARTITION BY product_id ORDER BY market_date DESC) AS rn_last_qty

	FROM vendor_inventory
) AS vi
WHERE rn_last_qty = 1;

-- make sure all the products are included with FULL JOIN 
-- will create NULL values for missing product_ids in TEMP.product_last_qty table
-- svae as temp table called product_all
DROP TABLE IF EXISTS temp.product_all;
CREATE TEMP TABLE temp.product_all AS

SELECT *
FROM product AS p
FULL JOIN TEMP.product_last_qty AS plq
	ON plq.product_id = p.product_id;

-- coalesce NULL qty values to zero 
UPDATE temp.product_all
SET quantity = COALESCE(quantity, 0)
WHERE quantity IS NULL;

-- set current_qty in TEMP.product_units to the quantity value in temp.product_all
UPDATE TEMP.product_units AS pu
SET current_quantity = 
(
	SELECT 
	quantity
	FROM temp.product_all as pa
	WHERE pa.product_id = pu.product_id
)	
 
--END QUERY



