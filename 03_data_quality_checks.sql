USE retail_sales;

SELECT COUNT(*) AS customer_ids,
       COUNT(DISTINCT customer_unique_id) AS real_customers
FROM customers;

SELECT MIN(order_purchase_timestamp) AS first_order,
       MAX(order_purchase_timestamp) AS last_order,
       SUM(order_delivered_customer_date IS NULL) AS no_delivery_date
FROM orders;

SELECT order_status, COUNT(*) AS n
FROM orders GROUP BY order_status ORDER BY n DESC;

SELECT COUNT(*) AS item_rows,
       COUNT(DISTINCT order_id) AS orders_with_items,
       ROUND(SUM(price), 2) AS total_price,
       MIN(price) AS min_price,
       MAX(price) AS max_price
FROM order_items;

SELECT COUNT(*) AS payment_rows,
       COUNT(DISTINCT order_id) AS orders_paid,
       ROUND(SUM(payment_value), 2) AS total_paid
FROM order_payments;

SELECT payment_type, COUNT(*) AS n
FROM order_payments GROUP BY payment_type ORDER BY n DESC;


SELECT COUNT(*) AS review_rows,
       COUNT(DISTINCT order_id) AS orders_reviewed,
       SUM(review_comment_message IS NULL) AS no_comment
FROM order_reviews;

SELECT review_score, COUNT(*) AS n
FROM order_reviews GROUP BY review_score ORDER BY review_score;

SELECT DATE_FORMAT(order_purchase_timestamp, '%Y-%m') AS order_month,
       COUNT(*) AS orders
FROM orders
GROUP BY order_month
ORDER BY order_month;

SELECT order_status,
       COUNT(*) AS orders,
       SUM(order_delivered_customer_date IS NULL) AS no_delivery_date,
       SUM(order_delivered_customer_date IS NOT NULL) AS has_delivery_date
FROM orders
GROUP BY order_status
ORDER BY orders DESC;

SELECT o.order_status, COUNT(*) AS orders_without_items
FROM orders o
LEFT JOIN order_items oi ON oi.order_id = o.order_id
WHERE oi.order_id IS NULL
GROUP BY o.order_status
ORDER BY orders_without_items DESC;

SELECT p.*, o.order_status
FROM order_payments p
JOIN orders o ON o.order_id = p.order_id
WHERE p.payment_type = 'not_defined';

SELECT ROUND(SUM(price), 2) AS total_price,
       ROUND(SUM(freight_value), 2) AS total_freight,
       ROUND(SUM(price + freight_value), 2) AS price_plus_freight
FROM order_items;

SELECT ROUND(SUM(oi.price + oi.freight_value), 2) AS items_total,
       (SELECT ROUND(SUM(p.payment_value), 2)
        FROM order_payments p
        JOIN orders o2 ON o2.order_id = p.order_id
        WHERE o2.order_status = 'delivered') AS paid_total
FROM order_items oi
JOIN orders o ON o.order_id = oi.order_id
WHERE o.order_status = 'delivered';


SELECT COALESCE(t.product_category_name_english, p.product_category_name, 'unknown') AS category,
       ROUND(SUM(oi.price), 2) AS revenue,
       ROUND(100 * SUM(oi.price) / 13221498.11, 2) AS pct_of_revenue
FROM orders o
JOIN order_items oi ON oi.order_id = o.order_id
JOIN products p ON p.product_id = oi.product_id
LEFT JOIN category_translation t ON t.product_category_name = p.product_category_name
WHERE o.order_status = 'delivered'
  AND (t.product_category_name_english IS NULL)
GROUP BY category;


USE retail_sales;

SELECT COUNT(*) AS expected_rows
FROM order_items oi
JOIN orders o ON o.order_id = oi.order_id
WHERE o.order_status = 'delivered';


SELECT 'order_id','order_item_id','order_month','order_year','customer_state',
       'category','price','freight_value','delivery_band','review_score'
UNION ALL
SELECT o.order_id,
       oi.order_item_id,
       DATE_FORMAT(o.order_purchase_timestamp, '%Y-%m'),
       YEAR(o.order_purchase_timestamp),
       c.customer_state,
       COALESCE(t.product_category_name_english, p.product_category_name, 'unknown'),
       oi.price,
       oi.freight_value,
       CASE
         WHEN o.order_delivered_customer_date IS NULL THEN 'no delivery date'
         WHEN o.order_delivered_customer_date <= o.order_estimated_delivery_date THEN '1. on time'
         WHEN DATEDIFF(o.order_delivered_customer_date, o.order_estimated_delivery_date) <= 3 THEN '2. 1-3 days late'
         WHEN DATEDIFF(o.order_delivered_customer_date, o.order_estimated_delivery_date) <= 7 THEN '3. 4-7 days late'
         ELSE '4. 8+ days late'
       END,
       IFNULL(r.review_score, '')
FROM orders o
JOIN order_items oi ON oi.order_id = o.order_id
JOIN customers c ON c.customer_id = o.customer_id
JOIN products p ON p.product_id = oi.product_id
LEFT JOIN category_translation t ON t.product_category_name = p.product_category_name
LEFT JOIN (SELECT order_id, AVG(review_score) AS review_score
           FROM order_reviews GROUP BY order_id) r ON r.order_id = o.order_id
WHERE o.order_status = 'delivered'
INTO OUTFILE 'C:/ProgramData/MySQL/MySQL Server 8.0/Uploads/sales_detail_full.csv'
FIELDS TERMINATED BY ',' OPTIONALLY ENCLOSED BY '"'
LINES TERMINATED BY '\r\n';


