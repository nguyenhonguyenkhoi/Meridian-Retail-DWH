
  
    

  create  table "meridian_dwh"."gold"."dim_sellers__dbt_tmp"
  
  
    as
  
  (
    

SELECT
    MD5(seller_id) AS seller_key,
    seller_id,
    seller_zip_code_prefix,
    seller_city,
    seller_state
FROM "meridian_dwh"."silver"."snapshot_sellers"
WHERE dbt_valid_to IS NULL
  );
  