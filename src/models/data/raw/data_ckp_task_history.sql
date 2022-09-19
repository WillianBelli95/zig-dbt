{{
    config(
        materialized="incremental",
        unique_key="id",
        enabled=false
    )
}}

with cte_table as (
    select *
    from {{source('spectrum','lnd_ckp_task_history')}}
)
select *
from cte_table