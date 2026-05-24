week3_queries.sql
-- =========================
-- STEP 1: SETUP DATA
-- =========================

CREATE TABLE customers AS
SELECT DISTINCT
"Customer ID",
"Customer Name"
FROM "Sample - Superstore";


CREATE TABLE orders AS
SELECT DISTINCT
"Order ID",
"Customer ID",
"Order Date",
Sales,
Quantity
FROM "Sample - Superstore";


CREATE TABLE products AS
SELECT DISTINCT
"Product ID",
"Product Name",
Category
FROM "Sample - Superstore";


-- =========================
-- STEP 2: REQUIRED QUERIES
-- =========================

-- 1. Orders with sales greater than average sales (Subquery)

SELECT *
FROM "Sample - Superstore"

WHERE Sales >
(
SELECT AVG(Sales)
FROM "Sample - Superstore"
);


-- 2. Highest sales order for each customer (Subquery)

SELECT *
FROM "Sample - Superstore" s

WHERE Sales =
(
SELECT MAX(Sales)

FROM "Sample - Superstore"

WHERE "Customer ID" = s."Customer ID"
);


-- 3. Total sales per customer (CTE)

WITH customer_sales AS
(
SELECT
"Customer Name",

SUM(Sales) AS total_sales

FROM "Sample - Superstore"

GROUP BY "Customer Name"
)

SELECT *
FROM customer_sales;


-- 4. Customers whose total sales are above average (CTE + Subquery)

WITH customer_sales AS
(
SELECT
"Customer Name",

SUM(Sales) AS total_sales

FROM "Sample - Superstore"

GROUP BY "Customer Name"
)

SELECT *

FROM customer_sales

WHERE total_sales >
(
SELECT AVG(total_sales)

FROM customer_sales
);


-- 5. Rank all customers based on total sales (Window Function)

SELECT
"Customer Name",

SUM(Sales) AS total_sales,

RANK() OVER
(
ORDER BY SUM(Sales) DESC
)

AS sales_rank

FROM "Sample - Superstore"

GROUP BY "Customer Name";


-- 6. Assign row numbers to each order within a customer
-- (Window Function + PARTITION BY)

SELECT
"Customer Name",
"Order ID",
Sales,

ROW_NUMBER() OVER
(
PARTITION BY "Customer Name"

ORDER BY Sales DESC
)

AS row_num

FROM "Sample - Superstore";


-- 7. Display Top 3 Customers based on total sales

WITH customer_rank AS
(
SELECT
"Customer Name",

SUM(Sales) AS total_sales,

RANK() OVER
(
ORDER BY SUM(Sales) DESC
)

AS customer_rank

FROM "Sample - Superstore"

GROUP BY "Customer Name"
)

SELECT *

FROM customer_rank

WHERE customer_rank <=3;


-- =========================
-- STEP 3: FINAL COMBINED QUERY
-- JOIN + CTE + WINDOW FUNCTION
-- =========================

WITH customer_sales AS
(
SELECT
o."Customer ID",
c."Customer Name",

SUM(o.Sales) AS total_sales

FROM orders o

JOIN customers c

ON o."Customer ID" = c."Customer ID"

GROUP BY o."Customer ID", c."Customer Name"
)

SELECT
"Customer Name",
total_sales,

RANK() OVER
(
ORDER BY total_sales DESC
)

AS customer_rank

FROM customer_sales;


-- =========================
-- MINI PROJECT:
-- CUSTOMER SALES INSIGHTS
-- =========================

-- Top 5 Customers

SELECT
"Customer Name",

SUM(Sales) AS total_sales

FROM "Sample - Superstore"

GROUP BY "Customer Name"

ORDER BY total_sales DESC

LIMIT 5;


-- Bottom 5 Customers

SELECT
"Customer Name",

SUM(Sales) AS total_sales

FROM "Sample - Superstore"

GROUP BY "Customer Name"

ORDER BY total_sales ASC

LIMIT 5;


-- Customers with only one order

SELECT
"Customer Name"

FROM "Sample - Superstore"

GROUP BY "Customer Name"

HAVING COUNT(DISTINCT "Order ID") = 1;


-- Customers with above-average sales

WITH customer_sales AS
(
SELECT
"Customer Name",

SUM(Sales) AS total_sales

FROM "Sample - Superstore"

GROUP BY "Customer Name"
)

SELECT *

FROM customer_sales

WHERE total_sales >
(
SELECT AVG(total_sales)
FROM customer_sales
);


-- Highest order value per customer

SELECT
"Customer Name",

MAX(Sales) AS highest_order

FROM "Sample - Superstore"

GROUP BY "Customer Name";