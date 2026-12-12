
  create view "meridian_dwh"."silver"."stg_products__dbt_tmp"
    
    
  as (
    WITH source_products AS (
    SELECT *
    FROM "meridian_dwh"."bronze"."products"
),

source_category_translation AS (
    SELECT *
    FROM "meridian_dwh"."bronze"."category_translation"
)

SELECT
    NULLIF(TRIM(products.product_id), '') AS product_id,
    NULLIF(TRIM(products.product_category_name), '') AS product_category_name,
    NULLIF(TRIM(category_translation.product_category_name_english), '') AS product_category_name_english,
    products.product_name_lenght,
    products.product_description_lenght,
    products.product_photos_qty,
    products.product_weight_g,
    products.product_length_cm,
    products.product_height_cm,
    products.product_width_cm,
    products.source_loaded_at,
    products.source_batch_date,
    products._batch_id,
    products._ingested_at,
    products._source_table
FROM source_products AS products
LEFT JOIN source_category_translation AS category_translation
    ON products.product_category_name = category_translation.product_category_name
  );