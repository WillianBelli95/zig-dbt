{{
    config(
        enabled=true,
        materialized='incremental',
        unique_key='dbt_id'
    )
}}

with cte_table as (
    select
        *,
        md5(conveniaid || date_ref::text) as dbt_id,
        row_number() over(partition by conveniaid, date_ref order by py_timestamp desc) as rnk
    from {{ source('spectrum', 'lnd_glue_horas_a_pagar') }}
    where 1=1
        {{ incremental_partition_where() }}
)
select *
from cte_table
where rnk = 1