CREATE DATABASE retail_sales;
USE retail_sales;

CREATE TABLE category_translation (
  product_category_name VARCHAR(60) PRIMARY KEY,
  product_category_name_english VARCHAR(60));

CREATE TABLE customers (
  customer_id VARCHAR(32) PRIMARY KEY,
  customer_unique_id VARCHAR(32),
  customer_zip_code_prefix INT,
  customer_city VARCHAR(60),
  customer_state CHAR(2));

CREATE TABLE sellers (
  seller_id VARCHAR(32) PRIMARY KEY,
  seller_zip_code_prefix INT,
  seller_city VARCHAR(60),
  seller_state CHAR(2));

CREATE TABLE products (
  product_id VARCHAR(32) PRIMARY KEY,
  product_category_name VARCHAR(60),
  product_name_lenght INT,
  product_description_lenght INT,
  product_photos_qty INT,
  product_weight_g INT,
  product_length_cm INT,
  product_height_cm INT,
  product_width_cm INT);

CREATE TABLE orders (
  order_id VARCHAR(32) PRIMARY KEY,
  customer_id VARCHAR(32),
  order_status VARCHAR(20),
  order_purchase_timestamp DATETIME,
  order_approved_at DATETIME,
  order_delivered_carrier_date DATETIME,
  order_delivered_customer_date DATETIME,
  order_estimated_delivery_date DATETIME);

CREATE TABLE order_items (
  order_id VARCHAR(32),
  order_item_id INT,
  product_id VARCHAR(32),
  seller_id VARCHAR(32),
  shipping_limit_date DATETIME,
  price DECIMAL(10,2),
  freight_value DECIMAL(10,2),
  PRIMARY KEY (order_id, order_item_id));

CREATE TABLE order_payments (
  order_id VARCHAR(32),
  payment_sequential INT,
  payment_type VARCHAR(20),
  payment_installments INT,
  payment_value DECIMAL(10,2),
  PRIMARY KEY (order_id, payment_sequential));

CREATE TABLE order_reviews (
  review_id VARCHAR(32),
  order_id VARCHAR(32),
  review_score INT,
  review_comment_title VARCHAR(255),
  review_comment_message TEXT,
  review_creation_date DATETIME,
  review_answer_timestamp DATETIME);
  
  SHOW TABLES;
  
  USE retail_sales;
SHOW VARIABLES LIKE 'secure_file_priv';

USE retail_sales;

LOAD DATA INFILE 'C:/ProgramData/MySQL/MySQL Server 8.0/Uploads/product_category_name_translation.csv'
INTO TABLE category_translation
FIELDS TERMINATED BY ','
OPTIONALLY ENCLOSED BY '"'
LINES TERMINATED BY '\n'
IGNORE 1 LINES;

SELECT COUNT(*) FROM category_translation;
SELECT * FROM category_translation LIMIT 5;
SELECT * FROM category_translation WHERE product_category_name_english = 'health_beauty';


SELECT product_category_name_english,
       LENGTH(product_category_name_english) AS len
FROM category_translation
WHERE product_category_name = 'alimentos';

USE retail_sales;

TRUNCATE TABLE category_translation;

LOAD DATA INFILE 'C:/ProgramData/MySQL/MySQL Server 8.0/Uploads/product_category_name_translation.csv'
INTO TABLE category_translation
FIELDS TERMINATED BY ','
OPTIONALLY ENCLOSED BY '"'
LINES TERMINATED BY '\r\n'
IGNORE 1 LINES;

TRUNCATE TABLE category_translation;

SELECT COUNT(*) FROM category_translation;

LOAD DATA INFILE 'C:/ProgramData/MySQL/MySQL Server 8.0/Uploads/product_category_name_translation.csv'
INTO TABLE category_translation
FIELDS TERMINATED BY ','
OPTIONALLY ENCLOSED BY '"'
LINES TERMINATED BY '\r\n'
IGNORE 1 LINES;

SELECT COUNT(*) FROM category_translation;

SELECT product_category_name_english,
       LENGTH(product_category_name_english) AS len
FROM category_translation
WHERE product_category_name = 'alimentos';

SELECT COUNT(*) FROM customers;

LOAD DATA INFILE 'C:/ProgramData/MySQL/MySQL Server 8.0/Uploads/olist_customers_dataset.csv'
INTO TABLE customers
FIELDS TERMINATED BY ','
OPTIONALLY ENCLOSED BY '"'
LINES TERMINATED BY '\r\n'
IGNORE 1 LINES;

SELECT COUNT(*) AS customer_ids,
       COUNT(DISTINCT customer_unique_id) AS real_customers
