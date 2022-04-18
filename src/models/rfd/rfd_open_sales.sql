{{
	config(
		materialized="incremental",
		unique_key="id"
	)
}}

with cte_table as (
    select *
        , row_number() over(partition by id order by dms_timestamp desc) as rnk
    from {{source('spectrum','lnd_zig_open_sales')}}

    {% if is_incremental() %}
    where 1=1
        and partition_0::int = date_part(year, getdate())
		and partition_1::int = date_part(month, getdate())
        {% if get_start_run_hour() == 0 %}
            and partition_2::int in (date_part(day, getdate()), date_part(day, getdate() - interval '1 days') )
        {% else %}
            and partition_2::int = date_part(day, getdate())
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
