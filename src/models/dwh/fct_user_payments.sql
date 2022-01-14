with cte_places as (
	select *
	from {{ref('cte_organization_place_event')}}
)
select bpa.userid
	, cte_places.eventid
	, cte_places.placeid
	, cte_places.organizationid
	, cte_places.beginat
	, transactiontype
	, case
		when bpa.paidbyapp = true then 'App'
		when cau.id is not null then 'App'
		else coalesce(rec.paymentmethod, ppa.payments_method, 'Outros') end as paymentmethod
	, case
		when transactiontype = 'Tip' or isrelativetotip then true
		else false end as isrelativetotip
	, sum(case bpa.paid when true then bpa.value::float/100::float else 0 end) as "paid_value"
	, sum(case bpa.paid when false then bpa.value::float/100::float else 0 end) as "not_paid_value"
from cte_places
join {{ref('rfd_buyer_payments')}} bpa on bpa.eventid = cte_places.eventid
left join {{ref('rfd_recharges')}} rec on bpa.srcid = rec.id
left join {{ref('rfd_post_payments')}} ppa on bpa.srcid = ppa.id
left join {{ref('rfd_credit_authorizations')}} cau on bpa.srcid = cau.id
where not bpa.isrefunded
group by 1, 2, 3, 4, 5, 6, 7, 8

