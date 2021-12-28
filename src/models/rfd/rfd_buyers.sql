{{
	config(
        enabled=true,
		materialized="incremental",
		unique_key="id"
	)
}}

{% set table_id = "md5(zigid || transactionid || userid || eventid)" %}

with cte_partitions as (
    select max((partition_0 + '-' + partition_1 + '-' + partition_2)::date) as max_partition
    from {{source('spectrum','lnd_zig_buyers')}}
    {% if is_incremental() %}
    where 1=1
        and (partition_0 + '-' + partition_1 + '-' + partition_2)::date > (select max(_airbyte_emitted_at) from {{ this }})
    {% endif %}
)
, cte_table as (
    select zigid
        , userid
        , eventid
        , transactionid
        , {{ table_id }} as id
        , _airbyte_emitted_at
        , row_number() over(partition by id order by _airbyte_emitted_at desc) as rnk
    from {{source('spectrum','lnd_zig_buyers')}}
    where 1=1
        and (partition_0 + '-' + partition_1 + '-' + partition_2)::date = any (select max_partition from cte_partitions)
)
select zigid
    , userid
    , eventid
    , transactionid
    , {{ table_id }} as id
    , _airbyte_emitted_at
{% if is_column_present('{{ this.schema }}','{{ this.table }}', 'op') > 0 %}
    , coalesce(op, 'I') as op
{% else %}
	, 'I' as op
{% endif %}
from cte_table
where rnk = 1
