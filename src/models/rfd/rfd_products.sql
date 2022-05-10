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
    from {{source('spectrum','lnd_zig_products')}}

    {% if is_incremental() %}
    where 1=1
        and partition_0::int = date_part(year, current_date)
		and partition_1::int = date_part(month, current_date)
        {% if get_start_run_hour() == 0 %}
            and partition_2::int in (date_part(day, current_date), date_part(day, current_date - interval '1 days') )
        {% else %}
            and partition_2::int = date_part(day, current_date)
        {% endif %}
    {% endif %}

)
select id
    , case isdeleted when 'true' then true else false end as isdeleted
    , createdat
    , updatedat
    , createdby
    , "name"
    , imageid
    , "type"
    , minimumconsumptionvalue
    , case hasalcohol when 'true' then true else false end as hasalcohol
    , innovaroid
    , organizationid
    , categoryid
    , fiscalcode
    , kindid
    , fiscalncm
    , "description"
    , consumptionobligation
    , basicstorageunit
    , dms_timestamp
{% if is_column_present('{{ this.schema }}','{{ this.table }}', 'op') > 0 %}
    , coalesce(op, 'I') as op
{% else %}
	, 'I' as op
{% endif %}
from cte_table
where rnk = 1
