{{
    config(
        materialized='table',
        tags=['hourly']
    )
}}

with cte_table as (
    select
            *,
            rank() over(partition by file_name order by py_timestamp desc) as rnk
    from {{source('spectrum', 'lnd_xls_zigplans_capa_zigplan')}}
)
select
        *
from
        cte_table
where
        rnk = 1