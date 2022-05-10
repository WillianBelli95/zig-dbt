{{
	config(
		materialized="incremental",
		unique_key="id",
        post_hook="delete from {{this}} where op = 'D'"
	)
}}

with cte_table as (
select id
    , acquirer
    , "date"
    , placeid
    , eventid
    , userid
    , case hassucceded when 'true' then true else false end as hassucceded
    , case json_extract_path_text(acquirertransaction, 'nsu')
        when '' then null
        else json_extract_path_text(acquirertransaction, 'nsu')
    end as nsu
    , case json_extract_path_text(acquirertransaction, 'brand')
        when '' then null
        else json_extract_path_text(acquirertransaction, 'brand')
    end as brand
    , case json_extract_path_text(acquirertransaction, 'type')
        when '' then null
        else json_extract_path_text(acquirertransaction, 'type')
    end as "type"
    , case json_extract_path_text(acquirertransaction, 'method')
        when '' then null
        else json_extract_path_text(acquirertransaction, 'method')
    end as "method"
    , case json_extract_path_text(acquirertransaction, 'amount')
        when '' then null
        else json_extract_path_text(acquirertransaction, 'amount')::float / 100::float
    end as amount
    , case json_extract_path_text(acquirertransaction, 'orderId')
        when '' then null
        else json_extract_path_text(acquirertransaction, 'orderId')
    end as orderid
    , case json_extract_path_text(acquirertransaction, 'nsuLocal')
        when '' then null
        else json_extract_path_text(acquirertransaction, 'nsuLocal')
    end as nsu_local
    , case json_extract_path_text(acquirertransaction, 'refunded')
        when 'true' then true
        else false
    end as refunded
    , case json_extract_path_text(acquirertransaction, 'cardLastDigits')
        when '' then null
        else json_extract_path_text(acquirertransaction, 'cardLastDigits')
    end as card_last_digits
    , case json_extract_path_text(acquirertransaction, 'authorizationCode')
        when '' then null
        else json_extract_path_text(acquirertransaction, 'authorizationCode')
    end as authorization_code
    , case json_extract_path_text(acquirertransaction, 'approvalCode')
        when '' then null
        else json_extract_path_text(acquirertransaction, 'approvalCode')
    end as approval_code
    , case json_extract_path_text(acquirertransaction, 'authorizerNsu')
        when '' then null
        else json_extract_path_text(acquirertransaction, 'authorizerNsu')
    end as authorizer_nsu
    , dms_timestamp
    , coalesce(op, 'I') as op
    , row_number() over(partition by id order by dms_timestamp desc) as rnk
    from {{source('spectrum','lnd_zig_acquirer_transactions')}}
    where 1=1
    {% if is_incremental() %}
        and partition_0::int = date_part(year, current_date)
        and partition_1::int = date_part(month, current_date)
        {% if get_start_run_hour() == 0 %}
            and partition_2::int in (date_part(day, current_date), date_part(day, current_date - interval '1 days') )
        {% else %}
            and partition_2::int = date_part(day, current_date)
        {% endif %}
    {% endif %}
)
select *
from cte_table
where rnk = 1