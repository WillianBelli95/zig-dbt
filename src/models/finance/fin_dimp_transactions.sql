{{
	config(
		materialized="incremental",
		unique_key="dimp_transaction_id",
		enabled=false
	)
}}

select zig_int__acquirer_transaction_infos.acquirertransactionid as dimp_transaction_id
	, zig_int__acquirer_transaction_infos.nsu
	, zig_int__acquirer_transaction_infos.date - interval '3 hours' as datetime_ref
	, data_int__acquirer_integration_union.dt_transacao
	, to_char((zig_int__acquirer_transaction_infos.date - interval '3 hours'), 'YYYYMMDD') as data_ref
	, to_char((zig_int__acquirer_transaction_infos.date - interval '3 hours'), 'HHMISS') as time_ref
	, zig_int__acquirer_transaction_infos.placeid
	, zig_int__acquirer_transaction_infos.acquirer
	, case zig_int__acquirer_transaction_infos.acquirer
			when 'getnet-online' then coalesce(zig_int__acquirer_transaction_infos.terminal_serial_number, data_int__acquirer_integration_union.cod_terminal, 'EC969297')
			else coalesce(zig_int__acquirer_transaction_infos.terminal_serial_number, data_int__acquirer_integration_union.cod_terminal)
		end as cod_terminal
	, zig_int__acquirer_transaction_infos.amount
	, data_int__acquirer_integration_union.valor_transacao
	, is_error
from {{ref('zig_int__acquirer_transaction_infos')}}
left join {{ref('data_int__acquirer_integration_union')}}
	on zig_int__acquirer_transaction_infos.nsu = data_int__acquirer_integration_union.nsu
	and zig_int__acquirer_transaction_infos.amount = data_int__acquirer_integration_union.valor_transacao
	and (
		(zig_int__acquirer_transaction_infos.date - interval '3 hours' - interval '2 days')::date <= data_int__acquirer_integration_union.dt_transacao::date
		or (zig_int__acquirer_transaction_infos.date - interval '3 hours' + interval '2 days')::date >= data_int__acquirer_integration_union.dt_transacao::date
	)
where hassucceded
{% if is_incremental() %}
	and zig_int__acquirer_transaction_infos.date - interval '3 hours' > (select max(datetime_ref) from {{ this }}) 
{% endif %}
