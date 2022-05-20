{{
	config(
		materialized="incremental",
		unique_key="id",
        post_hook="delete from {{this}} where op = 'D'"
	)
}}

{%- set column_list = [
    'nsu',
    'brand',
    'type',
    'method',
    'amount',
    'orderId',
    'nsuLocal',
    'refunded',
    'cardLastDigits',
    'authorizationCode',
    'approvalCode',
    'authorizerNsu',
    'serialNumber',
    'resultDetails'
] -%}

with cte_table as (
select id
    , acquirer
    , "date"
    , placeid
    , eventid
    , userid
    , case hassucceded when 'true' then true else false end as hassucceded
    {% for col in column_list -%}
    , json_extract_path_text(acquirertransaction, '{{ col }}', true) as {{ col }}
    {% endfor -%}
    , dms_timestamp
    , coalesce(op, 'I') as op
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
    from {{source('spectrum','lnd_zig_acquirer_transactions')}}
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
select *
from cte_table
where rnk = 1