
    
    select
      count(*) as failures,
      count(*) != 0 as should_warn,
      count(*) != 0 as should_error
    from (
      
    
  
    
    



select product_category
from "meridian_dwh"."gold"."mart_sales_performance"
where product_category is null



  
  
      
    ) dbt_internal_test