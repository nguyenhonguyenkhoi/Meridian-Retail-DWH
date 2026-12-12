
  create view "meridian_dwh"."silver"."stg_order_items__dbt_tmp"
    
    
  as (
    WITH source_order_items AS (
    SELECT *
    FROM "meridian_dwh"."bronze"."order_items"
)

SELECT
    NULLIF(TRIM(order_id), '') AS order_id,
    order_item_id,
    NULLIF(TRIM(product_id), '') AS product_id,
    NULLIF(TRIM(seller_id), '') AS seller_id,

    shipping_limit_date
        AT TIME ZONE 'America/Sao_Paulo' AS shipping_limit_date,

    price,
    freight_value,

    source_loaded_at,
    source_batch_date,
    _batch_id,
    _ingested_at,
    _source_table
FROM source_order_items
  );