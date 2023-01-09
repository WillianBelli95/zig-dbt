{{
    config(
        materialized='incremental',
        unique_key='psp_reference',
		tags=["concil"]
    )
}}


{%- set source_schema = 'spectrum' -%}
{%- set source_table = 'lnd_ady_dispute' -%} 


with cte_table as (
    select
        *,
        row_number() over(partition by psp_reference order by py_timestamp desc) as rnk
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
        {{normalize_null_values('record_date', 'datetime')}} as record_date,
        record_date_timezone,
        dispute_currency,
        {{normalize_null_values('dispute_amount', 'float' )}} as dispute_amount,
        record_type,
        dispute_psp_reference,
        dispute_reason,
        rfi_scheme_code,
        rfi_reason_code,
        cb_scheme_code,
        cb_reason_code,
        nof_scheme_code,
        nof_reason_code,
        {{normalize_null_values('payment_date', 'datetime' )}} as payment_date, 
        payment_date_timezone,
        payment_currency,
        {{normalize_null_values('payment_amount' , 'float' )}} as payment_amount,
        dispute_date,
        dispute_date_timezone,
        dispute_arn,
        user_name,
        risk_scoring,
        shopper_interaction,
        shopper_name,
        shopper_email,
        shopper_reference,
        shopper_pan,
        iban,
        bic,
        shopper_ip,
        shopper_country,
        issuer_country,
        issuer_id,
        3d_directory_response,
        3d_authentication_response,
        cvc2_response,
        avs_response,
        dispute_auto_defended,
        {{normalize_null_values('dispute_end_date', 'datetime' )}} as dispute_end_date,
        dispute_end_date_timezone,       
        report_name,
        report_account,
        py_timestamp
from cte_table
where 1 = 1 
	and rnk = 1
       