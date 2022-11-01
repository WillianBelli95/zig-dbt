with cte_product_z as (
    select  
        rfd_products.id as dbt_id
        , rfd_products.id as product_id
        , {{ remove_accents('rfd_products.name') }} as product_name
        , rfd_images.url as product_image
        , rfd_categories.id as menu_category_id
        , {{ remove_accents('rfd_categories.name') }} as menu_category_name
        , rfd_product_kinds.id as master_category_id
        , {{ remove_accents('rfd_product_kinds.masterkind') }} as master_category_name
        , {{ remove_accents('rfd_product_kinds.name') }} as subcategory
        ,'Z' as System_Origin
    from
        {{ ref('rfd_products') }}
    join
        {{ ref('rfd_product_kinds') }}
    on
        rfd_product_kinds.id = rfd_products.kindid
    join 
        {{ ref('rfd_categories') }}
    on 
        rfd_categories.id = rfd_products.categoryid
    join 
        {{ ref('rfd_images') }}
    On
        rfd_images.sha256 = rfd_products.imageid 
)
, cte_produto_N as (
	Select
		right('0000000000' || rfd_net_produto.sntCodigoProduto::text, 10) || right('0000000000' || rfd_net_produto.sntCodigoOperadora::text, 10) as Codigo_produto
        , rfd_net_produto.sntCodigoProduto::text as product_id
		, {{ remove_accents('vchNomeExpandido') }} As product_name
		, ' ' as product_image
		, rfd_net_produto.sntCodigoOperadora::text as menu_category_id
		, {{ remove_accents('rfd_net_operadora.vchNome') }} as menu_category_name
		, rfd_net_produto.intCategoriaProduto::text As master_category_id
		, {{ remove_accents('rfd_net_categoriaproduto.vchDescricao') }} as master_category_name
		, {{ remove_accents('rfd_net_operadora.vchNome') }} as subcategory
		, 'N' AS System_Origin
	From 
		{{ ref('rfd_net_produto') }}
	Join
		{{ ref('rfd_net_categoriaproduto') }}
	on
		rfd_net_produto."intCategoriaProduto" = rfd_net_categoriaproduto."intCodigoCategoria"
	Join
		{{ ref('rfd_net_operadora') }}
	on	
		rfd_net_operadora."sntCodigoOperadora" =  rfd_net_produto."sntCodigoOperadora"
)
select *
from cte_product_z
union all
SELECT *
from cte_produto_N