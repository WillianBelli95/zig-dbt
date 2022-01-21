{{
    config(
        enabled=false,
        materialized='table'
    )
}}

select users.id as userid
    , users."name"
    , row_number() over(order by users.id asc) as sk_pbi_users
from {{ref('rfd_users')}} as users
