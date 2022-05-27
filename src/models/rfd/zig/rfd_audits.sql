{{
	config(
		materialized="incremental",
		unique_key="id",
        post_hook="delete from {{this}} where op = 'D'"
	)
}}

with cte_table as (
    select *
        , row_number() over(partition by id order by py_timestamp desc) as rnk
    from {{source('spectrum','lnd_zig_audits')}}
    where 1=1
    {% if is_incremental() %}
        {% if get_start_run_hour() == 0 %}
        and (
            and partition_0::int = date_part(year, current_date)
            and partition_1::int = date_part(month, current_date)
            and partition_2::int = date_part(day, current_date)
        ) or (
            and partition_0::int = date_part(year, current_date - interval '1 days')
            and partition_1::int = date_part(month, current_date - interval '1 days')
            and partition_2::int = date_part(day, current_date - interval '1 days')
        ) or (
            and partition_0::int = date_part(year, current_date + interval '1 days')
            and partition_1::int = date_part(month, current_date + interval '1 days')
            and partition_2::int = date_part(day, current_date + interval '1 days')
        )
        {% else %}
            and partition_0::int = date_part(year, current_date)
            and partition_1::int = date_part(month, current_date)
            and partition_2::int = date_part(day, current_date)
        {% endif %}
    {% endif %}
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
