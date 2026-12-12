
  create view "meridian_dwh"."silver"."stg_customers__dbt_tmp"
    
    
  as (
    WITH source_customers AS (
    SELECT *
    FROM "meridian_dwh"."bronze"."customers"
)

SELECT
    NULLIF(TRIM(customer_id), '') AS customer_id,
    NULLIF(TRIM(customer_unique_id), '') AS customer_unique_id,
    NULLIF(TRIM(customer_zip_code_prefix), '') AS customer_zip_code_prefix,
    NULLIF(TRIM(customer_city), '') AS customer_city,
    NULLIF(UPPER(TRIM(customer_state)), '') AS customer_state,

    source_loaded_at,
    source_batch_date,
    _batch_id,
    _ingested_at,
    _source_table
FROM source_customers
  );