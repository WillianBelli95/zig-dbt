{{
	config(
		materialized="incremental",
		unique_key="id",
        enabled=false
	)
}}

{% set table_id = "md5(clickup_id || status)" %}

with cte_table as (
    select *
        , {{ table_id }} as id
        , row_number() over(partition by {{ table_id }} order by coalesce(py_timestamp, '1900-01-01'::datetime) desc) as rnk
    from {{source('spectrum','lnd_ckp_tasks_status_history')}}
    where 1=1
    {% if is_incremental() %}
        {% if get_start_run_hour() == 0 %}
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
        {% else %}
            and partition_0::int = date_part(year, current_date)
            and partition_1::int = date_part(month, current_date)
            and partition_2::int = date_part(day, current_date)
        {% endif %}
    {% endif %}
)
select "clickup_id"
    , "status"
    , "color"
    , "type"
    , case "orderindex"
        when 'NaT' then null::float::int
        when 'None' then null::float::int
        when 'nan' then null::float::int
        when '' then null::float::int
        else "orderindex"::float::int end as orderindex
    , case "total_time_by_minute"
        when 'NaT' then null::float::int
        when 'None' then null::float::int
        when 'nan' then null::float::int
        when '' then null::float::int
        else "total_time_by_minute"::float::int end as total_time_by_minute
    , case total_time_since
        when 'NaT' then null::datetime
        when 'None' then null::datetime
        when 'nan' then null::datetime
        when '' then null::datetime
        else total_time_since::datetime end as total_time_since
    , py_timestamp
from cte_table
where rnk = 1
