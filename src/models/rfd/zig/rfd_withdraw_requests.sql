{{
	config(
		materialized="incremental",
		unique_key="id",
        post_hook="delete from {{ this }} where op = 'D'",
        tags=["hourly", "zigpay"]
	)
}}

{%- set source_schema = 'spectrum' -%}
{%- set source_table = 'lnd_zig_withdraw_requests' -%}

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
    {{ incremental_partition_where() }}
)
select id
    , createdat
    , createdby
    , case isdeleted when 'true' then true else false end as isdeleted
    , "type"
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
    , withdrawValue as "value"
    , anticipationValue
    , bankAccountId
    , attachments
    , bankPaymentSlipInfo
    , employeeId
	, dms_timestamp
{%- if is_column_present(source_schema, source_table, 'op') > 0 %}
    , coalesce(op, 'I') as op
{%- else %}
	, 'I' as op
{%- endif %}
from cte_table
where rnk = 1
