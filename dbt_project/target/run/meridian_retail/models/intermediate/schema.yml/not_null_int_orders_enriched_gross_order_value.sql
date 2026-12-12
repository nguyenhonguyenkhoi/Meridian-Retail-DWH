
    
    select
      count(*) as failures,
      count(*) != 0 as should_warn,
      count(*) != 0 as should_error
    from (
      
    
  
    
    



select gross_order_value
from "meridian_dwh"."silver"."int_orders_enriched"
where gross_order_value is null



  
  
      
    ) dbt_internal_test