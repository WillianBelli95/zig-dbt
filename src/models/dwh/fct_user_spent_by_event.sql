{{
    config(
        materialized='view'
    )
}}

with cte_places as (
	select *
	from {{ref('cte_organization_place_event')}}
)
, cte_payments as (
	select cte_places.eventid
		, cte_places.placeid
		, cte_places.organizationid
		, cte_places.beginat
		, rfd_buyer_payments.userid
		, sum(rfd_buyer_payments.value) as "value"
	from {{ref('rfd_buyer_payments')}}
	join cte_places using("eventid")
	where paymenttype != 'Bonus'
		and paymenttype != 'MinimumConsumption'
		and not isrefunded
	group by 1, 2, 3, 4, 5
union all
	select cte_places.eventid
		, cte_places.placeid
		, cte_places.organizationid
		, cte_places.beginat
		, rfd_consumption_obligations.userid
		, sum(rfd_consumption_obligation_payments."value") as value
	from {{ref('rfd_consumption_obligation_payments')}}
	join {{ref('rfd_consumption_obligations')}} on rfd_consumption_obligation_payments."obligationid" = rfd_consumption_obligations."id"
	join cte_places on rfd_consumption_obligations.eventid = cte_places.eventid
	where not rfd_consumption_obligations.isrefunded
		and not rfd_consumption_obligation_payments.isdeleted
	group by 1, 2, 3, 4, 5
)
, cte_ticket_medio as (
	select eventid
		, placeid
		, organizationid
		, beginat
		, userid
		, sum(value) as "value"
	from cte_payments
	group by 1, 2, 3, 4, 5
)
select * from cte_ticket_medio