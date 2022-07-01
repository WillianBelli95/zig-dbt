{{
    config(
        enabled=true,
        materialized='table',
        tags=["daily"]
    )
}}

select rfd_buyer_payments.userid
	, rfd_buyer_payments.eventid
	, rfd_buyer_payments.placeid
	, rfd_events.beginat - interval '3 hours' as beginat
	, max(rfd_events.beginat) - interval '3 hours' as recency
	, count(distinct rfd_buyer_payments.eventid) as frequency
	, sum(rfd_buyer_payments.value)::float / 100 as value
from {{ref('rfd_buyer_payments')}}
join {{ref('rfd_events')}} on rfd_events.id = rfd_buyer_payments.eventid
where rfd_events.beginat >= current_date - interval '1 year'
group by 1, 2, 3, 4