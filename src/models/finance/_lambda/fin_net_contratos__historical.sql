{{
    config(
        materialized='incremental',
        unique_key='codevento',
        schema='lambda'
    )
}}

{{ fin_net_contratos__sql() }}