FROM customers;

SELECT customer_state, LENGTH(customer_state) AS len
FROM customers LIMIT 3;

SELECT COUNT(*) FROM customers;

LOAD DATA INFILE 'C:/ProgramData/MySQL/MySQL Server 8.0/Uploads/olist_customers_dataset.csv'
INTO TABLE customers
FIELDS TERMINATED BY ','
OPTIONALLY ENCLOSED BY '"'
LINES TERMINATED BY '\r\n'
IGNORE 1 LINES;

LOAD DATA INFILE 'C:/ProgramData/MySQL/MySQL Server 8.0/Uploads/olist_customers_dataset.csv'
INTO TABLE customers
FIELDS TERMINATED BY ','
OPTIONALLY ENCLOSED BY '"'
LINES TERMINATED BY '\n'
IGNORE 1 LINES;

SELECT COUNT(*) AS customer_ids,
       COUNT(DISTINCT customer_unique_id) AS real_customers
FROM customers;

SELECT customer_state, LENGTH(customer_state) AS len
FROM customers LIMIT 3;

SELECT 'customers' AS table_name, COUNT(*) AS row_count, COUNT(DISTINCT customer_unique_id) AS distinct_ids FROM customers
UNION ALL
SELECT 'sellers', COUNT(*), COUNT(DISTINCT seller_id) FROM sellers;

LOAD DATA INFILE 'C:/ProgramData/MySQL/MySQL Server 8.0/Uploads/olist_sellers_dataset.csv'
INTO TABLE sellers
FIELDS TERMINATED BY ','
OPTIONALLY ENCLOSED BY '"'
LINES TERMINATED BY '\n'
IGNORE 1 LINES;

SELECT COUNT(*) AS sellers, COUNT(DISTINCT seller_id) AS unique_sellers FROM sellers;

SELECT COUNT(*) FROM products;

LOAD DATA INFILE 'C:/ProgramData/MySQL/MySQL Server 8.0/Uploads/olist_products_dataset.csv'
INTO TABLE products
FIELDS TERMINATED BY ','
OPTIONALLY ENCLOSED BY '"'
LINES TERMINATED BY '\n'
IGNORE 1 LINES
(product_id, @cat, @name_len, @desc_len, @photos, @weight, @length, @height, @width)
SET product_category_name       = NULLIF(@cat, ''),
    product_name_lenght         = NULLIF(@name_len, ''),
    product_description_lenght  = NULLIF(@desc_len, ''),
    product_photos_qty          = NULLIF(@photos, ''),
    product_weight_g            = NULLIF(@weight, ''),
    product_length_cm           = NULLIF(@length, ''),
    product_height_cm           = NULLIF(@height, ''),
    product_width_cm            = NULLIF(@width, '');
    

    
    SELECT COUNT(*) AS products,
       COUNT(DISTINCT product_id) AS unique_products,
       SUM(product_category_name IS NULL) AS blank_category,
       SUM(product_weight_g IS NULL) AS blank_weight
FROM products;

SELECT product_width_cm FROM products WHERE product_width_cm IS NOT NULL LIMIT 3;


SELECT COUNT(*) AS products,
       COUNT(DISTINCT product_id) AS unique_products,
       SUM(product_category_name IS NULL) AS blank_category,
       SUM(product_weight_g IS NULL) AS blank_weight
FROM products;

SELECT COUNT(*) FROM orders;


LOAD DATA INFILE 'C:/ProgramData/MySQL/MySQL Server 8.0/Uploads/olist_orders_dataset.csv'
INTO TABLE orders
FIELDS TERMINATED BY ','
OPTIONALLY ENCLOSED BY '"'
LINES TERMINATED BY '\n'
IGNORE 1 LINES
(order_id, customer_id, order_status, @purchase, @approved, @carrier, @delivered, @estimated)
SET order_purchase_timestamp      = NULLIF(@purchase, ''),
    order_approved_at             = NULLIF(@approved, ''),
    order_delivered_carrier_date  = NULLIF(@carrier, ''),
    order_delivered_customer_date = NULLIF(@delivered, ''),
    order_estimated_delivery_date = NULLIF(@estimated, '');
    
    SELECT COUNT(*) AS orders,
       COUNT(DISTINCT order_id) AS unique_orders,
       SUM(order_delivered_customer_date IS NULL) AS no_delivery_date,
       MIN(order_purchase_timestamp) AS first_order,
       MAX(order_purchase_timestamp) AS last_order
FROM orders;

SELECT order_status, COUNT(*) AS n
FROM orders GROUP BY order_status ORDER BY n DESC;

