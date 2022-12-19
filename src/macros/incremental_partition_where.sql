{%- macro incremental_partition_where() -%}
{% if is_incremental() -%}
    {% if get_exec_hour() == 19 -%}
        and ((
                partition_0::int = date_part(year, current_date)
                and partition_1::int = date_part(month, current_date)
                and partition_2::int = date_part(day, current_date)
            ) or (
                partition_0::int = date_part(year, current_date + interval '1 days')
                and partition_1::int = date_part(month, current_date + interval '1 days')
                and partition_2::int = date_part(day, current_date + interval '1 days')
            ) or (
                partition_0::int = date_part(year, current_date - interval '1 days')
                and partition_1::int = date_part(month, current_date - interval '1 days')
                and partition_2::int = date_part(day, current_date - interval '1 days')
            )
        )
    {% else -%}
        and partition_0::int = date_part(year, current_date)
        and partition_1::int = date_part(month, current_date)
        and partition_2::int = date_part(day, current_date)
    {% endif -%}
{% endif -%}
{%- endmacro -%}