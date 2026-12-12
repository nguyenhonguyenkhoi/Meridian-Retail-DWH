
    
    select
      count(*) as failures,
      count(*) != 0 as should_warn,
      count(*) != 0 as should_error
    from (
      
    
  
    
    



select product_key
from "meridian_dwh"."gold"."dim_products"
where product_key is null



  
  
      
    ) dbt_internal_test