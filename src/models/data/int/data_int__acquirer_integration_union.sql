{{
	config(
		materialized="incremental",
		unique_key="dbt_id",
        enabled=true
	)
}}

{% set dbt_id = 'md5(id || table_origin)' %}

with cte_table as (
    select id
        , fin_get_detalhe_cv.cod_autorizacao
        , fin_get_detalhe_cv.nsu_adquirente
        , right('000000'||(fin_get_detalhe_cv.cod_autorizacao)::text,6) || right('000000000'||(fin_get_detalhe_cv.nsu_adquirente)::text,9) as nsu
        --, 'adq NET/ZIG' as tipo_adquirencia
        , valor_transacao
        , valor_comissao_venda
        , numero_parcelas
        , valor_parcela 
        , cod_terminal
        , left(numero_cartao, 6) as cartao_bin
        , right(numero_cartao, 4) as cartao_holder
        , 'sem info' as Produto
        , 'sem info' as Bandeira
        , case status_transacao 
        	when 'C' then 'Venda'
        	else 'VALIDAR'
        end::text as tipo_evento
        , dt_transacao
        , dt_pagamento
        , 'getnet' as acquirer
        ,'fin_get_detalhe_cv' as table_origin
        , coalesce(dt_ref, '2022-01-01')::datetime as dms_timestamp
    from {{ ref('fin_get_detalhe_cv') }}
    where 1=1
    {%- if is_incremental() %}
        and dms_timestamp::datetime > (select max(dms_timestamp) from {{ this }} where table_origin = 'fin_get_detalhe_cv')
    {%- endif %}

    union all
    
    select movimento_api_codigo
        , codigo_autorizacao
        , nsu
        , codigo_transacao
       -- , 'adq NET/ZIG' as tipo_adquirencia
        , valor_original_transacao
        , taxa_intermediacao
        , quantidade_parcela
        , valor_parcela
        , numero_serie_leitor
        , cartao_bin
        , cartao_holder
        , 'sem info' as produto
        , Upper(instituicao_financeira) as bandeira
        , case tipo_evento
        	when '1' then 'Venda'
        	when '2' then 'Ajuste a credito'
        	when '3' then 'Ajuste a debito'
        	when '4' then 'Saque'
        	when '5' then 'Chargeback'
        	when '6' then 'Cancelamento'
        	when '11' then 'Pre-chargeback'
        	else 'VALIDAR'
        end::text as tipo_evento
        , data_inicial_transacao
        , data_prevista_pagamento
        , 'pagseguro' as acquirer
        , 'fin_pgs_transacional' as table_origin
        , py_timestamp::datetime
    from {{ ref('fin_pgs_transacional') }}
    where 1=1
    {%- if is_incremental() %}
        and py_timestamp::datetime > (select max(dms_timestamp) from {{ this }} where table_origin = 'fin_pgs_transacional')
    {%- endif %}

    union all

    select record_id
        , null
        , null
        , order_id
        --, 'adq NET/ZIG' as tipo_adquirencia
        , presentment_amount
        , total_fee_amount
        , number_of_installments
        , null
        , merchant_account_id
        , null
        , null
        , Upper(card_type) as produto
        , Upper(payment_instrument_subtype) as bandeira
        , case record_type 
        	when 'sale' then 'Venda'
        	when 'refund' then 'Estorno' -- ver qual numero para refund
        	else 'VALIDAR'
        end::text as tipo_evento   	
        , effective_date
        , projected_disbursement_date
        , 'braintree' as acquirer
        ,'fin_btr_activity_report' as table_origin
        , py_timestamp::datetime
    from {{ ref('fin_btr_activity_report') }}
    where 1=1
    {%- if is_incremental() %}
        and py_timestamp::datetime > (select max(dms_timestamp) from {{ this }} where table_origin = 'fin_btr_activity_report')
    {%- endif %}

    union all

    select movimento_api_codigo
        , codigo_autorizacao
        , nsu
        , codigo_transacao
        --, 'adq NET/ZIG' as tipo_adquirencia
        , valor_original_transacao
        , taxa_intermediacao
        , quantidade_parcela
        , valor_parcela
        , null --numero_serie_leitor
        , cartao_bin
        , cartao_holder
        , 'sem info' as produto
        , Upper(instituicao_financeira) as bandeira
        , case tipo_evento
        	when '1' then 'Venda'
        	when '2' then 'Ajuste a credito'
        	when '3' then 'Ajuste a debito'
        	when '4' then 'Saque'
        	when '5' then 'Chargeback'
        	when '6' then 'Cancelamento'
        	when '11' then 'Pre-chargeback'
        	else 'VALIDAR'
        end::text as tipo_evento
        , data_inicial_transacao
        , null -- data_prevista_pagamento
        , 'pagseguro' as acquirer
        , 'fin_pgs_financeiro' as table_origin
        , py_timestamp::datetime
    from {{ref('fin_pgs_financeiro')}}
    where 1=1
    {%- if is_incremental() %}
        and py_timestamp::datetime > (select max(dms_timestamp) from {{ this }} where table_origin = 'fin_pgs_financeiro')
    {%- endif %}
)
select *
    , {{ dbt_id }} as dbt_id
from cte_table