-- ============================================
-- RetailIQ: Create Typed Staging Tables
-- ============================================

\set ON_ERROR_STOP on
\timing on

-- 1. CUSTOMERS
CREATE TABLE staging.customers AS
SELECT
    customer_id,
    customer_unique_id,
    customer_zip_code_prefix,
    customer_city,
    customer_state
FROM raw.customers;

ALTER TABLE staging.customers
ADD PRIMARY KEY (customer_id);


-- 2. ORDERS
CREATE TABLE staging.orders AS
SELECT
    order_id,
    customer_id,
    order_status,
    NULLIF(order_purchase_timestamp, '')::TIMESTAMP
        AS order_purchase_timestamp,
    NULLIF(order_approved_at, '')::TIMESTAMP
        AS order_approved_at,
    NULLIF(order_delivered_carrier_date, '')::TIMESTAMP
        AS order_delivered_carrier_date,
    NULLIF(order_delivered_customer_date, '')::TIMESTAMP
        AS order_delivered_customer_date,
    NULLIF(order_estimated_delivery_date, '')::TIMESTAMP
        AS order_estimated_delivery_date
FROM raw.orders;

ALTER TABLE staging.orders
ADD PRIMARY KEY (order_id);


-- 3. PRODUCTS
CREATE TABLE staging.products AS
SELECT
    product_id,
    product_category_name,
    NULLIF(product_name_lenght, '')::INTEGER
        AS product_name_length,
    NULLIF(product_description_lenght, '')::INTEGER
        AS product_description_length,
    NULLIF(product_photos_qty, '')::INTEGER
        AS product_photos_qty,
    NULLIF(product_weight_g, '')::INTEGER
        AS product_weight_g,
    NULLIF(product_length_cm, '')::INTEGER
        AS product_length_cm,
    NULLIF(product_height_cm, '')::INTEGER
        AS product_height_cm,
    NULLIF(product_width_cm, '')::INTEGER
        AS product_width_cm
FROM raw.products;

ALTER TABLE staging.products
ADD PRIMARY KEY (product_id);


-- 4. SELLERS
CREATE TABLE staging.sellers AS
SELECT
    seller_id,
    seller_zip_code_prefix,
    seller_city,
    seller_state
FROM raw.sellers;

ALTER TABLE staging.sellers
ADD PRIMARY KEY (seller_id);


-- 5. ORDER ITEMS
CREATE TABLE staging.order_items AS
SELECT
    order_id,
    NULLIF(order_item_id, '')::INTEGER AS order_item_id,
    product_id,
    seller_id,
    NULLIF(shipping_limit_date, '')::TIMESTAMP
        AS shipping_limit_date,
    NULLIF(price, '')::NUMERIC(12,2) AS price,
    NULLIF(freight_value, '')::NUMERIC(12,2) AS freight_value
FROM raw.order_items;

ALTER TABLE staging.order_items
ADD PRIMARY KEY (order_id, order_item_id);


-- 6. PAYMENTS
CREATE TABLE staging.payments AS
SELECT
    order_id,
    NULLIF(payment_sequential, '')::INTEGER AS payment_sequential,
    payment_type,
    NULLIF(payment_installments, '')::INTEGER
        AS payment_installments,
    NULLIF(payment_value, '')::NUMERIC(12,2) AS payment_value
FROM raw.payments;

ALTER TABLE staging.payments
ADD PRIMARY KEY (order_id, payment_sequential);


-- 7. REVIEWS
CREATE TABLE staging.reviews AS
SELECT
    ROW_NUMBER() OVER () AS review_record_id,
    review_id,
    order_id,
    NULLIF(review_score, '')::INTEGER AS review_score,
    NULLIF(review_comment_title, '') AS review_comment_title,
    NULLIF(review_comment_message, '') AS review_comment_message,
    NULLIF(review_creation_date, '')::TIMESTAMP
        AS review_creation_date,
    NULLIF(review_answer_timestamp, '')::TIMESTAMP
        AS review_answer_timestamp
FROM raw.reviews;

ALTER TABLE staging.reviews
ADD PRIMARY KEY (review_record_id);

ALTER TABLE staging.reviews
ADD CONSTRAINT uq_reviews_review_order
UNIQUE (review_id, order_id);


-- 8. GEOLOCATION
CREATE TABLE staging.geolocation AS
SELECT
    geolocation_zip_code_prefix,
    NULLIF(geolocation_lat, '')::NUMERIC(10,6)
        AS geolocation_lat,
    NULLIF(geolocation_lng, '')::NUMERIC(10,6)
        AS geolocation_lng,
    geolocation_city,
    geolocation_state
FROM raw.geolocation;


-- 9. CATEGORY TRANSLATION
CREATE TABLE staging.category_translation AS
SELECT
    product_category_name,
    product_category_name_english
FROM raw.category_translation;

ALTER TABLE staging.category_translation
ADD PRIMARY KEY (product_category_name);


\echo 'All staging tables created successfully.'