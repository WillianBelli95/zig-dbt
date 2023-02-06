{{
	config(
		materialized="incremental",
		unique_key="id",
        post_hook="delete from {{this}} where op = 'D'",
        tags=["hourly", "zigpay"]
	)
}}

with cte_table as (
    select *
        , row_number() over(partition by id order by py_timestamp desc) as rnk
    from {{source('spectrum','lnd_zig_audits')}}
    where 1=1
    {{ incremental_partition_where() }}
)
select id
    , createdat
    , createdby
    , isdeleted
    , case employeeid
        when '' then null
        when 'nan' then null
        when 'NaT' then null
        when 'None' then null
        else employeeid end as employeeid
    , case placeid
        when '' then null
        when 'nan' then null
        when 'NaT' then null
        when 'None' then null
        else placeid end as placeid
    , "date"
    , functionname
    , "type"
    --, params
    , obs
    , organizationid
    , case adminid
        when '' then null
        when 'nan' then null
        when 'NaT' then null
        when 'None' then null
        else adminid end as adminid
	, py_timestamp
{% if is_column_present('{{ this.schema }}','{{ this.table }}', 'op') > 0 %}
    , coalesce(op, 'I') as op
{% else %}
	, 'I' as op
{% endif %}
from cte_table
where rnk = 1
