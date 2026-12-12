
    
    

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


