{{
	config(
		materialized="incremental",
		unique_key="id",
        enabled=true
	)
}}

select acquirertransactionid as id
    , placeid
    , eventid
    , userid
    , acquirer
    , "date"
    , hassucceded
    , nsu
    , authorization_code
    , brand
    , card_bin
    , card_last_digits
    , terminal_serial_number
    , document
    , card_holder_name
    , amount
    , is_error
    , tipo as "type"
    , null as "operacao"
    , dms_timestamp
    , 'zig' as system_origin
from {{ ref('zig_int__acquirer_transaction_infos') }}
where 1=1
{% if is_incremental() %}
    and dms_timestamp > (select max(dms_timestamp) from {{ this }} where system_origin = 'zig') 
{% endif %}

union all

select dbt_id as id
    , codigoevento::text as placeid
    , md5(codigoevento::text || datareferencia::text) as eventid
    , documento as userid
    , lower(adquirente) as acquirer
    , datahorarealizacao as "date"
    , true hassucceded
    , case lower(adquirente)
        when 'getnet' then right('000000' || codigoautorizacao, 6) || right('000000000' || nsu, 9)
        when 'pagseguro' then transacaoadquirente
        else 'TO-DO'
    end as nsu
    , codigoautorizacao
    , bandeiracartao as brand
    , null as card_bin
    , ultimosdigitoscartao as card_last_digits
    , terminalfisico as terminal_serial_number
    , documento as document
    , null as card_holder_name
    , valor as amount
    , false is_error
    , 'TO-DO' as "type"
    , Operacao
    , dms_timestamp
    , 'net' as system_origin
from {{ ref('fin_net_conferencia_adquirencia') }}
where 1=1
{% if is_incremental() %}
    and dms_timestamp > (select max(dms_timestamp) from {{ this }} where system_origin = 'net') 
{% endif %}

union all
select
    rfd_pix_payments.id -- id
    , rfd_pix_charges.placeid --placeid
    , rfd_pix_charges.eventid --eventid
    , rfd_pix_charges.userid --userid
    , case rfd_pix_payments.createdby
    when '$AARIN' then 'Aarin'  --acquirer 
    else 'VALIDAR'
    end as acquirer
    , rfd_pix_payments.createdat --"date"
    , True as hassucceded
    , null as nsu
    , null as authorization_code
    , null as brand
    , null as card_bin
    , null as card_last_digits
    , null as terminal_serial_number
    , null as document
    , null as card_holder_name
    , rfd_pix_charges.value::float /100 as amount
    , False as is_error
    , case rfd_pix_payments.op
    when '1' then 'Venda' 
    else 'VALIDAR'
    end as type --tipo as "type"
    , null as "operacao"
    , rfd_pix_payments.dms_timestamp::datetime
    , 'zig' as system_origin
from {{ ref('rfd_pix_payments') }}
join {{ ref('rfd_pix_charges') }} 
    on rfd_pix_payments.pixchargeid  = rfd_pix_charges.id 
where 1=1
    and rfd_pix_payments.isdeleted = false
    and rfd_pix_charges.paid = true
{% if is_incremental() %}
    and rfd_pix_payments.dms_timestamp > (select max(dms_timestamp) from {{ this }} where system_origin = 'zig') 
{% endif %}




