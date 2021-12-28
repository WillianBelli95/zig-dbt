{{
	config(
		materialized="incremental",
		unique_key="id",
        post_hook="delete from {{this}} where op = 'D'"
	)
}}

{% set table_id = "md5(userid || placeid || eventid || date_trunc('sec', firstinteraction)::text)" %}

with cte_table as (
    select *
        , {{ table_id }} as id
        , row_number() over(partition by {{ table_id }} order by dms_timestamp desc) as rnk
    from {{source('spectrum','lnd_zig_checkins')}}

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
select {{ table_id }} as id
    , userid
    , placeid
    , eventid
    , firstinteraction
    , firstinteractionby
    , lastinteraction
    , lastinteractionby
    , checkouttime
    , checkoutby
    , dms_timestamp
{% if is_column_present('{{ this.schema }}','{{ this.table }}', 'op') > 0 %}
    , coalesce(op, 'I') as op
{% else %}
	, 'I' as op
{% endif %}
from cte_table
where rnk = 1
