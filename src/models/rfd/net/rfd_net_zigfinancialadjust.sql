{{
	config(
		materialized="table"
	)
}}

{% set source_schema = 'spectrum' %}
{% set source_table = 'lnd_net_abt_zigfinancialadjust' %}

with cte_table as (
    select
        obs
        , valor
        , paydate
        , dtmenvio::datetime as dtmenvio
        , event_id
        , competency
        , event_name
        , tnyservico
        , dtmregistro::datetime as dtmregistro
        , dtmreferencia::datetime as dtmreferencia
        , tnystatusenvio
        , zigfinancialadjust_id
        , zigfinancialadjust_category_id
        , _airbyte_ab_id
        , _airbyte_emitted_at
        , rank() over(partition by "_airbyte_emitted_at") as rnk
    from {{source(source_schema, source_table)}}
    where 1=1
        and partition_0::int = date_part(year, current_date)
        and partition_1::int = date_part(month, current_date)
        and partition_2::int = date_part(day, current_date)
)
select *
from cte_table
where rnk = 1
