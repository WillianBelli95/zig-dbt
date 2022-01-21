{{
    config(
        enabled=false,
        materialized='table'
    )
}}

select products.id as productid
    , products."name"
    , row_number() over(order by products.id asc) as sk_pbi_products
from {{ref('rfd_products')}} as products
