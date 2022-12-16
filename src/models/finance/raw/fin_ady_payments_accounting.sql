{%- set source_schema = 'spectrum' -%}
{%- set source_table = 'lnd_ady_payments_accounting' -%} 


select 
	company_account,
	merchant_account,
	psp_reference,
	merchant_reference,
	payment_method,
	{{normalize_null_values('booking_date', 'datetime')}} as booking_date,
	timezone,
	main_currency,
	{{normalize_null_values('main_amount',  'float')}} as main_amount,
	record_type,
	payment_currency,
	{{normalize_null_values('received_pc','float')}} as received_pc,
	{{normalize_null_values('authorised_pc', 'float')}} as authorised_pc,
	{{normalize_null_values('captured_pc',  'float')}} as captured_pc,
	settlement_currency,
	{{normalize_null_values('payable_sc', 'float')}} as payable_sc,
	{{normalize_null_values('commission_sc', 'float')}} as commission_sc,
	{{normalize_null_values('markup_sc', 'float')}} markup_sc,
	{{normalize_null_values('scheme_fees_sc' ,'float')}} as scheme_fees_sc,
	{{normalize_null_values('interchange_sc', 'float')}} as interchange_sc,
	{{normalize_null_values('processing_fee_currency' , 'float')}} as processing_fee_currency,
	{{normalize_null_values('processing_fee_fc' , 'float')}} as processing_fee_fc,
	user_name,
	payment_method_variant,
	modification_merchant_reference,
	report_name,
	report_account,
	py_timestamp
from {{source(source_schema, source_table)}}