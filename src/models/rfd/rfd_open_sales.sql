{{
	config(
		materialized="incremental",
		unique_key="id"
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
    from {{source('spectrum','lnd_zig_open_sales')}}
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
    , case isdeleted when 'true' then true else false end as isdeleted
    , createdat
    , updatedat
    , createdby
    , employeeid
    , eventid
    , placeid
    , "date"
    , method
    , acquirertransactionid
    , pixchargeid
    , "value"
    , case isrefunded when 'true' then true else false end as isrefunded
    , refundedat
    , refundedby
    , refundedreason
    , dms_timestamp
{% if is_column_present('{{ this.schema }}','{{ this.table }}', 'op') > 0 %}
    , coalesce(op, 'I') as op
{% else %}
	, 'I' as op
{% endif %}
from cte_table
where rnk = 1
