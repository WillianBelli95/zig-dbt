{{
	config(
		tags=["hourly"],
        enabled=false
	)
}}

with cte_table as (
    select log_xls_movimentacao_registro.codigo
        , coalesce(log_classificacao_equipamento.categoria || ' ' || log_classificacao_equipamento.equipamento, 'SEM INFO') as modelo
        , coalesce(log_classificacao_equipamento.categoria, 'SEM INFO') as categoria
        , coalesce(log_classificacao_equipamento.equipamento, 'SEM INFO') as equipamento
        , coalesce(log_classificacao_equipamento.propriedade, 'SEM INFO') as propriedade
        , upper(log_xls_movimentacao_registro.origem) as origem
        , upper(log_xls_movimentacao_registro.destino) as destino
        , coalesce(log_xls_movimentacao_registro.qtd, 1) as qtd
        , upper(polo) as polo
        , upper(tipo_local) as tipo_local
        , log_xls_movimentacao_registro.date_register as data_registro
        , log_xls_movimentacao_registro.file_name || '.xlsx' as file_name
        , coalesce(desconsiderar, false) as desconsiderar
    from {{ref('log_xls_movimentacao_registro')}} as log_xls_movimentacao_registro
    left join {{ref('log_classificacao_equipamento')}} as log_classificacao_equipamento on log_xls_movimentacao_registro.codigo = log_classificacao_equipamento.codigo
    union all 
    select numero_serie
        , coalesce(log_classificacao_equipamento.categoria || ' ' || log_classificacao_equipamento.equipamento, 'SEM INFO') as modelo
        , coalesce(log_classificacao_equipamento.categoria, 'SEM INFO') as categoria
        , coalesce(log_classificacao_equipamento.equipamento, 'SEM INFO') as equipamento
        , coalesce(log_classificacao_equipamento.propriedade, 'SEM INFO') as propriedade
        , upper('Carga Inicial') as origem
        , upper(log_xls_carga_inicial_registro.localizacao) as destino
        , coalesce(quantidade, 1) as qtd
        , upper(log_xls_carga_inicial_registro.polo) as polo
        , upper(log_xls_carga_inicial_registro.tipo_de_local) as tipo_local
        , '2022-05-13'::date as data_registro
        , log_xls_carga_inicial_registro.file_name || '.xlsx' as file_name
        , coalesce(desconsiderar, false) as desconsiderar
    from {{ref('log_xls_carga_inicial_registro')}} as log_xls_carga_inicial_registro
    left join {{ref('log_classificacao_equipamento')}} as log_classificacao_equipamento on log_xls_carga_inicial_registro.numero_serie = log_classificacao_equipamento.codigo
)
select *
    , row_number() over(partition by codigo order by data_registro desc) as rnk
from cte_table
where not desconsiderar