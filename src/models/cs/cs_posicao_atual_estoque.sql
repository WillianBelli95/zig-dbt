{{
    config(
        materialized="table",
        enabled=true,
        tags=['cs_estoque']
    )
}}

with cte_table as (
    select codigo
        , modelo
        , equipamento
        , categoria
        , propriedade
        , destino
        , polo
        , tipo_local
        , qtd
        , data_registro
        , file_name
    from {{ref('cs_historico_movimentacao')}}
    where 1=1
        and unitario
        and rnk = 1
    union all
    select codigo
        , modelo
        , equipamento
        , categoria
        , propriedade
        , destino
        , polo
        , tipo_local
        , qtd
        , data_registro
        , null
    from {{ref('cs_historico_movimentacao')}}
    where 1=1
        and not unitario
    union all
    select codigo
        , modelo
        , equipamento
        , categoria
        , propriedade
        , origem
        , polo
        , tipo_local
        , -qtd
        , data_registro
        , null
    from {{ref('cs_historico_movimentacao')}}
    where 1=1
        and not unitario
        and origem_id not ilike '%carga_inicial%'
)
select codigo
    , modelo
    , equipamento
    , categoria
    , propriedade
    , destino as "local"
    , polo
    , tipo_local
    , sum(qtd) as total
    , max(data_registro) as ultimo_registro
    , max(file_name) as ultimo_arquivo
from cte_table
group by 1,2,3,4,5,6,7,8