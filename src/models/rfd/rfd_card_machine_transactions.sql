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
    from {{source('spectrum','lnd_zig_card_machine_transactions')}}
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
    , updatedat
    , "date"
    , case isdeleted when 'true' then true else false end isdeleted
    , eventid
    , replace(split_part(acquirer, ',', 1), '(', '') as "acquirer_name"
    , replace(split_part(acquirer, ',', 2), ')', '') as "acquirer_internalid"
    , method
    , case isrefunded when 'true' then true else false end isrefunded
    , refundedvalue
    , userid
    , "value"
    , replace(split_part(usedfor, ',', 1), '(', '') as usedfor_type
    , replace(split_part(usedfor, ',', 2), ')', '') as usedfor_id
    , placeid
    , cardbrand
    , lastdigits
    , deviceid
    , case isclientec when 'true' then true else false end as isclientec
    , dms_timestamp
{% if is_column_present('{{ this.schema }}','{{ this.table }}', 'op') > 0 %}
    , coalesce(op, 'I') as op
{% else %}
	, 'I' as op
{% endif %}
from cte_table
where rnk = 1
