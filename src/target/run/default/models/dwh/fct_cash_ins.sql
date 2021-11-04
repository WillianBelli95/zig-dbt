

  create view "lakehouse_prd"."dwh"."fct_cash_ins__dbt_tmp" as (
    

with  __dbt__cte__cte_organization_place_event as (


select rfd_events.id as eventid
    , rfd_places.id as placeid
    , organizationid
    , rfd_place_configs.ishouse
    , (rfd_events.beginat - interval '3 hours')::date as beginat
from rfd.rfd_places
join rfd.rfd_place_configs on rfd_places.id = rfd_place_configs.placeid
join rfd.rfd_events on rfd_places.id = rfd_events.placeid
where not rfd_places.isdeleted
),cte_places as (
	select *
	from __dbt__cte__cte_organization_place_event
)
, cte_recharges as (
	select rfd_recharges.id
		, rfd_recharges.userid
		, rfd_recharges.offlineid
		, rfd_recharges.createdat - interval '3 hours' as createdat
		, cte_places.beginat
		, cte_places.eventid
		, cte_places.placeid
		, cte_places.organizationid
		, rfd_recharges.paymentmethod
		, rfd_recharges."type"
		, (case when isexpired then totalvalue when isrefunded then usedvalue else totalvalue end)::float / 100::float as "value"
		, cte_places.ishouse
	from rfd.rfd_recharges
	join cte_places using(eventid)
)
, cte_transactions as (
	select id, createdat
	from rfd.rfd_transactions
)
, cte_buyer_payments as (
	select rfd.rfd_buyer_payments.id
		, rfd.rfd_buyer_payments.userid
		, rfd.rfd_buyer_payments.transactionid
		, rfd.rfd_buyer_payments.eventid
		, rfd.rfd_buyer_payments.placeid
		, rfd.rfd_buyer_payments.paymenttype
		, rfd.rfd_buyer_payments."value"
	from rfd.rfd_buyer_payments
	where "paidbyapp"
		and not "isrefunded"
)
, cte_from_app as (
	select cte_buyer_payments.id
		, cte_buyer_payments.userid
		, cte_buyer_payments.id
		, cte_transactions.createdat - interval '3 hours' as createdat
		, cte_places.beginat
		, cte_buyer_payments.eventid
		, cte_buyer_payments.placeid
		, cte_places.organizationid
		, cte_buyer_payments.paymenttype
		, cte_buyer_payments.paymenttype
		, (cte_buyer_payments."value")::float / 100::float as "value"
		, cte_places.ishouse
	from cte_buyer_payments
	join cte_transactions on cte_buyer_payments."transactionid" = cte_transactions."id"
	join cte_places using(eventid)
)
select * from cte_recharges
union all
select * from cte_from_app
  ) ;
