{{
	config(
		materialized="incremental",
		unique_key="id",
        enabled=true
	)
}}

with cte_table as (
    select id
        , fin_get_detalhe_cv.cod_autorizacao
        , fin_get_detalhe_cv.nsu_adquirente
        , right('000000'||(fin_get_detalhe_cv.cod_autorizacao)::text,6) || right('000000000'||(fin_get_detalhe_cv.nsu_adquirente)::text,9) as nsu
        , valor_transacao
        , valor_comissao_venda
        , numero_parcelas
        , valor_parcela 
        , cod_terminal
        , left(numero_cartao, 6) as cartao_bin
        , right(numero_cartao, 4) as cartao_holder
        , null as tipo_evento
        , dt_transacao
        , dt_pagamento
        , 'getnet' as acquirer
        , case ec
            when 4711484 then 'NetPDV'
            when 4148426 then 'Zigpay'
            else 'VALIDAR'
        end as system_origin
        , coalesce(dt_ref, '2022-01-01')::datetime as dms_timestamp
    from {{ ref('fin_get_detalhe_cv') }}
    where 1=1
    {%- if is_incremental() %}
        and dms_timestamp::datetime > (select max(dms_timestamp) from {{ this }} where acquirer = 'getnet')
    {%- endif %}

    union all
    
    select movimento_api_codigo
        , codigo_autorizacao
        , nsu
        , codigo_transacao
        , valor_original_transacao
        , taxa_intermediacao
        , quantidade_parcela
        , valor_parcela
        , numero_serie_leitor
        , cartao_bin
        , cartao_holder
        , tipo_evento
        , data_inicial_transacao
        , data_prevista_pagamento
        , 'pagseguro' as acquirer
        , 'VALIDAR'
        , py_timestamp::datetime
    from {{ ref('fin_pgs_transacional') }}
    where 1=1
    {%- if is_incremental() %}
        and py_timestamp::datetime > (select max(dms_timestamp) from {{ this }} where acquirer = 'pagseguro')
    {%- endif %}

    union all

    select record_id
        , null
        , null
        , order_id
        , presentment_amount
        , total_fee_amount
        , number_of_installments
        , null
        , merchant_account_id
        , null
        , null
        , null
        , effective_date
        , projected_disbursement_date
        , 'braintree' as acquirer
        , 'VALIDAR'
        , py_timestamp::datetime
    from {{ ref('fin_btr_activity_report') }}
    where 1=1
        and record_type = 'sale'
    {%- if is_incremental() %}
        and py_timestamp::datetime > (select max(dms_timestamp) from {{ this }} where acquirer = 'pagseguro')
    {%- endif %}
)
select * from cte_table