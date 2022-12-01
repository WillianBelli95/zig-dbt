{{
    config(
        enabled=true,
        materialized='incremental',
        unique_key='id'
    )
}}

with cte_table as (
    select
        *,
        row_number() over(partition by baladeiro_id order by py_timestamp desc) rnk
    from {{ source('spectrum', 'lnd_lst_cadastro_placeevento') }}
)
select
    *
from cte_table