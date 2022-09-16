{{
	config(
		materialized="incremental",
		unique_key="movimento_api_codigo"
	)
}}

with cte_table as (
    select *
        , row_number() over(partition by movimento_api_codigo order by py_timestamp desc) as rnk
    from {{source('spectrum','lnd_pgs_financeiro')}}
    where 1=1
    {% if is_incremental() -%}
        {% if get_start_run_hour() == 0 -%}
        and (
            partition_0::int = date_part(year, current_date)
            and partition_1::int = date_part(month, current_date)
            and partition_2::int = date_part(day, current_date)
        ) or (
            partition_0::int = date_part(year, current_date - interval '1 days')
            and partition_1::int = date_part(month, current_date - interval '1 days')
            and partition_2::int = date_part(day, current_date - interval '1 days')
        ) or (
            partition_0::int = date_part(year, current_date + interval '1 days')
            and partition_1::int = date_part(month, current_date + interval '1 days')
            and partition_2::int = date_part(day, current_date + interval '1 days')
        )
        {% else -%}
            and partition_0::int = date_part(year, current_date)
            and partition_1::int = date_part(month, current_date)
            and partition_2::int = date_part(day, current_date)
        {% endif -%}
    {% endif -%}
)
select movimento_api_codigo
    , {{ normalize_null_values('tipo_registro', 'int') }} as tipo_registro
    , {{ normalize_null_values('estabelecimento', 'int') }} as estabelecimento
    , {{ normalize_null_values('data_inicial_transacao', 'date') }} as data_inicial_transacao
    , (data_venda_ajuste || ' ' || hora_venda_ajuste)::datetime as data_venda_ajuste
    , {{ normalize_null_values('tipo_evento', 'int') }} as tipo_evento
    , {{ normalize_null_values('tipo_transacao', 'int') }} as tipo_transacao
    , codigo_transacao
    , codigo_venda
    , {{ normalize_null_values('valor_total_transacao', 'float') }} as valor_total_transacao
    , {{ normalize_null_values('valor_parcela','float') }} as valor_parcela
    , pagamento_prazo
    , {{ normalize_null_values('plano', 'int') }} as plano
    , {{ normalize_null_values('parcela', 'int')}} as parcela
    , {{ normalize_null_values('quantidade_parcela', 'int') }} as quantidade_parcela
    , {{ normalize_null_values('data_movimentacao', 'date') }} as data_movimentacao
    , {{ normalize_null_values('taxa_parcela_comprador', 'float') }} as taxa_parcela_comprador
    , {{ normalize_null_values('tarifa_boleto_compra', 'float') }} as tarifa_boleto_compra
    , {{ normalize_null_values('valor_original_transacao', 'float') }} as valor_original_transacao
    , {{ normalize_null_values('taxa_parcela_vendedor', 'float') }} as taxa_parcela_vendedor
    , {{ normalize_null_values('taxa_intermediacao', 'float') }} as taxa_intermediacao
    , {{ normalize_null_values('tarifa_intermediacao', 'float') }} as tarifa_intermediacao
    , {{ normalize_null_values('tarifa_boleto_vendedor', 'float') }} as tarifa_boleto_vendedor
    , {{ normalize_null_values('taxa_rep_aplicacao', 'float') }} as taxa_rep_aplicacao
    , {{ normalize_null_values('valor_liquido_transacao', 'float') }} as valor_liquido_transacao
    , {{ normalize_null_values('taxa_antecipacao', 'float') }} as taxa_antecipacao
    , {{ normalize_null_values('valor_liquido_antecipacao', 'float') }} as valor_liquido_antecipacao
    , {{ normalize_null_values('status_pagamento', 'int') }} as status_pagamento
    , {{ normalize_null_values('identificador_revenda', '') }} as identificador_revenda
    , {{ normalize_null_values('meio_pagamento', 'int') }} as meio_pagamento
    , instituicao_financeira
    , canal_entrada
    , {{ normalize_null_values('leitor', 'int') }} as leitor
    , {{ normalize_null_values('meio_captura', 'int') }} as meio_captura
    , {{ normalize_null_values('cod_banco', '') }} as cod_banco
    , {{ normalize_null_values('banco_agencia', '') }} as banco_agencia
    , {{ normalize_null_values('conta_banco', '') }} as conta_banco
    , {{ normalize_null_values('num_logico', '') }} as num_logico
    , nsu
    , cartao_bin
    , cartao_holder
    , codigo_autorizacao
    , codigo_cv
    , py_timestamp
from cte_table
where rnk = 1
