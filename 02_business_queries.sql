USE retail_sales;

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

SELECT p.*, o.order_status
FROM order_payments p
JOIN orders o ON o.order_id = p.order_id
WHERE p.payment_type = 'not_defined';

-- 1. Add freight to price, all orders
SELECT ROUND(SUM(price), 2) AS total_price,
       ROUND(SUM(freight_value), 2) AS total_freight,
       ROUND(SUM(price + freight_value), 2) AS price_plus_freight
FROM order_items;

-- 2. Same comparison, delivered orders only
SELECT ROUND(SUM(oi.price + oi.freight_value), 2) AS items_total,
       (SELECT ROUND(SUM(p.payment_value), 2)
        FROM order_payments p
        JOIN orders o2 ON o2.order_id = p.order_id
        WHERE o2.order_status = 'delivered') AS paid_total
FROM order_items oi
JOIN orders o ON o.order_id = oi.order_id
WHERE o.order_status = 'delivered';


SELECT COUNT(DISTINCT o.order_id) AS delivered_orders,
       ROUND(SUM(oi.price), 2) AS revenue,
       ROUND(SUM(oi.freight_value), 2) AS freight,
       ROUND(SUM(oi.price) / COUNT(DISTINCT o.order_id), 2) AS avg_order_value
FROM orders o
JOIN order_items oi ON oi.order_id = o.order_id
WHERE o.order_status = 'delivered';

WITH monthly AS (
    SELECT DATE_FORMAT(o.order_purchase_timestamp, '%Y-%m') AS order_month,
           COUNT(DISTINCT o.order_id) AS orders,
           ROUND(SUM(oi.price), 2) AS revenue
    FROM orders o
    JOIN order_items oi ON oi.order_id = o.order_id
    WHERE o.order_status = 'delivered'
      AND o.order_purchase_timestamp >= '2017-01-01'
      AND o.order_purchase_timestamp <  '2018-09-01'
    GROUP BY order_month
)
SELECT order_month,
       orders,
       revenue,
       ROUND(revenue / orders, 2) AS avg_order_value,
       ROUND((revenue - LAG(revenue) OVER (ORDER BY order_month))
             / LAG(revenue) OVER (ORDER BY order_month) * 100, 1) AS mom_growth_pct
FROM monthly
ORDER BY order_month;


SELECT YEAR(o.order_purchase_timestamp) AS yr,
       ROUND(SUM(oi.price), 2) AS revenue_jan_aug
FROM orders o
JOIN order_items oi ON oi.order_id = o.order_id
WHERE o.order_status = 'delivered'
  AND MONTH(o.order_purchase_timestamp) BETWEEN 1 AND 8
  AND YEAR(o.order_purchase_timestamp) IN (2017, 2018)
GROUP BY yr;

SELECT COALESCE(t.product_category_name_english,
                p.product_category_name,
                'unknown') AS category,
       COUNT(DISTINCT o.order_id) AS orders,
       ROUND(SUM(oi.price), 2) AS revenue,
       ROUND(100 * SUM(oi.price) / SUM(SUM(oi.price)) OVER (), 1) AS pct_of_revenue
FROM orders o
JOIN order_items oi ON oi.order_id = o.order_id
JOIN products p ON p.product_id = oi.product_id
LEFT JOIN category_translation t
       ON t.product_category_name = p.product_category_name
WHERE o.order_status = 'delivered'
GROUP BY category
ORDER BY revenue DESC
LIMIT 10;


SELECT COALESCE(t.product_category_name_english, p.product_category_name, 'unknown') AS category,
       ROUND(SUM(oi.price), 2) AS revenue,
       ROUND(100 * SUM(oi.price) / 13221498.11, 2) AS pct_of_revenue
FROM orders o
JOIN order_items oi ON oi.order_id = o.order_id
JOIN products p ON p.product_id = oi.product_id
LEFT JOIN category_translation t ON t.product_category_name = p.product_category_name
WHERE o.order_status = 'delivered'
  AND (t.product_category_name_english IS NULL)
GROUP BY category
ORDER BY revenue DESC
LIMIT 10;


SELECT c.customer_state,
       COUNT(DISTINCT o.order_id) AS orders,
       ROUND(SUM(oi.price), 2) AS revenue,
       ROUND(100 * SUM(oi.price) / SUM(SUM(oi.price)) OVER (), 1) AS pct_of_revenue
FROM orders o
JOIN customers c ON c.customer_id = o.customer_id
JOIN order_items oi ON oi.order_id = o.order_id
WHERE o.order_status = 'delivered'
GROUP BY c.customer_state
ORDER BY revenue DESC
LIMIT 10;

SELECT oi.seller_id,
       s.seller_state,
       COUNT(DISTINCT o.order_id) AS orders,
       ROUND(SUM(oi.price), 2) AS revenue,
       ROUND(100 * SUM(oi.price) / 13221498.11, 2) AS pct_of_revenue
