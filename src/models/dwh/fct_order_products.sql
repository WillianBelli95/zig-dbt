{{
    config(
        enabled=true,
        materialized='table'
    )
}}

select transactions."id"
	, employees.employeeid, employees.sk_pbi_employees
	, client_struct.organizationid, client_struct.sk_pbi_organizations
	, client_struct.placeid, client_struct.sk_pbi_places
	, client_struct.eventid, client_struct.sk_pbi_events
	, client_struct.beginat
	, transactions."createdat" - interval '3 hours' as createdat
	, transactions."date" - interval '3 hours' as "date"
	, transaction_products."transactiontype"
	, bars."barid", bars.sk_pbi_bars
	, categories."categoryid", categories.sk_pbi_categories
	, kinds."kindid", kinds.sk_pbi_kinds
	, products."productid", products.sk_pbi_products
	, transaction_products."count"
	, transaction_products."value"::float / 100::float as "value"
	, transaction_products."discountvalue"::float / 100::float as "discountvalue"
	, client_struct.ishouse
from {{ref('cte_client_struct')}} as client_struct
join {{ref('rfd_transactions')}} as transactions on client_struct.eventid = transactions.eventid
join {{ref('rfd_transaction_products')}} as transaction_products on transactions."id" = transaction_products."transactionid"
join {{ref('dim_products')}} as products on products.productid = transaction_products.productid
left join {{ref('dim_employees')}} as employees on transactions.sellerid = employees.employeeid
left join {{ref('dim_bars')}} as bars on bars.barid = transaction_products.barid
left join {{ref('dim_categories')}} as categories on categories.categoryid = products.categoryid
left join {{ref('dim_product_kinds')}} as kinds on kinds.kindid = products.kindid
where not transactions.isrefunded