SELECT COUNT(*) FROM order_items;

LOAD DATA INFILE 'C:/ProgramData/MySQL/MySQL Server 8.0/Uploads/olist_order_items_dataset.csv'
INTO TABLE order_items
FIELDS TERMINATED BY ','
OPTIONALLY ENCLOSED BY '"'
LINES TERMINATED BY '\n'
IGNORE 1 LINES
(order_id, order_item_id, product_id, seller_id, @shipping, price, freight_value)
SET shipping_limit_date = NULLIF(@shipping, '');

SELECT COUNT(*) AS item_rows,
       COUNT(DISTINCT order_id) AS orders_with_items,
       ROUND(SUM(price), 2) AS total_price,
       MIN(price) AS min_price,
       MAX(price) AS max_price
FROM order_items;

SELECT COUNT(*) FROM order_payments;
LOAD DATA INFILE 'C:/ProgramData/MySQL/MySQL Server 8.0/Uploads/olist_order_payments_dataset.csv'
INTO TABLE order_payments
FIELDS TERMINATED BY ','
OPTIONALLY ENCLOSED BY '"'
LINES TERMINATED BY '\n'
IGNORE 1 LINES;

SELECT COUNT(*) AS payment_rows,
       COUNT(DISTINCT order_id) AS orders_paid,
       ROUND(SUM(payment_value), 2) AS total_paid
FROM order_payments;

SELECT payment_type, COUNT(*) AS n
FROM order_payments GROUP BY payment_type ORDER BY n DESC;

SELECT COUNT(*) FROM order_reviews;

LOAD DATA INFILE 'C:/ProgramData/MySQL/MySQL Server 8.0/Uploads/olist_order_reviews_dataset.csv'
INTO TABLE order_reviews
FIELDS TERMINATED BY ','
OPTIONALLY ENCLOSED BY '"'
LINES TERMINATED BY '\n'
IGNORE 1 LINES
(review_id, order_id, review_score, @title, @message, @created, @answered)
SET review_comment_title    = NULLIF(@title, ''),
    review_comment_message  = NULLIF(@message, ''),
    review_creation_date    = NULLIF(@created, ''),
    review_answer_timestamp = NULLIF(REPLACE(@answered, '\r', ''), '');
    
    SELECT COUNT(*) AS review_rows,
       COUNT(DISTINCT order_id) AS orders_reviewed,
       SUM(review_comment_message IS NULL) AS no_comment
FROM order_reviews;

SELECT review_score, COUNT(*) AS n
FROM order_reviews GROUP BY review_score ORDER BY review_score;

LOAD DATA INFILE 'C:/ProgramData/MySQL/MySQL Server 8.0/Uploads/olist_order_reviews_dataset.csv'
INTO TABLE order_reviews
FIELDS TERMINATED BY ','
OPTIONALLY ENCLOSED BY '"'
ESCAPED BY ''
LINES TERMINATED BY '\n'
IGNORE 1 LINES
(review_id, order_id, review_score, @title, @message, @created, @answered)
SET review_comment_title    = NULLIF(@title, ''),
    review_comment_message  = NULLIF(@message, ''),
    review_creation_date    = NULLIF(@created, ''),
    review_answer_timestamp = NULLIF(REPLACE(@answered, '\r', ''), '');

SELECT COUNT(*) AS review_rows,
       COUNT(DISTINCT order_id) AS orders_reviewed,
       SUM(review_comment_message IS NULL) AS no_comment
FROM order_reviews;

SELECT review_score, COUNT(*) AS n
FROM order_reviews GROUP BY review_score ORDER BY review_score;

SELECT 'category_translation' AS table_name, COUNT(*) AS row_count FROM category_translation
UNION ALL SELECT 'customers', COUNT(*) FROM customers
UNION ALL SELECT 'sellers', COUNT(*) FROM sellers
UNION ALL SELECT 'products', COUNT(*) FROM products
UNION ALL SELECT 'orders', COUNT(*) FROM orders
UNION ALL SELECT 'order_items', COUNT(*) FROM order_items
UNION ALL SELECT 'order_payments', COUNT(*) FROM order_payments
UNION ALL SELECT 'order_reviews', COUNT(*) FROM order_reviews;

SELECT MIN(order_purchase_timestamp) AS first_order,
       MAX(order_purchase_timestamp) AS last_order,
       SUM(order_delivered_customer_date IS NULL) AS no_delivery_date
FROM orders;


SELECT COUNT(DISTINCT order_id) AS orders_paid,
       ROUND(SUM(payment_value), 2) AS total_paid
FROM order_payments;



