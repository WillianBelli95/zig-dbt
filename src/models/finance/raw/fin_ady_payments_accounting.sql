{{
    config(
        materialized="incremental",
        --unique_key="dbt_id",
        tags=["concil"]
    )
}}

{%- set source_schema = 'spectrum' -%}
{%- set source_table = 'lnd_ady_payments_accounting' -%} 


select *
	company_account,
	merchant_account,
	psp_reference,
	merchant_reference,
	payment_method,
	booking_date,
	timezone,
	main_currency,
	main_amount,
	record_type,
	payment_currency,
	received_pc,
	authorised_pc,
	captured_pc,
	settlement_currency,
	payable_sc,
	commission_sc,
	markup_sc,
	scheme_fees_sc,
	interchange_sc,
	processing_fee_currency,
	processing_fee_fc,
	user_name,
	payment_method_variant,
	modification_merchant_reference,
	report_name,
	report_account
from {{source('spectrum','lnd_ady_payments_accounting')}}