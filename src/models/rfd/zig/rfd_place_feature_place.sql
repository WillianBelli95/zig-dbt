{{
	config(
		materialized="incremental",
		unique_key="id",
        tags=["hourly", "zigpay"]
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
    {{ incremental_partition_where() }}
)
select *
{% if is_column_present('{{ this.schema }}','{{ this.table }}', 'op') > 0 %}
    , coalesce(op, 'I') as op
{% else %}
	, 'I' as op
{% endif %}
from cte_table
where rnk = 1
