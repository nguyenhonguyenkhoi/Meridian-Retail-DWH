
    
    select
      count(*) as failures,
      count(*) != 0 as should_warn,
      count(*) != 0 as should_error
    from (
      
    
  
    
    



select year_month
from "meridian_dwh"."gold"."mart_sales_performance"
where year_month is null



  
  
      
    ) dbt_internal_test