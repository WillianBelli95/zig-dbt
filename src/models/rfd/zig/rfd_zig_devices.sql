{{
	config(
		materialized="incremental",
		unique_key="id",
        post_hook="delete from {{this}} where op = 'D'",
        tags=["hourly", "zigpay"]
	)
}}

{%- set source_schema = 'spectrum' -%}
{%- set source_table = 'lnd_zig_zig_devices' -%}

with cte_table as (
    select *
        , row_number() over(
            partition by id
            order by dms_timestamp desc
            {%- if is_column_present(source_schema, source_table, 'op') > 0 %}
                , case op
                    when 'D' then 1
                    when 'U' then 2
                    when 'I' then 3
                    else 4
                end asc
            {%- else %}
            {%- endif %}
        ) as rnk
    from {{ source(source_schema, source_table) }}
    where 1=1
    {{ incremental_partition_where() }}
)
select
    id
    , updatedAt
    , case isBlocked when 'true' then true else false end isBlocked
    , case isDeleted when 'true' then true else false end isDeleted
    , type
    , secretHash
    , keyCrypt
    , uid
    , userId
    , zigCode
    , case paid when 'true' then true else false end paid
    , employeeId
    , publicSecret
    , secrets
    , firstActivationEvent
    , customPlaceId
    , halfSecretHash
    , halfKeyCrypt
    , case hasCompletedSetup when 'true' then true else false end hasCompletedSetup
    , dms_timestamp
{%- if is_column_present(source_schema, source_table, 'op') > 0 %}
    , coalesce(op, 'I') as op
{%- else %}
	, 'I' as op
{%- endif %}
from cte_table
where rnk = 1
