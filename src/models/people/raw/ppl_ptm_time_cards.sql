{{
	config(
		materialized="incremental",
		unique_key="dms_id"
	)
}}

{% set dms_id = 'md5(date || time || pis)' %}

with cte_table as (
    select *
        , {{ dms_id }} as dms_id
        , row_number() over(partition by dms_id order by py_timestamp desc) as rnk
    from {{source('spectrum','lnd_ptm_time_cards')}}
    where 1=1
    {% if is_incremental() -%}
        {% if get_start_run_hour() == 0 -%}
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
        {% else -%}
            and partition_0::int = date_part(year, current_date)
            and partition_1::int = date_part(month, current_date)
            and partition_2::int = date_part(day, current_date)
        {% endif -%}
    {% endif -%}
)
select dms_id
    , replace(replace(pis, '.', ''), '-', '') as pis
    , (split_part(split_part("date", ', ', 2), '/', 3) || '-' || split_part(split_part("date", ', ', 2), '/', 2) || '-' || split_part(split_part("date", ', ', 2), '/', 1))::date as date_registry
	, (split_part(split_part("date", ', ', 2), '/', 3) || '-' || split_part(split_part("date", ', ', 2), '/', 2) || '-' || split_part(split_part("date", ', ', 2), '/', 1) || ' ' || "time" || ':00')::datetime as datetime_registry
	, "source"
	, manually_changed
	, motive
    , updated_by
    , time_card_index
	, py_timestamp
{% if is_column_present('{{ this.schema }}','{{ this.table }}', 'op') > 0 %}
    , coalesce(op, 'I') as op
{% else %}
	, 'I' as op
{% endif %}
from cte_table
where rnk = 1
