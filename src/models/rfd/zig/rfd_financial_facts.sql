{{
	config(
		materialized="incremental",
		unique_key="id",
        post_hook="delete from {{this}} where op = 'D'",
        tags=["hourly", "zigpay"]
	)
}}

{%- set source_schema = 'spectrum' -%}
{%- set source_table = 'lnd_zig_financial_facts' -%}

with cte_table as (
    select *
        , row_number() over(partition by id order by dms_timestamp desc) as rnk
    from {{source(source_schema, source_table)}}
    where 1=1
    {{ incremental_partition_where() }}
)
select id
    , createdAt
    , createdBy
    , case isDeleted when 'true'then true else false end as isDeleted
    , referenceDate
    , payDate
    , typeId
    , "type"
    , "value"
    , srcId
    , srcTable
    , placeId
    , eventId
    , obs
    , dms_timestamp
{%- if is_column_present(source_schema, source_table, 'op') > 0 %}
    , coalesce(op, 'I') as op
{%- else %}
	, 'I' as op
{%- endif %}
from cte_table
where rnk = 1
