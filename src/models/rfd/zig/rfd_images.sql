{{
	config(
		materialized="incremental",
		unique_key="sha256",
        post_hook="delete from {{this}} where op = 'D'",
        tags=["hourly", "zigpay"]
	)
}}

with cte_table as (
    select *
        , row_number() over(partition by sha256 order by dms_timestamp desc) as rnk
    from {{source('spectrum','lnd_zig_images')}}
    where 1=1
    {{ incremental_partition_where() }}
)
select sha256
    , "url"
    , height
    , width
{% if is_column_present('{{ this.schema }}','{{ this.table }}', 'op') > 0 %}
    , coalesce(op, 'I') as op
{% else %}
	, 'I' as op
{% endif %}
from cte_table
where rnk = 1
