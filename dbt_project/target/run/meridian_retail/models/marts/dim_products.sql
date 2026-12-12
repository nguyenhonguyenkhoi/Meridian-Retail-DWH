
  
    

  create  table "meridian_dwh"."gold"."dim_products__dbt_tmp"
  
  
    as
  
  (
    

SELECT
    MD5(product_id) AS product_key,
    product_id,
    product_category_name,
    product_category_name_english,
    product_name_lenght,
    product_description_lenght,
    product_photos_qty,
    product_weight_g,
    product_length_cm,
    product_height_cm,
    product_width_cm
FROM "meridian_dwh"."silver"."snapshot_products"
WHERE dbt_valid_to IS NULL
  );
  