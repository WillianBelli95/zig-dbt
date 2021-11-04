

  create view "lakehouse_prd"."dwh"."fct_order_products__dbt_tmp" as (
    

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
select rfd.rfd_transactions."id"
	, rfd.rfd_transactions.sellerid as employeeid
	, cte_places.organizationid
	, rfd.rfd_transactions.placeid
	, rfd.rfd_transactions.eventid
	, cte_places.beginat
	, rfd.rfd_transactions."createdat" - interval '3 hours' as createdat
	, rfd.rfd_transaction_products."transactiontype"
	, rfd.rfd_transaction_products."barid"
	, rfd.rfd_transaction_products."productid"
	, rfd.rfd_transaction_products."count"
	, rfd.rfd_transaction_products."value"::float / 100::float as "value"
	, rfd.rfd_transaction_products."discountvalue"::float / 100::float as "discountvalue"
	, cte_places.ishouse
from cte_places
join rfd.rfd_transactions on cte_places.eventid = rfd_transactions.eventid
join rfd.rfd_transaction_products on rfd.rfd_transactions."id" = rfd.rfd_transaction_products."transactionid"
where not rfd_transactions.isrefunded
  ) ;
