{{
	config(
		materialized="incremental",
		unique_key="dbt_id",
		tags=["daily"]
	)
}}

{%- set dbt_id = "md5(
	rfd_buyer_payments.userid ||
	rfd_buyer_payments.eventid ||
	rfd_buyer_payments.transactiontype ||
	rfd_transactions.source ||
	rfd_buyer_payments.type ||
	case paidbyapp when true then 'true' else 'false' end
)" -%}

with cte_places as (
	select rfd_places.id as placeid
	from {{ ref('rfd_organizations') }}
	join {{ ref('rfd_places') }} on rfd_organizations.id = rfd_places.organizationid
	where not rfd_organizations.istest
		and not rfd_organizations.isdeleted
		and not rfd_places.isdeleted
		and rfd_organizations.id <> 'df73bf55-50cf-48fe-8665-c2fc29acd810' --mercadinhos zig
)
select {{ dbt_id }} as dbt_id
    , rfd_buyer_payments.userid
	, rfd_buyer_payments.placeid
	, rfd_buyer_payments.eventid
	, (rfd_events.beginat - interval '3 hours')::date as beginat
	, rfd_buyer_payments."transactiontype" as transaction_type
	, rfd_transactions."source" as transaction_source
	, rfd_buyer_payments."type" as payment_type
	, rfd_buyer_payments.paidbyapp
	, case rfd_place_configs.ishouse when true then 'Casa' else 'Evento' end as place_type
	, rfd_buyer_payments.dms_timestamp::datetime as dms_timestamp
	, sum(rfd_buyer_payments.value)::float / 100 as total_value
from {{ ref('rfd_buyer_payments') }}
join cte_places on cte_places.placeid = rfd_buyer_payments.placeid
join {{ ref('rfd_transactions') }} on rfd_transactions.id = rfd_buyer_payments.transactionid
join {{ ref('rfd_events') }} on rfd_buyer_payments.eventid = rfd_events.id
join {{ ref('rfd_place_configs') }} on rfd_buyer_payments.placeid = rfd_place_configs.placeid
where rfd_buyer_payments.paid
	and not rfd_buyer_payments.isrefunded 
	{%- if is_incremental() %}
	and rfd_buyer_payments.dms_timestamp::datetime > (select max(dms_timestamp) from {{ this }}) 
	{%- endif %}
group by 1,2,3,4,5,6,7,8,9,10,11