{{
	config(
		materialized="incremental",
		unique_key="id",
        post_hook="delete from {{this}} where op = 'D'"
	)
}}

with cte_table as (
    select *
        , row_number() over(partition by id order by dms_timestamp desc) as rnk
    from {{source('spectrum','lnd_zig_events')}}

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
select "id"
	, "createdat"
	, "updatedat"
	, "createdby"
	, case "isdeleted" when 'true' then true else false end as "isdeleted"
	, "name"
	, "placeid"
	--, "imageid"
	, "status"
	, "beginat"
	, "endat"
	, "transactionscount"
	, "financialclosing" as "financialclosingid"
	--, "config"
	, "offlinekey"
	, "description"
	--, "cover"
	--, "location"
	, case "isclosing" when 'true' then true else false end as "isclosing"
    , dms_timestamp
{% if is_column_present('{{ this.schema }}','{{ this.table }}', 'op') > 0 %}
    , coalesce(op, 'I') as op
{% else %}
	, 'I' as op
{% endif %}
from cte_table
where rnk = 1
