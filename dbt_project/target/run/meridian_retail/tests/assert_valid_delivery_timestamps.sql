
    
    select
      count(*) as failures,
      count(*) != 0 as should_warn,
      count(*) != 0 as should_error
    from (
      
    
  SELECT order_id AS violating_order_id
FROM "meridian_dwh"."gold"."fct_orders"
WHERE order_status NOT IN ('canceled', 'unavailable')
  AND (
      (order_approved_at IS NOT NULL
       AND order_purchase_timestamp IS NOT NULL
       AND order_approved_at < order_purchase_timestamp)
      OR
      (order_delivered_customer_date IS NOT NULL
       AND order_purchase_timestamp IS NOT NULL
       AND order_delivered_customer_date < order_purchase_timestamp)
  )
  
  
      
    ) dbt_internal_test