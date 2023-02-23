{{
    config(
        materialized="incremental",       
        tags=["concil"]
    )
}}

{%- set source_schema = 'spectrum' -%}
{%- set source_table = 'lnd_xls_netpay_transactions' -%} 

with cte_table as (
    select *
       -- , rank() over(partition by tarjeta , codigo_de_autorizacion order by py_timestamp desc) rnk
        --, row_number() over(partition by tarjeta , codigo_de_autorizacion order by py_timestamp desc) as rnk_id
    from {{source(source_schema, source_table)}}
    where 1=1
    {{ incremental_partition_where() }}
) select *
from cte_table