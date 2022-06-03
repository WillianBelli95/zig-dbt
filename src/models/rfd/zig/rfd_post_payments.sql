{{
	config(
		materialized="incremental",
		unique_key="id",
        post_hook="delete from {{this}} where op = 'D'"
	)
}}

{%- set source_schema = 'spectrum' -%}
{%- set source_table = 'lnd_zig_post_payments' -%}

with cte_table as (
    select *
        , row_number() over(
            partition by id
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
    {% if is_incremental() %}
        {% if get_start_run_hour() == 0 %}
        and (
            partition_0::int = date_part(year, current_date)
            and partition_1::int = date_part(month, current_date)
            and partition_2::int = date_part(day, current_date)
        ) or (
            partition_0::int = date_part(year, current_date - interval '1 days')
            and partition_1::int = date_part(month, current_date - interval '1 days')
            and partition_2::int = date_part(day, current_date - interval '1 days')
        ) or (
            partition_0::int = date_part(year, current_date + interval '1 days')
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
	, "date"
	, createdby
	, case isdeleted when 'true' then true else false end as isdeleted
	, employeeid
	, placeid
	, eventid
	, "type"
	, case
        when replace(replace(replace(split_part(payments, ',', 1), '{', ''), '"', ''), '(', '') = '' then null
        else replace(replace(replace(split_part(payments, ',', 1), '{', ''), '"', ''), '(', '') 
    end as payments_method
	, case
        when replace(replace(replace(split_part(payments, ',', 2), '}', ''), '"', ''), ')', '') = '' then null
        else replace(replace(replace(split_part(payments, ',', 2), '}', ''), '"', ''), ')', '')::float
    end as payments_value
	, payers
	, offlineid
	, innovaroid
	, case iswaitingforofflinepayment when 'true' then true else false end as iswaitingforofflinepayment
	, case isprocessing when 'true' then true else false end as isprocessing
	, groupid
	, reason
    , dms_timestamp
{% if is_column_present(source_schema, source_table, 'op') > 0 %}
    , coalesce(op, 'I') as op
{% else %}
	, 'I' as op
{% endif %}
from cte_table
where rnk = 1
