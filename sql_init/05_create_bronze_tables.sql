-- Chạy trong database meridian_dwh.
-- Tạo cấu trúc Bronze để script Python nạp dữ liệu sau này.
-- Không đặt foreign key ở Bronze để giữ khả năng nạp và truy vết dữ liệu thô.
CREATE TABLE IF NOT EXISTS bronze.customers(
    customer_id TEXT NOT NULL,
    customer_unique_id TEXT NOT NULL,
    customer_zip_code_prefix TEXT,
    customer_city TEXT,
    customer_state TEXT,
    source_loaded_at TIMESTAMPTZ,
    source_batch_date DATE,

    _batch_id TEXT NOT NULL,
    _ingested_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    _source_table TEXT NOT NULL DEFAULT 'customers',
    
    PRIMARY KEY(customer_id, _batch_id)
);

CREATE TABLE IF NOT EXISTS bronze.sellers (
    seller_id TEXT NOT NULL,
    seller_zip_code_prefix TEXT,
    seller_city TEXT,
    seller_state TEXT,
    source_loaded_at TIMESTAMPTZ,
    source_batch_date DATE,

    _batch_id TEXT NOT NULL,
    _ingested_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    _source_table TEXT NOT NULL DEFAULT 'sellers',

    PRIMARY KEY (seller_id, _batch_id)
);

CREATE TABLE IF NOT EXISTS bronze.products (
    product_id TEXT NOT NULL,
    product_category_name TEXT,
    product_name_lenght INTEGER,
    product_description_lenght INTEGER,
    product_photos_qty INTEGER,
    product_weight_g INTEGER,
    product_length_cm INTEGER,
    product_height_cm INTEGER,
    product_width_cm INTEGER,
    source_loaded_at TIMESTAMPTZ,
    source_batch_date DATE,

    _batch_id TEXT NOT NULL,
    _ingested_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    _source_table TEXT NOT NULL DEFAULT 'products',

    PRIMARY KEY (product_id, _batch_id)
);

CREATE TABLE IF NOT EXISTS bronze.category_translation (
    product_category_name TEXT NOT NULL,
    product_category_name_english TEXT NOT NULL,
    source_loaded_at TIMESTAMPTZ,
    source_batch_date DATE,

    _batch_id TEXT NOT NULL,
    _ingested_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    _source_table TEXT NOT NULL DEFAULT 'category_translation',

    PRIMARY KEY (product_category_name, _batch_id)
);

CREATE TABLE IF NOT EXISTS bronze.orders (
    order_id TEXT NOT NULL,
    customer_id TEXT NOT NULL,
    order_status TEXT,
    order_purchase_timestamp TIMESTAMP,
    order_approved_at TIMESTAMP,
    order_delivered_carrier_date TIMESTAMP,
    order_delivered_customer_date TIMESTAMP,
    order_estimated_delivery_date TIMESTAMP,
    source_loaded_at TIMESTAMPTZ,
    source_batch_date DATE,

    _batch_id TEXT NOT NULL,
    _ingested_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    _source_table TEXT NOT NULL DEFAULT 'orders',

    PRIMARY KEY (order_id, _batch_id)
);

CREATE TABLE IF NOT EXISTS bronze.order_items (
    order_id TEXT NOT NULL,
    order_item_id INTEGER NOT NULL,
    product_id TEXT NOT NULL,
    seller_id TEXT NOT NULL,
    shipping_limit_date TIMESTAMP,
    price NUMERIC(12,2) NOT NULL,
    freight_value NUMERIC(12,2) NOT NULL,
    source_loaded_at TIMESTAMPTZ,
    source_batch_date DATE,

    _batch_id TEXT NOT NULL,
    _ingested_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    _source_table TEXT NOT NULL DEFAULT 'order_items',

    PRIMARY KEY (order_id, order_item_id, _batch_id)
);

CREATE TABLE IF NOT EXISTS bronze.order_payments (
    order_id TEXT NOT NULL,
    payment_sequential INTEGER NOT NULL,
    payment_type TEXT,
    payment_installments INTEGER,
    payment_value NUMERIC(12,2),
    source_loaded_at TIMESTAMPTZ,
    source_batch_date DATE,

    _batch_id TEXT NOT NULL,
    _ingested_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    _source_table TEXT NOT NULL DEFAULT 'order_payments',

    PRIMARY KEY (order_id, payment_sequential, _batch_id)
);

CREATE TABLE IF NOT EXISTS bronze.order_reviews (
    review_id TEXT NOT NULL,
    order_id TEXT NOT NULL,
    review_score INTEGER,
    review_comment_title TEXT,
    review_comment_message TEXT,
    review_creation_date TIMESTAMP,
    review_answer_timestamp TIMESTAMP,
    source_loaded_at TIMESTAMPTZ,
    source_batch_date DATE,

    _batch_id TEXT NOT NULL,
    _ingested_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    _source_table TEXT NOT NULL DEFAULT 'order_reviews',

    PRIMARY KEY (review_id, order_id, _batch_id)
);

CREATE TABLE IF NOT EXISTS bronze.geolocation (
    geolocation_zip_code_prefix TEXT,
    geolocation_lat NUMERIC(10,7),
    geolocation_lng NUMERIC(10,7),
    geolocation_city TEXT,
    geolocation_state TEXT,
    source_loaded_at TIMESTAMPTZ,
    source_batch_date DATE,

    _batch_id TEXT NOT NULL,
    _ingested_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    _source_table TEXT NOT NULL DEFAULT 'geolocation'
);

CREATE TABLE IF NOT EXISTS bronze.etl_watermarks (
    source_table TEXT PRIMARY KEY,
    last_successful_batch_date DATE,
    last_successful_batch_id TEXT,
    last_successful_at TIMESTAMPTZ,
    updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

INSERT INTO bronze.etl_watermarks (source_table)
VALUES
    ('customers'),
    ('sellers'),
    ('products'),
    ('category_translation'),
    ('orders'),
    ('order_items'),
    ('order_payments'),
    ('order_reviews'),
    ('geolocation')
ON CONFLICT (source_table) DO NOTHING;