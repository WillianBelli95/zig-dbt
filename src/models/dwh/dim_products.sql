{{
    config(
        enabled=true,
        materialized='table'
    )
}}

select products.id as productid
    , products."name"
    , products.categoryid
    , categories.sk_pbi_categories
    , products.kindid
    , kinds.sk_pbi_kinds
    , row_number() over(order by products.id asc) as sk_pbi_products
from {{ref('rfd_products')}} as products
left join {{ref('dim_categories')}} as categories on categories.categoryid = products.categoryid
left join {{ref('dim_product_kinds')}} as kinds on kinds.kindid = products.kindid
