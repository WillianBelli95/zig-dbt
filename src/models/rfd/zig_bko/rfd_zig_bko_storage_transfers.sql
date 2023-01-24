{{
	config(
		materialized="incremental",
		unique_key="id",
        post_hook="delete from {{this}} where op = 'D'"
	)
}}

{%- set source_schema = 'spectrum' -%}
{%- set source_table = 'lnd_zig_bko_storage_transfers' -%}

with cte_table as (
    select *
        , row_number() over(
            partition by md5(productId || storageId)
            order by
                dms_timestamp desc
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
    from {{source(source_schema, source_table)}}
    where 1=1
    {{ incremental_partition_where() }}
)
select
    id
    , createdAt
    , createdBy
    , case isDeleted when 'true' then true else false end as isDeleted
    , updatedAt
    , updatedBy
    , date
    , type
    , count
    , productId
    , inputedBy
    , storageId
    , unitCostValue
    , obs
    , referenceCode
	, dms_timestamp
{%- if is_column_present(source_schema, source_table, 'op') > 0 %}
    , coalesce(op, 'I') as op
{%- else %}
	, 'I' as op
{%- endif %}
from cte_table
where rnk = 1
