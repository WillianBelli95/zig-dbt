{{
	config(
		materialized="incremental",
		unique_key="id",
        post_hook="delete from {{this}} where op = 'D'",
        tags=["hourly", "zigpay"]
	)
}}

{%- set source_schema = 'spectrum' -%}
{%- set source_table = 'lnd_zig_transaction_products' -%}

with cte_table as (
    select *
        , row_number() over(
            partition by id
            order by
                dms_timestamp desc
            {%- if is_column_present(source_schema, source_table, 'op') > 0 %}
                , case op
                    when 'D' then 1
                    when 'U' then 2
                    when 'I' then 3
                    else 4
                end asc
            {%- else %}
            {%- endif %}
        ) as rnk
    from {{source(source_schema, source_table)}}
    where 1=1
    {{ incremental_partition_where() }}
)
select transactionid 
	, productid 
	, "count" 
	, "value"
	, obs
	, barid 
	, deliveredby 
	, deliveredat 
	, eventid 
	, promotionid 
	, discountvalue
	, placeid
	, "date" 
	, transactiontype 
	, case removedfromdelivery when 'true' then true else false end as removedfromdelivery
	, id
	, invoiceid
	, case isrefunded when 'true' then true else false end as isrefunded
--	, proportionalvalue 
	, case iscombo when 'true' then true else false end as iscombo
	, "source"
    , dms_timestamp
{% if is_column_present(source_schema, source_table, 'op') > 0 %}
    , coalesce(op, 'I') as op
{% else %}
	, 'I' as op
{% endif %}
from cte_table
where rnk = 1
