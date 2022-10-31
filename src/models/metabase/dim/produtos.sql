with cte_product_z as (
    select
        rfd_products.id as ID_Produto
        ,{{ remove_accents('rfd_products.name' ) }} as Nome_Produto
        ,rfd_images.url
        ,rfd_categories.id as ID_Categoria_Cardapio
        ,{{ remove_accents('rfd_categories.name') }} as Categoria_Cardapio
        ,rfd.rfd_product_kinds.id as ID_Categoria_Master
        ,{{ remove_accents('rfd_product_kinds.masterkind') }} as Categoria_Master
        ,{{ remove_accents('rfd_product_kinds.name') }} as Subcategoria
        ,'Z' as System_Origin
    from
        {{ ref('rfd_products')}}
    join
        {{ref('rfd_product_kinds')}}
    on
        rfd.rfd_product_kinds.id = rfd.rfd_products.kindid
    join 
        {{ref('rfd_categories')}}
    on 
        rfd.rfd_categories.id = rfd.rfd_products.categoryid
    join 
        {{ref('rfd_images')}}
    On
        rfd.rfd_images.sha256 = rfd.rfd_products.imageid 
)
select *
from cte_product_z