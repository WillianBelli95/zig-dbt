{{
	config(
        materialized="table",
        enabled=true,
        tags=['cs_estoque']
	)
}}

with cte_table as (
    select
        
        trim(replace(regexp_replace(cs_movimentacao_estoque.codigo, '([SN^])', '', 1, 'ip'),'PDV ', 'PDV'))::text as codigo
        , coalesce(log_classificacao_equipamento.categoria || ' ' || log_classificacao_equipamento.equipamento, 'SEM INFO') as modelo
        , coalesce(log_classificacao_equipamento.categoria, 'SEM INFO') as categoria
        , coalesce(log_classificacao_equipamento.equipamento, 'SEM INFO') as equipamento
        , coalesce(log_classificacao_equipamento.propriedade, 'SEM INFO') as propriedade
        , upper(cs_movimentacao_estoque.origem) as origem
        , lower(cs_movimentacao_estoque.origem_id) as origem_id
        , upper(cs_movimentacao_estoque.destino) as destino
        , lower(cs_movimentacao_estoque.destino_id) as destino_id
        , coalesce(cs_movimentacao_estoque.quantidade, 1) as qtd
        , upper(cs_movimentacao_estoque.polo) as polo
        , upper(cs_movimentacao_estoque.tipo_local) as tipo_local
        , cs_movimentacao_estoque.date_register as data_registro
        , cs_movimentacao_estoque.unitario
        , cs_movimentacao_estoque."file_name" || '.xlsx' as "file_name"
        , coalesce(log_classificacao_equipamento.desconsiderar, false) as desconsiderar
    from {{ref('cs_movimentacao_estoque')}} as cs_movimentacao_estoque
    left join {{ref('log_classificacao_equipamento')}} as log_classificacao_equipamento on cs_movimentacao_estoque.codigo = log_classificacao_equipamento.codigo
)
select *
    , row_number() over(partition by codigo order by data_registro desc) as rnk
from cte_table
where not desconsiderar