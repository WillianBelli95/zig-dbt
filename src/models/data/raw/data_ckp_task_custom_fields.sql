{{
    config(
        enabled=true,
        materialized="incremental",
        unique_key="dbt_id",
        tags=['daily']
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
    {% if is_incremental() %}
        {% if get_start_run_hour() == 0 %}
        and ((
            partition_0::int = date_part(year, current_date)
            and partition_1::int = date_part(month, current_date)
            and partition_2::int = date_part(day, current_date)
        ) or (
            partition_0::int = date_part(year, current_date - interval '1 days')
            and partition_1::int = date_part(month, current_date - interval '1 days')
            and partition_2::int = date_part(day, current_date - interval '1 days')
        ) or (
            partition_0::int = date_part(year, current_date + interval '1 days')
            and partition_1::int = date_part(month, current_date + interval '1 days')
            and partition_2::int = date_part(day, current_date + interval '1 days')
        ))
        {% else %}
            and partition_0::int = date_part(year, current_date)
            and partition_1::int = date_part(month, current_date)
            and partition_2::int = date_part(day, current_date)
        {% endif %}
    {% endif %}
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
