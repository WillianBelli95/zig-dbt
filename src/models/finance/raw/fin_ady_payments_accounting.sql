{{
    config(
        materialized='incremental',
        unique_key=['psp_reference', 'record_type'],
		tags=["concil"]
    )
}}


{%- set source_schema = 'spectrum' -%}
{%- set source_table = 'lnd_ady_payments_accounting' -%} 


with cte_table as (
    select
        *,
        row_number() over(partition by psp_reference, record_type order by py_timestamp desc) as rnk
    from {{source(source_schema, source_table)}}
    where 1=1
    {% if is_incremental() %}
        and partition_0::int = date_part('year', current_date)
        and partition_1::int = date_part('month', current_date)
        and partition_2::int = date_part('day', current_date)
        and py_timestamp >= (select max(py_timestamp) from {{ this }})
    {% endif %}
)


select 
	company_account,
	merchant_account,
	psp_reference,
	merchant_reference,
	payment_method,
	{{normalize_null_values('booking_date', 'datetime')}} as booking_date,
	timezone,
	{{normalize_null_values('payout_date', 'datetime')}} as payout_date,
	main_currency,
	{{normalize_null_values('main_amount',  'float')}} as main_amount,
	record_type,
	payment_currency,
	{{normalize_null_values('received_pc','float')}} as received_pc,
	{{normalize_null_values('authorised_pc', 'float')}} as authorised_pc,
	{{normalize_null_values('captured_pc',  'float')}} as captured_pc,
	settlement_currency,
	{{normalize_null_values('payable_sc', 'float')}} as payable_sc,
	{{normalize_null_values('commission_sc', 'float')}} *(-1) as commission_sc,
	{{normalize_null_values('markup_sc', 'float')}} *(-1) as markup_sc,
	{{normalize_null_values('scheme_fees_sc' ,'float')}} *(-1) as scheme_fees_sc,
	{{normalize_null_values('interchange_sc', 'float')}} *(-1) as interchange_sc,
	{{normalize_null_values('processing_fee_currency' , 'float')}} as processing_fee_currency,
	{{normalize_null_values('processing_fee_fc' , 'float')}} as processing_fee_fc,
	user_name,
	payment_method_variant,
	acquirer,
	mid,
	modification_merchant_reference,
	installments_pc,
	advanced_pc,
	advancement_code,
	installments,
	merchant_order_reference,
	advancement_batch,
	booking_type,
	"advancement_fee_%" as advancement_fee ,
	unique_terminal_id , 
	report_name,
	report_account,
	py_timestamp
from cte_table
where 1 = 1 
	and rnk = 1