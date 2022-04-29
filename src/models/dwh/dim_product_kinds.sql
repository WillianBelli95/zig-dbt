{{
    config(
        enabled=true,
        materialized='table'
    )
}}

select product_kinds.id as kindid
    , product_kinds."name"
    , masterkind
    , row_number() over(order by product_kinds.id asc) as sk_pbi_kinds
from {{ref('rfd_product_kinds')}} as product_kinds
