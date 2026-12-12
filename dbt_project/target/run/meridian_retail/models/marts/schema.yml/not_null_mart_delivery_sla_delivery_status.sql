
    
    select
      count(*) as failures,
      count(*) != 0 as should_warn,
      count(*) != 0 as should_error
    from (
      
    
  
    
    



select delivery_status
from "meridian_dwh"."gold"."mart_delivery_sla"
where delivery_status is null



  
  
      
    ) dbt_internal_test