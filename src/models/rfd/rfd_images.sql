{{
	config(
		materialized="incremental",
		unique_key="sha256",
        post_hook="delete from {{this}} where op = 'D'"
	)
}}

with cte_table as (
    select *
        , row_number() over(partition by sha256 order by dms_timestamp desc) as rnk
    from {{source('spectrum','lnd_zig_images')}}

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
