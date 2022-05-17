with cte_table as (
    select log_xls_movimentacao_registro.codigo
        , coalesce(log_classificacao_equipamento.categoria || ' ' || log_classificacao_equipamento.equipamento, 'Sem Info') as modelo
        , coalesce(log_classificacao_equipamento.categoria, 'Sem Info') as categoria
        , coalesce(log_classificacao_equipamento.equipamento, 'Sem Info') as equipamento
        , coalesce(log_classificacao_equipamento.adquirencia, 'Sem Info') as adquirencia
        , upper(log_xls_movimentacao_registro.origem) as origem
        , upper(log_xls_movimentacao_registro.destino) as destino
        , coalesce(log_xls_movimentacao_registro.qtd, 1) as qtd
        , null as polo
        , null as tipo_local
        , log_xls_movimentacao_registro.date_register as data_registro
    from {{ref('log_xls_movimentacao_registro')}} as log_xls_movimentacao_registro
    left join {{ref('log_classificacao_equipamento')}} as log_classificacao_equipamento on log_xls_movimentacao_registro.codigo = log_classificacao_equipamento.codigo
    union all 
    select numero_serie
        , coalesce(log_classificacao_equipamento.categoria || ' ' || log_classificacao_equipamento.equipamento, log_xls_carga_inicial_registro.modelo) as modelo
        , coalesce(log_classificacao_equipamento.categoria, 'Sem Info') as categoria
        , coalesce(log_classificacao_equipamento.equipamento, 'Sem Info') as equipamento
        , coalesce(log_classificacao_equipamento.adquirencia, 'Sem Info') as adquirencia
        , upper('Carga Inicial') as origem
        , upper(log_xls_carga_inicial_registro.localizacao) as destino
        , 1 as qtd
        , log_xls_carga_inicial_registro.polo as polo
        , log_xls_carga_inicial_registro.tipo_de_local as tipo_local
        , log_xls_carga_inicial_registro.py_timestamp as data_registro
    from {{ref('log_xls_carga_inicial_registro')}} as log_xls_carga_inicial_registro
    left join {{ref('log_classificacao_equipamento')}} as log_classificacao_equipamento on log_xls_carga_inicial_registro.numero_serie = log_classificacao_equipamento.codigo
)
select *
    , row_number() over(partition by codigo order by data_registro desc) as rnk
from cte_table