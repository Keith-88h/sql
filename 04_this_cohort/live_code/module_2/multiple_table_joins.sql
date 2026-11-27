/* MODULE 2 */
/* Multiple Table JOINs */


/* 1. Using the Query #5 from DISTINCT earlier 
    (Which vendor has sold products to a customer AND which product was it AND to whom was it sold)

    Replace all the IDs (customer, vendor, and product) with the names instead*/ 
SELECT DISTINCT 
vendor_name, 
product_name, 
customer_id
FROM customer_purchases AS cp
INNER JOIN vendor AS v
	ON v.vendor_id = cp.vendor_id
INNER JOIN product AS p
	ON p.product_id = cp.product_id
INNER JOIN customer AS c
	ON c.customer_id - cp.customer_id


/* 2. Select product_category_name, everything from the product table, and then LEFT JOIN the customer_purchases table
... how does this LEFT JOIN affect the number of rows? 

Why do we have more rows now?*/

