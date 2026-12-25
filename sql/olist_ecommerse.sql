CREATE SCHEMA IF NOT EXISTS olist;

CREATE TABLE olist.customers (
    customer_id VARCHAR(32) PRIMARY KEY,
    customer_unique_id VARCHAR(32) NOT NULL,
    customer_zip_code_prefix INTEGER,
    customer_city VARCHAR(100),
    customer_state CHAR(2)
);

CREATE TABLE olist.orders (
    order_id VARCHAR(32) PRIMARY KEY,
    customer_id VARCHAR(32) NOT NULL,
    order_status VARCHAR(20),
    order_purchase_timestamp TIMESTAMP,
    order_approved_at TIMESTAMP,
    order_delivered_carrier_date TIMESTAMP,
    order_delivered_customer_date TIMESTAMP,
    order_estimated_delivery_date TIMESTAMP,

    CONSTRAINT fk_orders_customers
        FOREIGN KEY (customer_id)
        REFERENCES olist.customers(customer_id)
);

CREATE TABLE olist.products (
    product_id VARCHAR(32) PRIMARY KEY,
    product_category_name VARCHAR(100),
    product_name_lenght INTEGER,
    product_description_lenght INTEGER,
    product_photos_qty INTEGER,
    product_weight_g NUMERIC(10,2),
    product_length_cm NUMERIC(10,2),
    product_height_cm NUMERIC(10,2),
    product_width_cm NUMERIC(10,2)
);

CREATE TABLE olist.sellers (
    seller_id VARCHAR(32) PRIMARY KEY,
    seller_zip_code_prefix INTEGER,
    seller_city VARCHAR(100),
    seller_state CHAR(2)
);

CREATE TABLE olist.order_items (
    order_id VARCHAR(32) NOT NULL,
    order_item_id INTEGER NOT NULL,
    product_id VARCHAR(32),
    seller_id VARCHAR(32),
    shipping_limit_date TIMESTAMP,
    price NUMERIC(12,2),
    freight_value NUMERIC(12,2),

    CONSTRAINT pk_order_items
        PRIMARY KEY (order_id, order_item_id),

    CONSTRAINT fk_order_items_orders
        FOREIGN KEY (order_id)
        REFERENCES olist.orders(order_id),

    CONSTRAINT fk_order_items_products
        FOREIGN KEY (product_id)
        REFERENCES olist.products(product_id),

    CONSTRAINT fk_order_items_sellers
        FOREIGN KEY (seller_id)
        REFERENCES olist.sellers(seller_id)
);

CREATE TABLE olist.payments (
    order_id VARCHAR(32) NOT NULL,
    payment_sequential INTEGER NOT NULL,
    payment_type VARCHAR(30),
    payment_installments INTEGER,
    payment_value NUMERIC(12,2),

    CONSTRAINT pk_payments
        PRIMARY KEY (order_id, payment_sequential),

    CONSTRAINT fk_payments_orders
        FOREIGN KEY (order_id)
        REFERENCES olist.orders(order_id)
);

CREATE TABLE olist.reviews (
    review_id VARCHAR(32) NOT NULL,
    order_id VARCHAR(32) NOT NULL,
    review_score INTEGER,
    review_comment_title TEXT,
    review_comment_message TEXT,
    review_creation_date TIMESTAMP,
    review_answer_timestamp TIMESTAMP,

    CONSTRAINT pk_reviews
        PRIMARY KEY (review_id, order_id),

    CONSTRAINT fk_reviews_orders
        FOREIGN KEY (order_id)
        REFERENCES olist.orders(order_id)
);

CREATE TABLE olist.category_translation (
    product_category_name VARCHAR(100) PRIMARY KEY,
    product_category_name_english VARCHAR(100)
);

SELECT 'customers' AS table_name, COUNT(*) AS total_rows FROM olist.customers
UNION ALL
SELECT 'orders', COUNT(*) FROM olist.orders
UNION ALL
SELECT 'products', COUNT(*) FROM olist.products
UNION ALL
SELECT 'sellers', COUNT(*) FROM olist.sellers
UNION ALL
SELECT 'order_items', COUNT(*) FROM olist.order_items
UNION ALL
SELECT 'payments', COUNT(*) FROM olist.payments
UNION ALL
SELECT 'reviews', COUNT(*) FROM olist.reviews
UNION ALL
SELECT 'category_translation', COUNT(*) FROM olist.category_translation
ORDER BY table_name;

SELECT
    COUNT(*) AS total_orders,
    COUNT(*) FILTER (
        WHERE order_status = 'delivered'
    ) AS delivered_orders,
    COUNT(*) FILTER (
        WHERE order_status = 'canceled'
    ) AS canceled_orders,
    ROUND(
        SUM(total_sales)::NUMERIC, 2
    ) AS total_sales,
    ROUND(
        SUM(total_freight)::NUMERIC, 2
    ) AS total_freight,
    ROUND(
        AVG(total_sales)::NUMERIC, 2
    ) AS average_order_value
