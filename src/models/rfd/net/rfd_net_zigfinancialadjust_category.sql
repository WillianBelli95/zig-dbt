{{
	config(
		materialized="table",
        tags=['daily']
	)
}}

{% set source_schema = 'spectrum' %}
{% set source_table = 'lnd_py_zigfinancialadjust_category' %}

with cte_table as (
    select
        "description"
        , {{ normalize_null_values('zigfinancialadjust_category_id', 'int') }} as zigfinancialadjust_category_id
        , py_timestamp
        , rank() over(partition by "py_timestamp") as rnk
    from {{source(source_schema, source_table)}}
    where 1=1
        and partition_0::int = date_part(year, current_date)
        and partition_1::int = date_part(month, current_date)
        and partition_2::int = date_part(day, current_date)
)
select *
from cte_table
where rnk = 1
