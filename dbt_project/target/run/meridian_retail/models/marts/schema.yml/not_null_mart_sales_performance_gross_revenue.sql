
    
    select
      count(*) as failures,
      count(*) != 0 as should_warn,
      count(*) != 0 as should_error
    from (
      
    
  
    
    



select gross_revenue
from "meridian_dwh"."gold"."mart_sales_performance"
where gross_revenue is null



  
  
      
    ) dbt_internal_test