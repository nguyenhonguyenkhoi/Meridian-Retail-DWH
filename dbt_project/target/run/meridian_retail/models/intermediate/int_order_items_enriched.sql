
  create view "meridian_dwh"."silver"."int_order_items_enriched__dbt_tmp"
    
    
  as (
    WITH order_items AS (
    SELECT *
    FROM "meridian_dwh"."silver"."stg_order_items"
),

orders AS (
    SELECT
        order_id,
        customer_id,
        order_status,
        order_purchase_timestamp,
        order_delivered_customer_date,
        order_estimated_delivery_date
    FROM "meridian_dwh"."silver"."stg_orders"
),

products AS (
    SELECT
        product_id,
        product_category_name,
        product_category_name_english
    FROM "meridian_dwh"."silver"."stg_products"
),

sellers AS (
    SELECT
        seller_id,
        seller_zip_code_prefix,
        seller_city,
        seller_state
    FROM "meridian_dwh"."silver"."stg_sellers"
)

SELECT
    order_items.order_id,
    order_items.order_item_id,
    orders.customer_id,
    orders.order_status,
    orders.order_purchase_timestamp,
    orders.order_delivered_customer_date,
    orders.order_estimated_delivery_date,

    order_items.product_id,
    products.product_category_name,
    products.product_category_name_english,

    order_items.seller_id,
    sellers.seller_zip_code_prefix,
    sellers.seller_city,
    sellers.seller_state,

    order_items.shipping_limit_date,
    order_items.price,
    order_items.freight_value,
    order_items.price + order_items.freight_value AS item_gross_value,

    order_items.source_loaded_at,
    order_items.source_batch_date,
    order_items._batch_id,
    order_items._ingested_at,
    order_items._source_table
FROM order_items
LEFT JOIN orders
    ON order_items.order_id = orders.order_id
LEFT JOIN products
    ON order_items.product_id = products.product_id
LEFT JOIN sellers
    ON order_items.seller_id = sellers.seller_id
  );