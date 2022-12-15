{{
    config(
        materialized="incremental",
        --unique_key="dbt_id",
        tags=["concil"]
    )
    
}}

{%- set source_schema = 'spectrum' -%}
{%- set source_table = 'lnd_ady_received_payments' -%} 

SELECT 
    company_account,
    merchant_account,
    psp_reference,
    merchant_reference,
    payment_method,
    creation_date,
    timezone,
    currency,
    amount,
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
    raw_acquirer_response
from {{source('spectrum','lnd_ady_received_payments')}}
