
  create view "meridian_dwh"."silver"."stg_orders__dbt_tmp"
    
    
  as (
    WITH source_orders AS (
    SELECT *
    FROM "meridian_dwh"."bronze"."orders"
)

SELECT
    NULLIF(TRIM(order_id), '') AS order_id,
    NULLIF(TRIM(customer_id), '') AS customer_id,
    NULLIF(LOWER(TRIM(order_status)), '') AS order_status,

    order_purchase_timestamp
        AT TIME ZONE 'America/Sao_Paulo' AS order_purchase_timestamp,
    order_approved_at
        AT TIME ZONE 'America/Sao_Paulo' AS order_approved_at,
    order_delivered_carrier_date
        AT TIME ZONE 'America/Sao_Paulo' AS order_delivered_carrier_date,
    order_delivered_customer_date
        AT TIME ZONE 'America/Sao_Paulo' AS order_delivered_customer_date,
    order_estimated_delivery_date
        AT TIME ZONE 'America/Sao_Paulo' AS order_estimated_delivery_date,

    source_loaded_at,
    source_batch_date,
    _batch_id,
    _ingested_at,
    _source_table
FROM source_orders
  );