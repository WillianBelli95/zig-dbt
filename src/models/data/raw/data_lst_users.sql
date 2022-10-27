{{
    config(
        enabled=true
    )
}}

with cte_table as (
    select
        *,
        row_number() over(partition by id order by py_timestamp desc) as rnk
    from {{ source('spectrum', 'lnd_lst_users') }}
    where 1=1
        and py_timestamp is not null
    {% if is_incremental() -%}
        {% if get_start_run_hour() == 0 -%}
        and (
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
        )
        {% else -%}
            and partition_0::int = date_part(year, current_date)
            and partition_1::int = date_part(month, current_date)
            and partition_2::int = date_part(day, current_date)
        {% endif -%}
    {% endif -%}
)
select
    id::int as id,
    {{ normalize_null_values('title', '') }} as "user_name",
    {{ normalize_null_values('email', '') }} as user_email,
    {{ normalize_null_values('principaltype', '') }} as principaltype,
    {{ normalize_null_values('userprincipalname', '') }} as userprincipalname
from cte_table
where rnk = 1
