{{
	config(
		materialized="incremental",
		unique_key="dbt_id"
	)
}}

{%- set dbt_id = "md5(userid || eventid || source || type || case paidbyapp then true then 'true' else 'false' end )" -%}

select {{ dbt_id }} as dbt_id
    , rfd_buyer_payments.userid
	, rfd_buyer_payments.placeid
	, rfd_buyer_payments.eventid
	, (rfd_events.beginat - interval '3 hours')::date as beginat
	, rfd_transactions."source"
	, rfd_buyer_payments."type"
	, rfd_buyer_payments.paidbyapp
	, rfd_buyer_payments.dms_timestamp::datetime as dms_timestamp
	, sum(rfd_buyer_payments.value)::float / 100 as total_value
from {{ ref('rfd_buyer_payments') }}
join {{ ref('rfd_transactions') }} on rfd_transactions.id = rfd_buyer_payments.transactionid
join {{ ref('rfd_events') }} on rfd_buyer_payments.eventid = rfd_events.id
where rfd_buyer_payments.paid
	and not rfd_buyer_payments.isrefunded 
	{%- if is_incremental() %}
	and dms_timestamp::datetime > (select max(dms_timestamp) from {{ this }}) 
	{%- endif %}
group by 1,2,3,4,5,6,7