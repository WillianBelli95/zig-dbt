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
        where _airbyte_emitted_at > (select max(_airbyte_emitted_at) from {{ this }}) 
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
