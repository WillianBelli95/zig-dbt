
    
    

with all_values as (

    select
        "type" as value_field,
        count(*) as n_records

    from "lakehouse_prd"."public"."rfd_buyer_payments"
    group by 1

)

select *
from all_values
where value_field not in (
    'post','pre','ppu'
)


