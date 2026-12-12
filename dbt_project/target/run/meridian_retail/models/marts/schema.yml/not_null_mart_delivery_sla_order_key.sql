
    
    select
      count(*) as failures,
      count(*) != 0 as should_warn,
      count(*) != 0 as should_error
    from (
      
    
  
    
    



select order_key
from "meridian_dwh"."gold"."mart_delivery_sla"
where order_key is null



  
  
      
    ) dbt_internal_test