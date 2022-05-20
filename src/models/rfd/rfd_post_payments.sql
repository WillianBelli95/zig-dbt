{{
	config(
		materialized="incremental",
		unique_key="id",
        post_hook="delete from {{this}} where op = 'D'"
	)
}}

with cte_table as (
    select *
        , row_number() over(
            partition by id
            order by
                dms_timestamp desc
            {% if is_column_present('{{ this.schema }}','{{ this.table }}', 'op') > 0 -%}
                , case op when 'D' then 1 when 'U' then 2 when 'I' then 3 end asc
            {% else %}
                , 1
            {% endif -%}
        ) as rnk
    from {{source('spectrum','lnd_zig_post_payments')}}
    where 1=1
    {% if is_incremental() %}
        {% if get_start_run_hour() == 0 %}
        and ((
            and partition_0::int = date_part(year, current_date)
            and partition_1::int = date_part(month, current_date)
            and partition_2::int = date_part(day, current_date)
        ) or (
            and partition_0::int = date_part(year, current_date - interval '1 days')
            and partition_1::int = date_part(month, current_date - interval '1 days')
            and partition_2::int = date_part(day, current_date - interval '1 days')
        ))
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
	, REGEXP_SUBSTR(split_part(payments, ',', 1), '[A-z0-9.:-]+') as payments_method
	, cast(REGEXP_SUBSTR(split_part(payments, ',', 2), '[A-z0-9.:-]+') || '0' as float) as payments_value
	, payers
	, offlineid
	, innovaroid
	, case iswaitingforofflinepayment when 'true' then true else false end as iswaitingforofflinepayment
	, case isprocessing when 'true' then true else false end as isprocessing
	, groupid
	, reason
    , dms_timestamp
{% if is_column_present('{{ this.schema }}','{{ this.table }}', 'op') > 0 %}
    , coalesce(op, 'I') as op
{% else %}
	, 'I' as op
{% endif %}
from cte_table
where rnk = 1
