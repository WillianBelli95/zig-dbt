{{
	config(
		materialized="incremental",
		unique_key="acquirertransactionid",
        post_hook="delete from {{ this }} where op = 'D'"
	)
}}

{%- set source_schema = 'spectrum' -%}
{%- set source_table = 'lnd_zig_acquirer_transactions' -%}

with cte_table as (
select *
    , row_number() over(
        partition by id
        order by
            dms_timestamp desc
        {%- if is_column_present(source_schema, source_table, 'op') > 0 %}
            , case op when 'D' then 1 when 'U' then 2 when 'I' then 3 end asc
        {%- else %}
            , 1
        {%- endif %}
    ) as rnk
    from {{source(source_schema, source_table)}}
    where 1=1
        and acquirer = 'getnet-online'
    {%- if is_incremental() %}
        {%- if get_start_run_hour() == 0 %}
        and ((
            and partition_0::int = date_part(year, current_date)
            and partition_1::int = date_part(month, current_date)
            and partition_2::int = date_part(day, current_date)
        ) or (
            and partition_0::int = date_part(year, current_date - interval '1 days')
            and partition_1::int = date_part(month, current_date - interval '1 days')
            and partition_2::int = date_part(day, current_date - interval '1 days')
        ))
        {%- else %}
            and partition_0::int = date_part(year, current_date)
            and partition_1::int = date_part(month, current_date)
            and partition_2::int = date_part(day, current_date)
        {%- endif %}
    {%- endif %}
)
select id as acquirertransactionid
	, {{ normalize_null_values("json_extract_path_text(acquirertransaction, 'order_id', true)", '') }} as order_id
	, {{ normalize_null_values("json_extract_path_text(acquirertransaction, 'payment_id', true)", '') }} as payment_id
	, {{ normalize_null_values("json_extract_path_text(acquirertransaction, 'currency', true)", '') }} as currency
	, {{ normalize_null_values("json_extract_path_text(acquirertransaction, 'amount', true)", 'float') }}/100 as amount
	, {{ normalize_null_values("json_extract_path_text(acquirertransaction, 'credit', 'acquirer_transaction_id', true)", '') }} as nsu
	, {{ normalize_null_values("json_extract_path_text(acquirertransaction, 'credit', 'brand', true)", '') }} as brand
	, {{ normalize_null_values("json_extract_path_text(acquirertransaction, 'status', true)", '') }} as "status"
	, case json_extract_path_text(acquirertransaction, 'status', true)
		when 'CONFIRMED' then json_extract_path_text(acquirertransaction, 'credit', 'reason_message', true)
		when 'APPROVED' then json_extract_path_text(acquirertransaction, 'credit', 'reason_message', true)
		when 'CANCELED' then json_extract_path_text(acquirertransaction, 'credit_cancel', 'message', true)
		else null
	end as "message"
    , dms_timestamp
from cte_table
where rnk = 1