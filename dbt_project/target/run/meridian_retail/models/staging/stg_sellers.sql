
  create view "meridian_dwh"."silver"."stg_sellers__dbt_tmp"
    
    
  as (
    WITH source_sellers AS (
    SELECT *
    FROM "meridian_dwh"."bronze"."sellers"
)

SELECT
    NULLIF(TRIM(seller_id), '') AS seller_id,
    NULLIF(TRIM(seller_zip_code_prefix), '') AS seller_zip_code_prefix,
    NULLIF(TRIM(seller_city), '') AS seller_city,
    NULLIF(UPPER(TRIM(seller_state)), '') AS seller_state,

    source_loaded_at,
    source_batch_date,
    _batch_id,
    _ingested_at,
    _source_table
FROM source_sellers
  );