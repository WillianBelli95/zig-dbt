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
        , valor::float as valor
        , paydate::datetime as paydate
        , dtmenvio::datetime as dtmenvio
        , event_id::int as event_id
        , competency::datetime as competency
        , event_name
        , tnyservico::float::int as tnyservico
        , {{ normalizae_null_values('dtmregistro', 'datetime') }} as dtmregistro
        , dtmreferencia::datetime as dtmreferencia
        , tnystatusenvio::int as tnystatusenvio
        , zigfinancialadjust_id::int as zigfinancialadjust_id
        , zigfinancialadjust_category_id::int as zigfinancialadjust_category_id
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
