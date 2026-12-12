
    
    

select
    order_id as unique_field,
    count(*) as n_records

from "meridian_dwh"."gold"."mart_delivery_sla"
where order_id is not null
group by order_id
having count(*) > 1


