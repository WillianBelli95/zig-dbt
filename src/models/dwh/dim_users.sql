{{
    config(
        enabled=true,
        materialized='table'
    )
}}

select users.id as userid
    , users."name"
    , users.cpf
    , users.email
    , users.phone
    , users.birthdate
    , users.gender
    , users.isforeign
    , row_number() over(order by users.id asc) as sk_pbi_users
from {{ref('rfd_users')}} as users
