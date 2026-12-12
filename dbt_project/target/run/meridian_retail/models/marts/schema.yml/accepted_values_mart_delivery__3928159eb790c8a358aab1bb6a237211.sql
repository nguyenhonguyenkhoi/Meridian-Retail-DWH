
    
    select
      count(*) as failures,
      count(*) != 0 as should_warn,
      count(*) != 0 as should_error
    from (
      
    
  
    
    

with all_values as (

    select
        delivery_status as value_field,
        count(*) as n_records

    from "meridian_dwh"."gold"."mart_delivery_sla"
    group by delivery_status

)

select *
from all_values
where value_field not in (
    'On time','Late','Not delivered','Unknown'
)



  
  
      
    ) dbt_internal_test