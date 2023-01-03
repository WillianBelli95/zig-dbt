{{
    config(
        materialized='incremental',
        unique_key='psp_reference',
        tags=["concil"]
    )
}}

{%- set source_schema = 'spectrum' -%}
{%- set source_table = 'lnd_ady_received_payments' -%}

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

SELECT 
    company_account,
    merchant_account,
    psp_reference,
    merchant_reference,
    payment_method,
    {{normalize_null_values('creation_date',  'datetime')}} as creation_date,
    timezone,
    currency,
    {{normalize_null_values('amount' , 'float')}} as amount,
    "type",
    risk_scoring,
    shopper_interaction,
    shopper_name,
    shopper_pan,
    shopper_ip,
    shopper_country,
    issuer_name,
    issuer_id,
    issuer_city,
    issuer_country,
    acquirer_response,
    authorisation_code,
    shopper_email,
    shopper_reference,
    "3d_directory_response",
    "3d_authentication_response",
    cvc2_response,
    avs_response,
    billing_street,
    billing_house_number_name,
    billing_city,
    billing_postal_code_zip,
    billing_state_province,
    billing_country,
    delivery_street,
    delivery_house_number_name,
    delivery_city,
    delivery_postal_code_zip,
    delivery_state_province,
    delivery_country,
    acquirer_reference,
    payment_method_variant,
    raw_acquirer_response,
    report_name,
	report_account,
    py_timestamp
from cte_table
where 1=1
    and rnk = 1