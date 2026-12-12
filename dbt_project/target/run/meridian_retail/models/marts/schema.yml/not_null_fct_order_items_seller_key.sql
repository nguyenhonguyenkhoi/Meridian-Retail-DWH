
    
    select
      count(*) as failures,
      count(*) != 0 as should_warn,
      count(*) != 0 as should_error
    from (
      
    
  
    
    



select seller_key
from "meridian_dwh"."gold"."fct_order_items"
where seller_key is null



  
  
      
    ) dbt_internal_test