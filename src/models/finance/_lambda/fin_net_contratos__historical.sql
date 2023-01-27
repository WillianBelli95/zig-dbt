{{
    config(
        materialized='incremental',
        unique_key='codevento',
        schema='lambda',
        enabled=false
    )
}}

{{ fin_net_contratos__sql() }}