FROM (
    SELECT
        o.order_id,
        o.order_status,
        SUM(oi.price) AS total_sales,
        SUM(oi.freight_value) AS total_freight
    FROM olist.orders o
    LEFT JOIN olist.order_items oi
        ON o.order_id = oi.order_id
    GROUP BY o.order_id, o.order_status
) AS order_summary;

SELECT
    DATE_TRUNC('month', o.order_purchase_timestamp)::DATE AS order_month,
    COUNT(DISTINCT o.order_id) AS total_orders,
    COUNT(DISTINCT o.order_id) FILTER (
        WHERE o.order_status = 'delivered'
    ) AS delivered_orders,
    ROUND(SUM(oi.price)::NUMERIC, 2) AS total_sales,
    ROUND(
        (SUM(oi.price) / NULLIF(COUNT(DISTINCT o.order_id), 0))::NUMERIC,
        2
    ) AS average_order_value
FROM olist.orders o
JOIN olist.order_items oi
    ON o.order_id = oi.order_id
GROUP BY DATE_TRUNC('month', o.order_purchase_timestamp)
ORDER BY order_month;

SELECT
    DATE_TRUNC('month', o.order_purchase_timestamp)::DATE AS order_month,
    COUNT(DISTINCT o.order_id) AS total_orders,
    COUNT(DISTINCT o.order_id) FILTER (
        WHERE o.order_status = 'delivered'
    ) AS delivered_orders,
    ROUND(SUM(oi.price)::NUMERIC, 2) AS total_sales,
    ROUND(
        (SUM(oi.price) / NULLIF(COUNT(DISTINCT o.order_id), 0))::NUMERIC,
        2
    ) AS average_order_value
FROM olist.orders o
LEFT JOIN olist.order_items oi
    ON o.order_id = oi.order_id
GROUP BY DATE_TRUNC('month', o.order_purchase_timestamp)
ORDER BY order_month;

SELECT
    COALESCE(
        ct.product_category_name_english,
        p.product_category_name,
        'Unknown'
    ) AS category_name,
    COUNT(*) AS total_items,
    COUNT(DISTINCT oi.order_id) AS unique_orders,
    ROUND(SUM(oi.price)::NUMERIC, 2) AS total_sales,
    ROUND(AVG(oi.price)::NUMERIC, 2) AS average_price
FROM olist.order_items oi
JOIN olist.products p
    ON oi.product_id = p.product_id
LEFT JOIN olist.category_translation ct
    ON p.product_category_name = ct.product_category_name
GROUP BY 1
ORDER BY total_sales DESC
LIMIT 10;

SELECT
    payment_type,
    COUNT(*) AS total_payment_records,
    COUNT(DISTINCT order_id) AS unique_orders,
    ROUND(SUM(payment_value)::NUMERIC, 2) AS total_payment_value,
    ROUND(AVG(payment_value)::NUMERIC, 2) AS average_payment_value
FROM olist.payments
GROUP BY payment_type
ORDER BY total_payment_value DESC;

WITH customer_orders AS (
    SELECT
        c.customer_unique_id,
        COUNT(DISTINCT o.order_id) AS total_orders
    FROM olist.customers c
    JOIN olist.orders o
        ON c.customer_id = o.customer_id
    GROUP BY c.customer_unique_id
)
SELECT
    total_orders,
    COUNT(*) AS total_customers,
    ROUND(
        COUNT(*) * 100.0 /
        SUM(COUNT(*)) OVER (),
        2
    ) AS customer_percentage
FROM customer_orders
GROUP BY total_orders
ORDER BY total_orders;

SELECT
    review_score,
    COUNT(*) AS total_reviews,
    ROUND(
        COUNT(*) * 100.0 /
        SUM(COUNT(*)) OVER (),
        2
    ) AS review_percentage
FROM olist.reviews
GROUP BY review_score
ORDER BY review_score;

WITH delivery_data AS (
    SELECT
        order_id,
        order_delivered_customer_date,
        order_purchase_timestamp,
        order_estimated_delivery_date,
        EXTRACT(
            EPOCH FROM (
                order_delivered_customer_date -
                order_purchase_timestamp
            )
        ) / 86400 AS delivery_days
    FROM olist.orders
    WHERE order_status = 'delivered'
      AND order_delivered_customer_date IS NOT NULL
)
SELECT
    COUNT(*) AS delivered_orders,
    ROUND(AVG(delivery_days)::NUMERIC, 2) AS avg_delivery_days,
    COUNT(*) FILTER (
        WHERE order_delivered_customer_date <= order_estimated_delivery_date
    ) AS on_time_orders,
    COUNT(*) FILTER (
        WHERE order_delivered_customer_date > order_estimated_delivery_date
    ) AS late_orders,
    ROUND(
        COUNT(*) FILTER (
            WHERE order_delivered_customer_date <= order_estimated_delivery_date
        ) * 100.0 / COUNT(*),
        2
    ) AS on_time_percentage
