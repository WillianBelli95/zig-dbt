{{
	config(
		materialized="incremental",
		unique_key="dms_id"
	)
}}

{% set dms_id = 'md5(date || employee_id)' %}

with cte_table as (
    select *
        , {{ dms_id }} as dms_id
        , row_number() over(partition by dms_id order by py_timestamp desc) as rnk
    from {{source('spectrum','lnd_ptm_work_days')}}
    where 1=1
    {% if is_incremental() -%}
        {% if get_start_run_hour() == 0 -%}
        and (
            and partition_0::int = date_part(year, current_date)
            and partition_1::int = date_part(month, current_date)
            and partition_2::int = date_part(day, current_date)
        ) or (
            and partition_0::int = date_part(year, current_date - interval '1 days')
            and partition_1::int = date_part(month, current_date - interval '1 days')
            and partition_2::int = date_part(day, current_date - interval '1 days')
        ) or (
            and partition_0::int = date_part(year, current_date + interval '1 days')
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
select dms_id
    , employee_id 
	, employee_name
	, job_title_name
	, team_name
	, (split_part(split_part("date", ',', 2), '/', 3) || '-' || split_part(split_part("date", ',', 2), '/', 2) || '-' || trim(split_part(split_part("date", ',', 2), '/', 1)))::date
	, split_part("date", ',', 1) as week_day
	, case shift_appointments when '[]' then 'Não' else 'Sim' end as work_day
	, holiday
	, json_extract_path_text(json_extract_array_element_text(time_cards, 0, true), 'csv_value', true) as first_reg
	, json_extract_path_text(json_extract_array_element_text(time_cards, 1, true), 'csv_value', true) as second_reg
	, json_extract_path_text(json_extract_array_element_text(time_cards, 2, true), 'csv_value', true) as third_reg
	, json_extract_path_text(json_extract_array_element_text(time_cards, 3, true), 'csv_value', true) as forth_reg
	, json_extract_path_text(json_extract_array_element_text(extra_time, 0, true), 'value', true) as extra_hour_1
	, json_extract_path_text(json_extract_array_element_text(extra_time, 1, true), 'value', true) as extra_hour_2
	, replace(replace(replace(split_part(summary, ',', '4') , '\'', ''), ']', ''), '[', '') as shift_time
	, replace(replace(replace(split_part(summary, ',', '3') , '\'', ''), ']', ''), '[', '') as interval_time
	, replace(replace(replace(split_part(summary, ',', '1') , '\'', ''), ']', ''), '[', '') as credit_time
	, replace(replace(replace(split_part(summary, ',', '2') , '\'', ''), ']', ''), '[', '') as debit_time
	, motive
	, py_timestamp
{% if is_column_present('{{ this.schema }}','{{ this.table }}', 'op') > 0 %}
    , coalesce(op, 'I') as op
{% else %}
	, 'I' as op
{% endif %}
from cte_table
where rnk = 1
