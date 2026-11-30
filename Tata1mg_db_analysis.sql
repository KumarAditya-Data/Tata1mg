USE tata1mg_db

-- QUESTION NUMBER 1
-- For October 2026, find total orders, delivered orders, revenue and average order value (AOV)------


SELECT
COUNT(*) AS total_order,
SUM(order_status = 'Delivered') AS delivered_orders,
CONCAT('₹',ROUND(SUM(CASE WHEN order_status = 'Delivered' THEN order_value END), 2)) AS revenue,
CONCAT('₹',ROUND(AVG(CASE WHEN order_status ='Delivered' THEN order_value END), 2)) AS aov
FROM orders
WHERE order_datetime >= '2026-10-01'
AND order_datetime < '2026-11-01'
    
--     8% of October’s orders never became revenue: they were cancelled or returned.​
    
    --------------------------------------------------------------------------------------------------------------------------------------------------
-- QUESTION NUMBER 2
--     List the top 10 cities by number of orders, with each city’s % share of all orders.​--------

SELECT 
cite.city_name,
COUNT(orders.order_id) As total_order,
CONCAT(ROUND(COUNT(orders.order_id)/
(SELECT COUNT(orders.order_id) from orders)*100, 2),'%') AS share_persent
FROM cities cite
JOIN customers
ON cite.city_id=customers.city_id
JOIN orders
ON customers.customer_id=orders.customer_id
GROUP BY cite.city_name
ORDER BY total_order desc
LIMIT 10

-- Delhi, Bengaluru and Mumbai together bring 45% of all orders.​
--------------------------------------------------------------------------------------------------------------------------------------------------
-- QUESTION NUMBER 3
-- For each express city, find the % of express orders delivered after 60 minutes.​

WITH time1 AS
(SELECT 
cities.city_name,
TIMESTAMPDIFF(MINUTE, orders.order_datetime, orders.delivered_datetime) minutes_taken 
FROM cities
JOIN customers
USING(city_id)
JOIN orders
USING(customer_id)
WHERE orders.delivery_type = 'Express')
SELECT city_name, 
Round((sum(minutes_taken >60)/count(minutes_taken))*100, 2) Persent_of_late_Express_orders
FROM time1
GROUP BY city_name
ORDER BY Persent_of_late_Express_orders DESC

-- Pune breaches the promise 3.5× as often as the next city. This is a Pune problem, not a national one.​
--------------------------------------------------------------------------------------------------------------------------------------------------
-- QUESTION NUMBER 4

-- Compare Fever & Cold sales in Sep–Oct 2026 with Sep–Oct 2025, by region, with YoY growth %.​

WITH cte1 AS( SELECT
cities.region,
orders.order_datetime,
order_items.quantity*order_items.unit_price AS sales
FROM cities
JOIN customers
USING(city_id)
JOIN orders
USING(customer_id)
JOIN order_items
USING(order_id)
JOIN products
USING(product_id)
WHERE products.category = 'Fever & Cold'
AND order_items.item_status = 'fulfilled'),

cte2025 AS ( SELECT region, sum(sales) AS sale_25
FROM cte1
WHERE order_datetime >= '2025-09-01' AND order_datetime <= '2025-10-31'
GROUP BY region),

cte2026 AS (SELECT region, sum(sales) AS sale_26
FROM cte1
WHERE order_datetime >= '2026-09-01' AND order_datetime <= '2026-10-31'
GROUP BY region)

SELECT cte2025.region,cte2025.sale_25,cte2026.sale_26,
ROUND(((cte2026.sale_26-cte2025.sale_25)/cte2025.sale_25)*100, 2) yoy
FROM cte2025 JOIN cte2026
USING(region)
ORDER BY yoy DESC

-- North India nearly doubled. Every other region grew at roughly the pace of the business.​
--------------------------------------------------------------------------------------------------------------------------------------------------
-- QUESTION NUMBER 5

-- For Sep-Oct 2026, list Fever & Cold products marked Out of stock, with orders affected and units lost, by city.

SELECT cities.city_name,
products.product_name,
COUNT( DISTINCT order_items.order_id) AS orders_affected,
SUM(order_items.quantity) AS unit_lost
FROM order_items
JOIN orders
USING(order_id)
JOIN products
USING(product_id)
JOIN customers
USING(customer_id)
JOIN cities
USING(city_id)
WHERE products.category = 'Fever & Cold'
AND order_items.item_status = 'Out of Stock'
AND orders.order_datetime >= '2026-09-01'
AND orders.order_datetime < '2026-11-01'
GROUP BY cities.city_name, products.product_name
HAVING count( DISTINCT order_items.order_id) >= 5
ORDER BY -- unit_lost desc,
orders_affected DESC
-- LIMIT 5

-- The same three products, in the same two cites, in the same weeks as the dengue wave. Demand was there; stock was not.

--------------------------------------------------------------------------------------------------------------------------------------------------
-- QUESTION NUMBER 6

-- Rank phlebotomists within each city by completed collections. Return ranks 1 to 3, include ties.

WITH phlebotomists_count AS 
(SELECT cities.city_name,
phlebotomists.phlebotomist_id,
phlebotomists.phlebotomist_name,
count(lab_bookings.booking_id) AS Complete_collections
FROM lab_bookings
JOIN phlebotomists
USING(phlebotomist_id)
JOIN cities
USING(city_id)
WHERE lab_bookings.collection_status = 'Collected'
GROUP BY cities.city_name,
phlebotomists.phlebotomist_id,
phlebotomists.phlebotomist_name), 

ranked_phlebotomists AS (
SELECT city_name,
phlebotomist_id,
phlebotomist_name,
Complete_collections,
DENSE_RANK() OVER (PARTITION BY city_name ORDER BY Complete_collections DESC) AS city_rank
FROM phlebotomists_count)

SELECT 
city_rank,
phlebotomist_id,
phlebotomist_name,
city_name,
Complete_collections
FROM ranked_phlebotomists
WHERE city_rank <= 3

-- Phlebotomists in Delhi achieved a marginally higher success rate in patient blood sample collections compared to other regions.


--------------------------------------------------------------------------------------------------------------------------------------------------
-- QUESTION NUMBER 7

-- By category, find items switched to a cheaper generic, the % switched, and total customer savings.

SELECT 
p.category,
COUNT(orig.product_id) AS items_switched,
CONCAT(ROUND(
100.0 * COUNT(orig.product_id) / COUNT(oi.order_item_id), 2),'%') AS pct_switched,
ROUND(SUM((orig.selling_price - p.selling_price) * oi.quantity),2) AS total_customer_savings
FROM order_items oi
JOIN products p 
ON oi.product_id = p.product_id
LEFT JOIN products orig 
ON oi.substituted_from_product_id = orig.product_id
AND p.brand_type = 'Generic'
AND p.selling_price < orig.selling_price
GROUP BY p.category
ORDER BY total_customer_savings DESC
limit 5;

-- Generic substitution drives substantial value in chronic care, generating ₹2,79,206.36 in cumulative savings for diabetes patients and
--  achieving an 18.59% conversion rate to lower-cost alternatives within cardiac medications.
