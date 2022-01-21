{{
    config(
        enabled=false,
        materialized='table'
    )
}}

select categories.id as categoryid
    , categories."name"
    , row_number() over(order by categories.id asc) as sk_pbi_categories
from {{ref('rfd_categories')}} as categories
