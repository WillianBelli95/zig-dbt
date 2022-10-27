{{
    config(
        enabled=true
    )
}}

with cte_table as (
    select
        *,
        row_number() over(partition by id order by py_timestamp desc) as rnk
    from {{ source('spectrum', 'lnd_lst_office') }}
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
    {{ normalize_null_values('contenttypeid', '') }} as contenttypeid,
    {{ normalize_null_values('modified', 'datetime') }} as modified,
    {{ normalize_null_values('created', 'datetime') }} as created,
    {{ normalize_null_values('authorid', 'int') }} as authorid,
    {{ normalize_null_values('editorid', 'int') }} as editorid,
    {{ normalize_null_values('guid', '' )}} as guid,
    {{ normalize_null_values('zigoffice', '') }} as zigoffice,
    {{ normalize_null_values('zigofficelocation', '') }} as zigofficelocation,
    {{ normalize_null_values('pa_x00ed_s', '') }} as pa_x00ed_s,
    {{ normalize_null_values('regional', '') }} as regional,
    py_timestamp
from cte_table
where rnk = 1
