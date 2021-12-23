{{
	config(
        enabled=false,
		materialized="incremental",
		unique_key="id",
        post_hook="delete from {{this}} where op = 'D'"
	)
}}

{% set table_id = "md5(zigid || transactionid || userid || eventid)" %}

with cte_table as (
    select , zigid
        , userid
        , eventid
        , transactionid
        , {{ table_id }} as id
        , _airbyte_emitted_at
        , row_number() over(partition by id order by _airbyte_emitted_at desc) as rnk
    from {{source('spectrum','lnd_zig_buyers')}}

    {% if is_incremental() %}
    where 1=1
        and partition_0::int = date_part(year, getdate())
		and partition_1::int = date_part(month, getdate())
        {% if get_start_run_hour() == 0 %}
            and partition_2::int in (date_part(day, getdate()), date_part(day, getdate() - interval '2 days') )
        {% else %}
            and partition_2::int = date_part(day, getdate())
        {% endif %}
    {% endif %}

)
select *
{% if is_column_present('{{ this.schema }}','{{ this.table }}', 'op') > 0 %}
    , coalesce(op, 'I') as op
{% else %}
	, 'I' as op
{% endif %}
from cte_table
where rnk = 1
