{{
	config(
		materialized="incremental",
		unique_key="id",
        post_hook="delete from {{this}} where op = 'D'",
        tags=["hourly", "zigpay"]
	)
}}

{%- set table_id = "md5(userid || eventid)" -%}
{%- set source_schema = 'spectrum' -%}
{%- set source_table = 'lnd_zig_checkins' -%}

with cte_table as (
    select *
        , {{ table_id }} as id
        , row_number() over(partition by {{ table_id }} order by dms_timestamp desc) as rnk
    from {{source(source_schema, source_table)}}
    where 1=1
    {{ incremental_partition_where() }}
)
select id
    , userid
    , placeid
    , eventid
    , firstinteraction
    , firstinteractionby
    , lastinteraction
    , lastinteractionby
    , checkouttime
    , checkoutby
    , dms_timestamp
{%- if is_column_present(source_schema, source_table, 'op') > 0 %}
    , coalesce(op, 'I') as op
{%- else %}
	, 'I' as op
{%- endif %}
from cte_table
where rnk = 1