FROM orders o
JOIN order_items oi ON oi.order_id = o.order_id
JOIN sellers s ON s.seller_id = oi.seller_id
WHERE o.order_status = 'delivered'
GROUP BY oi.seller_id, s.seller_state
ORDER BY revenue DESC
LIMIT 10;

SELECT COUNT(*) AS customers,
       SUM(n_orders > 1) AS repeat_customers,
       ROUND(100 * AVG(n_orders > 1), 1) AS pct_repeat
FROM (
    SELECT c.customer_unique_id, COUNT(DISTINCT o.order_id) AS n_orders
    FROM orders o
    JOIN customers c ON c.customer_id = o.customer_id
    WHERE o.order_status = 'delivered'
    GROUP BY c.customer_unique_id
) t;

SELECT CASE WHEN o.order_delivered_customer_date > o.order_estimated_delivery_date
            THEN 'late' ELSE 'on_time' END AS delivery,
       COUNT(*) AS reviews,
       ROUND(AVG(r.review_score), 2) AS avg_score,
       ROUND(100 * AVG(r.review_score = 1), 1) AS pct_1star
FROM orders o
JOIN order_reviews r ON r.order_id = o.order_id
WHERE o.order_status = 'delivered'
  AND o.order_delivered_customer_date IS NOT NULL
GROUP BY delivery;

SELECT CASE
         WHEN o.order_delivered_customer_date <= o.order_estimated_delivery_date THEN '1. on time'
         WHEN DATEDIFF(o.order_delivered_customer_date, o.order_estimated_delivery_date) <= 3 THEN '2. 1-3 days late'
         WHEN DATEDIFF(o.order_delivered_customer_date, o.order_estimated_delivery_date) <= 7 THEN '3. 4-7 days late'
         ELSE '4. 8+ days late'
       END AS delivery_band,
       COUNT(*) AS reviews,
       ROUND(AVG(r.review_score), 2) AS avg_score,
       ROUND(100 * AVG(r.review_score = 1), 1) AS pct_1star
FROM orders o
JOIN order_reviews r ON r.order_id = o.order_id
WHERE o.order_status = 'delivered'
  AND o.order_delivered_customer_date IS NOT NULL
GROUP BY delivery_band
ORDER BY delivery_band;

SELECT p.payment_type,
       COUNT(DISTINCT p.order_id) AS orders,
       ROUND(SUM(p.payment_value), 2) AS paid,
       ROUND(100 * SUM(p.payment_value) / SUM(SUM(p.payment_value)) OVER (), 1) AS pct_of_paid
FROM order_payments p
JOIN orders o ON o.order_id = p.order_id
WHERE o.order_status = 'delivered'
GROUP BY p.payment_type
ORDER BY paid DESC;

SELECT COUNT(*) AS payment_rows,
       COUNT(DISTINCT order_id) AS orders_paid,
       ROUND(SUM(payment_value), 2) AS total_paid
FROM order_payments;

SELECT 'products' AS check_name,
       COUNT(*) AS a,
       COUNT(DISTINCT product_id) AS b,
       SUM(product_category_name IS NULL) AS c
FROM products
UNION ALL
SELECT 'payments',
       COUNT(*),
       COUNT(DISTINCT order_id),
       ROUND(SUM(payment_value), 2)
FROM order_payments;



USE retail_sales;

SELECT o.order_id,
       oi.order_item_id,
       DATE_FORMAT(o.order_purchase_timestamp, '%Y-%m') AS order_month,
       YEAR(o.order_purchase_timestamp) AS order_year,
       c.customer_state,
       COALESCE(t.product_category_name_english,
                p.product_category_name, 'unknown') AS category,
       oi.price,
       oi.freight_value,
       CASE
         WHEN o.order_delivered_customer_date IS NULL THEN 'no delivery date'
         WHEN o.order_delivered_customer_date <= o.order_estimated_delivery_date THEN '1. on time'
         WHEN DATEDIFF(o.order_delivered_customer_date, o.order_estimated_delivery_date) <= 3 THEN '2. 1-3 days late'
         WHEN DATEDIFF(o.order_delivered_customer_date, o.order_estimated_delivery_date) <= 7 THEN '3. 4-7 days late'
         ELSE '4. 8+ days late'
       END AS delivery_band,
       r.review_score
FROM orders o
JOIN order_items oi ON oi.order_id = o.order_id
JOIN customers c ON c.customer_id = o.customer_id
JOIN products p ON p.product_id = oi.product_id
LEFT JOIN category_translation t ON t.product_category_name = p.product_category_name
LEFT JOIN (SELECT order_id, AVG(review_score) AS review_score
           FROM order_reviews GROUP BY order_id) r ON r.order_id = o.order_id
WHERE o.order_status = 'delivered';