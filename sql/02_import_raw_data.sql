-- ============================================
-- RetailIQ: Import CSV Files into Raw Schema
-- ============================================

\set ON_ERROR_STOP on
\timing on

-- Clear existing raw records before importing.
-- This makes the script safe to rerun.
TRUNCATE TABLE
    raw.customers,
    raw.orders,
    raw.order_items,
    raw.payments,
    raw.reviews,
    raw.products,
    raw.sellers,
    raw.geolocation,
    raw.category_translation;

\echo 'Importing customers...'

\copy raw.customers FROM 'C:/Users/KIIT/Projects/RetailIQ/data/raw/olist_customers_dataset.csv' WITH (FORMAT CSV, HEADER TRUE, ENCODING 'UTF8')

\echo 'Importing orders...'

\copy raw.orders FROM 'C:/Users/KIIT/Projects/RetailIQ/data/raw/olist_orders_dataset.csv' WITH (FORMAT CSV, HEADER TRUE, ENCODING 'UTF8')

\echo 'Importing order items...'

\copy raw.order_items FROM 'C:/Users/KIIT/Projects/RetailIQ/data/raw/olist_order_items_dataset.csv' WITH (FORMAT CSV, HEADER TRUE, ENCODING 'UTF8')

\echo 'Importing payments...'

\copy raw.payments FROM 'C:/Users/KIIT/Projects/RetailIQ/data/raw/olist_order_payments_dataset.csv' WITH (FORMAT CSV, HEADER TRUE, ENCODING 'UTF8')

\echo 'Importing reviews...'

\copy raw.reviews FROM 'C:/Users/KIIT/Projects/RetailIQ/data/raw/olist_order_reviews_dataset.csv' WITH (FORMAT CSV, HEADER TRUE, ENCODING 'UTF8')

\echo 'Importing products...'

\copy raw.products FROM 'C:/Users/KIIT/Projects/RetailIQ/data/raw/olist_products_dataset.csv' WITH (FORMAT CSV, HEADER TRUE, ENCODING 'UTF8')

\echo 'Importing sellers...'

\copy raw.sellers FROM 'C:/Users/KIIT/Projects/RetailIQ/data/raw/olist_sellers_dataset.csv' WITH (FORMAT CSV, HEADER TRUE, ENCODING 'UTF8')

\echo 'Importing geolocation...'

\copy raw.geolocation FROM 'C:/Users/KIIT/Projects/RetailIQ/data/raw/olist_geolocation_dataset.csv' WITH (FORMAT CSV, HEADER TRUE, ENCODING 'UTF8')

\echo 'Importing category translations...'

\copy raw.category_translation FROM 'C:/Users/KIIT/Projects/RetailIQ/data/raw/product_category_name_translation.csv' WITH (FORMAT CSV, HEADER TRUE, ENCODING 'UTF8')

\echo 'All datasets imported successfully.'