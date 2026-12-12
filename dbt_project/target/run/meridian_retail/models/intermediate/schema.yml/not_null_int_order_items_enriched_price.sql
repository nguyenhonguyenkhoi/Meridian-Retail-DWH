
    
    select
      count(*) as failures,
      count(*) != 0 as should_warn,
      count(*) != 0 as should_error
    from (
      
    
  
    
    



select price
from "meridian_dwh"."silver"."int_order_items_enriched"
where price is null



  
  
      
    ) dbt_internal_test