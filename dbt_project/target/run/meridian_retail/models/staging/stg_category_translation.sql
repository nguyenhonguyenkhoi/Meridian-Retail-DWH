
  create view "meridian_dwh"."silver"."stg_category_translation__dbt_tmp"
    
    
  as (
    WITH source_category_translation AS (
    SELECT *
    FROM "meridian_dwh"."bronze"."category_translation"
)

SELECT
    NULLIF(TRIM(product_category_name), '') AS product_category_name,
    NULLIF(TRIM(product_category_name_english), '') AS product_category_name_english,

    source_loaded_at,
    source_batch_date,
    _batch_id,
    _ingested_at,
    _source_table
FROM source_category_translation
  );