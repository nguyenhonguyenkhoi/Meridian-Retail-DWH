
    
    select
      count(*) as failures,
      count(*) != 0 as should_warn,
      count(*) != 0 as should_error
    from (
      
    
  SELECT order_item_key AS violating_fact_key
FROM "meridian_dwh"."gold"."fct_order_items" AS fact
WHERE customer_key IS NULL
   OR seller_key IS NULL
   OR product_key IS NULL
   OR date_key IS NULL
  
  
      
    ) dbt_internal_test