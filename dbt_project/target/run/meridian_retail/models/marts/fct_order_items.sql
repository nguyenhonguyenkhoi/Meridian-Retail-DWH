
  
    

  create  table "meridian_dwh"."gold"."fct_order_items__dbt_tmp"
  
  
    as
  
  (
    

WITH items AS (
    SELECT *
    FROM "meridian_dwh"."silver"."int_order_items_enriched"
),

customer_map AS (
    SELECT
        customers.customer_id,
        dimensions.customer_key
    FROM "meridian_dwh"."silver"."stg_customers" AS customers
    LEFT JOIN "meridian_dwh"."gold"."dim_customers" AS dimensions
        ON customers.customer_unique_id = dimensions.customer_unique_id
),

sellers AS (
    SELECT
        seller_key,
        seller_id
    FROM "meridian_dwh"."gold"."dim_sellers"
),

products AS (
    SELECT
        product_key,
        product_id
    FROM "meridian_dwh"."gold"."dim_products"
),

dates AS (
    SELECT
        date_key,
        full_date
    FROM "meridian_dwh"."gold"."dim_date"
)

SELECT
    MD5(items.order_id || '-' || items.order_item_id::text) AS order_item_key,
    MD5(items.order_id) AS order_key,
    items.order_id,
    items.order_item_id,
    customer_map.customer_key,
    sellers.seller_key,
    products.product_key,
    dates.date_key,

    items.order_status,
    items.shipping_limit_date,
    items.price,
    items.freight_value,
    items.item_gross_value,

    items.order_purchase_timestamp,
    items.order_delivered_customer_date,
    items.order_estimated_delivery_date,

    items.source_loaded_at,
    items.source_batch_date,
    items._batch_id,
    items._ingested_at,
    items._source_table
FROM items
LEFT JOIN customer_map
    ON items.customer_id = customer_map.customer_id
LEFT JOIN sellers
    ON items.seller_id = sellers.seller_id
LEFT JOIN products
    ON items.product_id = products.product_id
LEFT JOIN dates
    ON items.source_batch_date = dates.full_date
  );
  