{{
    config(
        materialized='incremental',
        unique_key='psp_reference'
    )
}}

{%- set source_schema = 'spectrum' -%}
{%- set source_table = 'lnd_ady_settlement_detail' -%} 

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
        {{normalize_null_values('creation_date','datetime')}} as creation_date,
        timezone,
        "type",
        modification_reference,
        {{normalize_null_values('gross_currency',  'float')}} as gross_currency,
        {{normalize_null_values('gross_debit_gc',  'float')}} as gross_debit_gc,
        {{normalize_null_values('gross_credit_gc',  'float')}} as gross_credit_gc,
        exchange_rate,
        {{normalize_null_values('net_currency',  'float')}} as net_currency,
        {{normalize_null_values('net_debit_nc',  'float')}} as net_debit_nc,
        {{normalize_null_values('net_credit_nc',  'float')}} as net_credit_nc,
        {{normalize_null_values('commission_nc',  'float')}} as commission_nc,
        {{normalize_null_values('markup_nc',  'float')}} as markup_nc,
        {{normalize_null_values('scheme_fees_nc',  'float')}} as scheme_fees_nc,
        {{normalize_null_values('interchange_nc',  'float')}} as interchange_nc,
        advanced_nc,
        advancement_code,
        advancement_batch,
        batch_number,
        acquirer,
        modification_merchant_reference,
        payment_method_variant,
        booking_date,
        booking_date_timezone,
        additionaltype,
        installments,
        issuer_country,
        shopper_country,
        merchant_order_reference,
        booking_type,
        report_name,
        report_account,
        py_timestamp
from cte_table
where 1 = 1 
	and rnk = 1
    and merchant_reference  not like '%Pay%'
