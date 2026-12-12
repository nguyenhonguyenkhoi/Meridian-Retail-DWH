
    
    select
      count(*) as failures,
      count(*) != 0 as should_warn,
      count(*) != 0 as should_error
    from (
      
    
  
    
    



select customer_key
from "meridian_dwh"."gold"."fct_order_items"
where customer_key is null



  
  
      
    ) dbt_internal_test