FROM delivery_data;

CREATE OR REPLACE VIEW olist.vw_monthly_performance AS
SELECT
    DATE_TRUNC('month', o.order_purchase_timestamp)::DATE AS order_month,
    COUNT(DISTINCT o.order_id) AS total_orders,
    COUNT(DISTINCT o.order_id) FILTER (
        WHERE o.order_status = 'delivered'
    ) AS delivered_orders,
    ROUND(SUM(oi.price)::NUMERIC, 2) AS total_sales,
    ROUND(
        (SUM(oi.price) / NULLIF(COUNT(DISTINCT o.order_id), 0))::NUMERIC,
        2
    ) AS average_order_value
FROM olist.orders o
LEFT JOIN olist.order_items oi
    ON o.order_id = oi.order_id
GROUP BY DATE_TRUNC('month', o.order_purchase_timestamp);

CREATE OR REPLACE VIEW olist.vw_category_performance AS
SELECT
    COALESCE(
        ct.product_category_name_english,
        p.product_category_name,
        'Unknown'
    ) AS category_name,
    COUNT(*) AS total_items,
    COUNT(DISTINCT oi.order_id) AS unique_orders,
    ROUND(SUM(oi.price)::NUMERIC, 2) AS total_sales,
    ROUND(AVG(oi.price)::NUMERIC, 2) AS average_price
FROM olist.order_items oi
JOIN olist.products p
    ON oi.product_id = p.product_id
LEFT JOIN olist.category_translation ct
    ON p.product_category_name = ct.product_category_name
GROUP BY 1;

CREATE OR REPLACE VIEW olist.vw_payment_performance AS
SELECT
    payment_type,
    COUNT(*) AS total_payment_records,
    COUNT(DISTINCT order_id) AS unique_orders,
    ROUND(SUM(payment_value)::NUMERIC, 2) AS total_payment_value,
    ROUND(AVG(payment_value)::NUMERIC, 2) AS average_payment_value
FROM olist.payments
GROUP BY payment_type;

CREATE OR REPLACE VIEW olist.vw_customer_behavior AS
WITH customer_orders AS (
    SELECT
        c.customer_unique_id,
        COUNT(DISTINCT o.order_id) AS total_orders
    FROM olist.customers c
    JOIN olist.orders o
        ON c.customer_id = o.customer_id
    GROUP BY c.customer_unique_id
)
SELECT
    total_orders,
    COUNT(*) AS total_customers,
    ROUND(
        COUNT(*) * 100.0 /
        SUM(COUNT(*)) OVER (),
        2
    ) AS customer_percentage
FROM customer_orders
GROUP BY total_orders;

CREATE OR REPLACE VIEW olist.vw_review_performance AS
SELECT
    review_score,
    COUNT(*) AS total_reviews,
    ROUND(
        COUNT(*) * 100.0 /
        SUM(COUNT(*)) OVER (),
        2
    ) AS review_percentage
FROM olist.reviews
GROUP BY review_score;

CREATE OR REPLACE VIEW olist.vw_delivery_performance AS
WITH delivery_data AS (
    SELECT
        order_id,
        order_delivered_customer_date,
        order_purchase_timestamp,
        order_estimated_delivery_date,
        EXTRACT(
            EPOCH FROM (
                order_delivered_customer_date -
                order_purchase_timestamp
            )
        ) / 86400 AS delivery_days
    FROM olist.orders
    WHERE order_status = 'delivered'
      AND order_delivered_customer_date IS NOT NULL
)
SELECT
    COUNT(*) AS delivered_orders,
    ROUND(AVG(delivery_days)::NUMERIC, 2) AS avg_delivery_days,
    COUNT(*) FILTER (
        WHERE order_delivered_customer_date <= order_estimated_delivery_date
    ) AS on_time_orders,
    COUNT(*) FILTER (
        WHERE order_delivered_customer_date > order_estimated_delivery_date
    ) AS late_orders,
    ROUND(
        COUNT(*) FILTER (
            WHERE order_delivered_customer_date <= order_estimated_delivery_date
        ) * 100.0 / COUNT(*),
        2
    ) AS on_time_percentage
FROM delivery_data;

SELECT
    table_name AS view_name
FROM information_schema.views
WHERE table_schema = 'olist'
  AND table_name LIKE 'vw_%'
ORDER BY table_name;

SELECT * FROM olist.vw_monthly_performance
ORDER BY order_month;