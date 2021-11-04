

  create view "lakehouse_prd"."dwh"."fct_orders__dbt_tmp" as (
    

with cte_places as (
	select rfd_places.id as placeid, organizationid, rfd_place_configs.ishouse
	from rfd.rfd_places
	join rfd.rfd_place_configs on rfd_places.id = rfd_place_configs.placeid
	where not rfd_places.isdeleted
)
select rfd.rfd_transactions."id"
	, rfd.rfd_transactions.sellerid as employeeid
	, cte_places.organizationid
	, rfd.rfd_transactions.placeid
	, rfd.rfd_transactions.eventid
	, rfd.rfd_transactions."createdat"
	, rfd.rfd_transactions."date"
	, rfd.rfd_transaction_products."transactiontype"
	, rfd.rfd_transaction_products."barid"
	, rfd.rfd_transaction_products."productid"
	, rfd.rfd_transaction_products."count"
	, rfd.rfd_transaction_products."value"
	, rfd.rfd_transaction_products."discountvalue"
from cte_places
join rfd.rfd_transactions on cte_places.placeid = rfd_transactions.placeid
join rfd.rfd_transaction_products on rfd.rfd_transactions."id" = rfd.rfd_transaction_products."transactionid"
where not rfd_transactions.isrefunded
  ) ;
