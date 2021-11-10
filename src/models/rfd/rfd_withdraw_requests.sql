{{
	config(
		materialized="incremental",
		unique_key="id",
        post_hook="delete from {{this}} where op = 'D'"
	)
}}

with cte_table as (
    select *
        , row_number() over(partition by id order by dms_timestamp desc) as rnk
    from {{source('spectrum','lnd_zig_withdraw_requests')}}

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
    , createdat
    , createdby
    , case isdeleted when 'true' then true else false end as isdeleted
    , "type"
    , "value"
    , requestdate
    , paymentdate
    , "status"
    , anticipationfee
    , paymentmethod
    , organizationid
    , placeid
    , obs
    , updatedat
    , clientobservation
    , json_extract_path_text(bankaccount, 'bank', true) as bank_number
    , json_extract_path_text(bankaccount, 'agency', true) as bank_agency
    , json_extract_path_text(bankaccount, 'account', true) as bank_account
    , json_extract_path_text(bankaccount, 'cpfOrCnpj', true) as bank_document
    , proratafee
	, dms_timestamp
{% if is_column_present('spectrum','lnd_zig_financial_adjusts', 'op') > 0 %}
    , coalesce(op, 'I') as op
{% else %}
	, 'I' as op
{% endif %}
from cte_table
where rnk = 1
