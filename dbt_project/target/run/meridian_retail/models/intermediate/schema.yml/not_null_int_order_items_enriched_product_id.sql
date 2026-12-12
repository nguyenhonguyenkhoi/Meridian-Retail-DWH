
    
    select
      count(*) as failures,
      count(*) != 0 as should_warn,
      count(*) != 0 as should_error
    from (
      
    
  
    
    



select product_id
from "meridian_dwh"."silver"."int_order_items_enriched"
where product_id is null



  
  
      
    ) dbt_internal_test