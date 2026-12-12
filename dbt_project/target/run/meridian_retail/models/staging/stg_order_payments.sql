
  create view "meridian_dwh"."silver"."stg_order_payments__dbt_tmp"
    
    
  as (
    WITH source_order_payments AS (
    SELECT *
    FROM "meridian_dwh"."bronze"."order_payments"
)

SELECT
    NULLIF(TRIM(order_id), '') AS order_id,
    payment_sequential,
    NULLIF(LOWER(TRIM(payment_type)), '') AS payment_type,
    payment_installments,
    payment_value,

    source_loaded_at,
    source_batch_date,
    _batch_id,
    _ingested_at,
    _source_table
FROM source_order_payments
  );