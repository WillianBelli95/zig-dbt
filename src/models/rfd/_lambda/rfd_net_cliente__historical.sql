{{
    config(
        materialized='incremental',
        unique_key='intcodigocliente',
        schema='lambda'
    )
}}

{{ rfd_net_cliente__sql() }}