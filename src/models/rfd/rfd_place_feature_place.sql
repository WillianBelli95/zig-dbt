{{
	config(
		materialized="incremental",
		unique_key="id"
	)
}}

with cte_table as (
    select id
        , placeid
        , featureid
        , py_timestamp::datetime as py_timestamp
        , row_number() over(partition by id order by py_timestamp desc) as rnk
    from {{source('spectrum','lnd_zig_place_feature_place')}}
    where 1=1
    {% if is_incremental() %}
        and id is not null
        and partition_0::int = date_part(year, current_date)
		and partition_1::int = date_part(month, current_date)
        {% if get_start_run_hour() == 0 %}
            and partition_2::int in ( date_part(day, current_date + interval '1 days'), date_part(day, current_date), date_part(day, current_date - interval '1 days') )
        {% else %}
            and partition_2::int in ( date_part(day, current_date + interval '1 days'), date_part(day, current_date) )
        {% endif %}
    {% endif %}

)
select *
{% if is_column_present('{{ this.schema }}','{{ this.table }}', 'op') > 0 %}
    , coalesce(op, 'I') as op
{% else %}
	, 'I' as op
{% endif %}
from cte_table
where rnk = 1
