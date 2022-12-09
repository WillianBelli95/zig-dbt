{{
    config(
        enabled=true,
        materialized="incremental",
        unique_key="dbt_id",
        tags=['hourly']
    )
}}

with cte_table as (
    select
        *
        , md5(id || custom_field_id) as dbt_id
        , row_number() over(partition by md5(id || custom_field_id) order by py_timestamp desc) as rnk
    from
        {{source('spectrum','lnd_ath_ckp_custom_fields')}}
    where 1=1
    {{ incremental_partition_where() }}
)
select
    dbt_id,
    id,
    custom_field_id,
    custom_field_name,
    custom_field_type,
    {{ normalize_null_values('custom_field_value', '') }} as custom_field_value,
    py_timestamp
from cte_table
where rnk = 1
