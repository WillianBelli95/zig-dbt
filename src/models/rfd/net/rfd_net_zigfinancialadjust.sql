{{
	config(
		materialized="table",
        tags=['daily']
	)
}}

{% set source_schema = 'spectrum' %}
{% set source_table = 'lnd_py_zigfinancialadjust' %}

with cte_table as (
    select
        obs
        , {{ normalize_null_values('valor', 'float') }} as valor
        , {{ normalize_null_values('paydate', 'datetime') }} as paydate
        , {{ normalize_null_values('dtmenvio', 'datetime') }} as dtmenvio
        , {{ normalize_null_values('event_id', 'int') }} as event_id
        , {{ normalize_null_values('competency', 'datetime') }} as competency
        , event_name
        , {{ normalize_null_values('tnyservico', 'int') }} as tnyservico
        , {{ normalize_null_values('dtmregistro', 'datetime') }} as dtmregistro
        , {{ normalize_null_values('dtmreferencia', 'datetime') }} as dtmreferencia
        , {{ normalize_null_values('tnystatusenvio', 'int') }} as tnystatusenvio
        , {{ normalize_null_values('zigfinancialadjust_id', 'int') }} as zigfinancialadjust_id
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
