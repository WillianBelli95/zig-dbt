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
    from {{source('spectrum', 'lnd_xls_zigplans_PSE')}}
)
select
        item,
        {{normalize_null_values('solicitacao', 'int')}} as solicitacao,
        file_name,
        rev,
        py_timestamp
from
        cte_table
where
        rnk = 1