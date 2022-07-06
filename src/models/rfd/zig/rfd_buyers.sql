{{
	config(
        enabled=true,
		materialized="incremental"
	)
}}

{% set table_id = "md5(zigid || transactionid || userid || eventid)" %}

with cte_table as (
    select zigid
        , userid
        , eventid
        , transactionid
        , {{ table_id }} as id
        , _airbyte_emitted_at
        , row_number() over(partition by {{ table_id }} order by _airbyte_emitted_at desc) as rnk
    from {{source('spectrum','lnd_zig_buyers')}}
    where 1=1
    {% if is_incremental() %}
        and partition_0::int = date_part(year, current_date)
        and partition_1::int = date_part(month, current_date)
        and partition_2::int = date_part(day, current_date)
    {% endif %}
)
select zigid
    , userid
    , eventid
    , transactionid
    , id
    , _airbyte_emitted_at
{% if is_column_present('{{ this.schema }}','{{ this.table }}', 'op') > 0 %}
    , coalesce(op, 'I') as op
{% else %}
	, 'I' as op
{% endif %}
from cte_table
where rnk = 1
