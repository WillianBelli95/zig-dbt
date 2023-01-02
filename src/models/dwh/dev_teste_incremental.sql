{{
    config(
        materialized='incremental',
        unique_key='unique_id'
    )
}}

with cte_table as (
    select
        1 as unique_id,
        'z' as flag
    union all
    select
        2, 'g'
    union all
    select 3, 'h'
)
select * from cte_table
where 1=1
{% if is_incremental() %}
    and unique_id = 1
{% endif %}