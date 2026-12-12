
  
    

  create  table "meridian_dwh"."gold"."dim_customers__dbt_tmp"
  
  
    as
  
  (
    

SELECT
    MD5(customer_unique_id) AS customer_key,
    customer_unique_id,
    customer_id,
    customer_zip_code_prefix,
    customer_city,
    customer_state
FROM "meridian_dwh"."silver"."snapshot_customers"
WHERE dbt_valid_to IS NULL
  );
  