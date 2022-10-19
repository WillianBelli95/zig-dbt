{{
	config(
        materialized="table",
        enabled=true
	)
}}

with cte_table as (
    select
        log_xls_movimentacao_estoque.codigo
        , coalesce(log_classificacao_equipamento.categoria || ' ' || log_classificacao_equipamento.equipamento, 'SEM INFO') as modelo
        , coalesce(log_classificacao_equipamento.categoria, 'SEM INFO') as categoria
        , coalesce(log_classificacao_equipamento.equipamento, 'SEM INFO') as equipamento
        , coalesce(log_classificacao_equipamento.propriedade, 'SEM INFO') as propriedade
        , upper(log_xls_movimentacao_estoque.origem) as origem
        , lower(log_xls_movimentacao_estoque.origem_id) as origem_id
        , upper(log_xls_movimentacao_estoque.destino) as destino
        , lower(log_xls_movimentacao_estoque.destino_id) as destino_id
        , coalesce(log_xls_movimentacao_estoque.quantidade, 1) as qtd
        , upper(log_xls_movimentacao_estoque.polo) as polo
        , upper(log_xls_movimentacao_estoque.tipo_local) as tipo_local
        , log_xls_movimentacao_estoque.date_register as data_registro
        , log_xls_movimentacao_estoque.unitario
        , log_xls_movimentacao_estoque."file_name" || '.xlsx' as "file_name"
        , coalesce(log_classificacao_equipamento.desconsiderar, false) as desconsiderar
    from {{ref('log_xls_movimentacao_estoque')}} as log_xls_movimentacao_estoque
    left join {{ref('log_classificacao_equipamento')}} as log_classificacao_equipamento on log_xls_movimentacao_estoque.codigo = log_classificacao_equipamento.codigo
)
select *
    , row_number() over(partition by codigo order by data_registro desc) as rnk
from cte_table
where not desconsiderar