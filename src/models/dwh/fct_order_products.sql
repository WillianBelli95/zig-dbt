with cte_places as (
	select *
	from {{ref('cte_organization_place_event')}}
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
	, rfd_products."categoryid"
	, rfd_products."kindid"
	, rfd.rfd_transaction_products."productid"
	, rfd.rfd_transaction_products."count"
	, rfd.rfd_transaction_products."value"::float / 100::float as "value"
	, rfd.rfd_transaction_products."discountvalue"::float / 100::float as "discountvalue"
	, cte_places.ishouse
from cte_places
join {{ref('rfd_transactions')}} on cte_places.eventid = rfd_transactions.eventid
join {{ref('rfd_transaction_products')}} on rfd.rfd_transactions."id" = rfd.rfd_transaction_products."transactionid"
join {{ref('rfd_products')}} on rfd_products.id = rfd_transaction_products.productid
where not rfd_transactions.isrefunded