{{
    config(
        enabled=false,
        materialized='table'
    )
}}

select bars.id as barid
    , bars."name"
    , row_number() over(order by bars.id asc) as sk_pbi_bars
from {{ref('rfd_bars')}} as bars
