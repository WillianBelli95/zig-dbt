{{
	config(
		materialized="incremental",
		unique_key="id",
        enabled=true,
        tags=["concil"]
	)
}}

select acquirertransactionid as id
    , zig_int__acquirer_transaction_infos.placeid
    , eventid
    , userid
    , case
        when acquirer = 'braintree' then 'paypal'   
        when acquirer = 'auttar' then 'getnet' 
        when acquirer = 'getnet-online' then 'getnet' 
        when acquirer = 'safraPinpad' then 'safra'
    else acquirer end as acquirer
    , (rfd.rfd_events.beginat - interval '3 hours')::date as beginat
    , "date"
    , hassucceded
    , nsu
    , authorization_code
    , brand
    , card_bin
    , card_last_digits
    , terminal_serial_number
    , null as terminal_fisico -- terminal fisico
    , document
    , card_holder_name
    , amount
    , is_error
    , tipo as "type"
    , null as "tipo_operacao" -- Solicitacao Gabriel R. 28-09-22 inf complementar
    , null as "operacao"
    , isclientec
    , zig_int__acquirer_transaction_infos.dms_timestamp
    , 'zig' as system_origin
from {{ ref('zig_int__acquirer_transaction_infos') }}
left join {{ ref('rfd_events') }}
on zig_int__acquirer_transaction_infos.eventid = rfd_events.id
where 1=1
{% if is_incremental() %}
    and zig_int__acquirer_transaction_infos.dms_timestamp > coalesce((select max(dms_timestamp) from {{ this }} where system_origin = 'zig'), '1900-01-01'::datetime)
{% endif %}

union all

select dbt_id as id
    , codigoevento::text as placeid
    , md5(codigoevento::text || datareferencia::text) as eventid
    , documento as userid
    , lower(case 
    --when codigoevento = '10508' then 'paypal' --Paticia 22/11/2022 solicitou retirar
    when adquirente = 'BRAINTREEPAYPAL' then 'paypal'
    else adquirente end) as acquirer
    , datareferencia::date
    , datahorarealizacao as "date"
    , true hassucceded
    , case
        when lower(adquirente) = 'getnet' and nsu = '' and terminalfisico = '' then paymentid
        when lower(adquirente) = 'getnet' then right('000000' || codigoautorizacao, 6) || right('000000000' || nsu, 9)
        when lower(adquirente) = 'pagseguro' then transacaoadquirente
        when lower(adquirente) = 'braintreepaypal' then paymentid
        when lower(adquirente) = 'paypal' then paymentid
        when lower(adquirente) = 'aarin' then codigoautorizacao
        when lower(adquirente) = 'safra' then  right('000000'||(codigoautorizacao)::text,6) || right('000000000000'||(nsu)::text,12) 
        when lower(adquirente) = 'adyen' then  paymentid
        else 'TO-DO'
    end as nsu
    , codigoautorizacao
    , bandeiracartao as brand
    , null as card_bin
    , ultimosdigitoscartao as card_last_digits
    , terminallogico as terminal_serial_number
    , terminalfisico as terminal_fisico
    , documento as document
    , null as card_holder_name
    , (coalesce(valor, 0) - coalesce(valorbonus, 0)) as amount
    , false is_error
    , case 
    	when formapagamento = 'CARTAO DEBITO' then 'Debit'
		when formapagamento = 'CRÉDITO PARCELADO INTEGRADO' then 'Credit'
		when formapagamento = 'CARTAO CREDITO' then 'Credit'
		when formapagamento = ' ' then 'SEM INFO'
		when formapagamento = 'CRÉDITO A VISTA' then 'Credit'
		when formapagamento = 'PIX' then 'Pix'
		when formapagamento = 'DÉBITO' then 'Debit'
		when formapagamento = 'MULTIBANCO / C. CREDITO' then 'Credit'
		when formapagamento = 'PAYPAL' then 'Paypal'
		when formapagamento = 'DINHEIRO' then 'Dinheiro'
		when formapagamento = 'CRÉDITO' then 'Credit'
		when formapagamento = 'QR ZIGPAY' then 'Qr Zigpay'
		when formapagamento = 'CARTÃO MIFARE' then 'Mifare'
    end as "type"
    , tipo
    , Operacao
    , null as isclientec
    , dms_timestamp
    , 'net' as system_origin
from {{ ref('fin_net_conferencia_adquirencia') }}
where 1=1
{% if is_incremental() %}
    and dms_timestamp > coalesce((select max(dms_timestamp) from {{ this }} where system_origin = 'net'), '1900-01-01'::datetime)
{% endif %}

union all

select
    rfd_pix_payments.id -- id
    , rfd_pix_charges.placeid --placeid
    , rfd_pix_charges.eventid --eventid
    , rfd_pix_charges.userid --userid
    , case rfd_pix_payments.createdby
    when '$AARIN' then 'aarin'  --acquirer 
    else 'VALIDAR'
    end as acquirer
    , (rfd_events.beginat - interval '3 hours')::date as beginat
    , rfd_pix_payments.createdat - interval '3 hours' --"date"
    , True as hassucceded
    , rfd_pix_payments.e2eid as nsu
    , null as authorization_code
    , null as brand
    , null as card_bin
    , null as card_last_digits
    , null as terminal_serial_number -- terminal_fisico
    , null as terminal_fisico
    , null as document
    , null as card_holder_name
    , rfd_pix_charges.value::float /100 as amount
    , False as is_error
    , 'Venda' as type 
    , null as "tipo_operacao"
    , null as isclientec
    , null as "operacao"
    , rfd_pix_payments.dms_timestamp::datetime
    , 'zig_pix' as system_origin
from {{ ref('rfd_pix_payments') }}
join {{ ref('rfd_pix_charges') }} 
    on rfd_pix_payments.pixchargeid  = rfd_pix_charges.id
left join {{ ref('rfd_events') }}
    on rfd_pix_charges.eventid = rfd_events.id
where 1=1
    and rfd_pix_payments.isdeleted = false
    and rfd_pix_charges.paid = true
{% if is_incremental() %}
    and rfd_pix_payments.dms_timestamp > coalesce((select max(dms_timestamp) from {{ this }} where system_origin = 'zig_pix'), '1900-01-01'::datetime)
{% endif %}




