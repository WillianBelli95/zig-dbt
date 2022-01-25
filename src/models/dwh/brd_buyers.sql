{{
    config(
        enabled=true,
        materialized='table'
    )
}}

select buyers.userid
    , users.sk_pbi_users
    , buyers.eventid
    , buyers.transactionid
from {{ref('rfd_buyers')}} buyers
join {{ref('dim_users')}} users on buyers.userid = users.userid