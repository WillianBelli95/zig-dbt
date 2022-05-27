{{
	config(
		materialized="incremental",
		unique_key="id"
	)
}}

{% set table_id = "md5(invoiceErrorId || productId || transactionId)" %}

with cte_table as (
    select {{ table_id }} as id
        , invoiceErrorId
        , productId
        , transactionId
        , createdat
        , coalesce(py_timestamp::datetime, '1900-01-01'::date) as py_timestamp
        , row_number() over(partition by {{ table_id }} order by coalesce(py_timestamp::datetime, '1900-01-01'::datetime) desc) as rnk
    from {{source('spectrum','lnd_zig_invoice_error_transaction_products')}}
    where 1=1
    {% if is_incremental() %}
        {% if get_start_run_hour() == 0 %}
        and (
            and partition_0::int = date_part(year, current_date)
            and partition_1::int = date_part(month, current_date)
            and partition_2::int = date_part(day, current_date)
        ) or (
            and partition_0::int = date_part(year, current_date - interval '1 days')
            and partition_1::int = date_part(month, current_date - interval '1 days')
            and partition_2::int = date_part(day, current_date - interval '1 days')
        ) or (
            and partition_0::int = date_part(year, current_date + interval '1 days')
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
    , invoiceerrorid
    , productid
    , transactionid
    , createdat
    , py_timestamp
{% if is_column_present('{{ this.schema }}','{{ this.table }}', 'op') > 0 %}
    , coalesce(op, 'I') as op
{% else %}
	, 'I' as op
{% endif %}
from cte_table
where rnk = 1
