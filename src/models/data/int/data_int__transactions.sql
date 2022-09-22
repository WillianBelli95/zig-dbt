{{
	config(
		tags=["daily"]
	)
}}
select
        rfd_transaction_products.placeid
        ,rfd_transaction_products.eventid
        ,rfd_transaction_products.transactionid
        ,rfd_transaction_products.productid as productid
        ,(rfd_transaction_products.date - interval '3 hours')::date as data
        ,sum(rfd_transaction_products."count") as total_qty
        ,sum(rfd_transaction_products."count" * rfd_transaction_products.value)::float /100 as potential_value
        ,sum(rfd_transaction_products."count" * rfd_transaction_products.value - rfd_transaction_products.discountvalue)::float /100 as total_value
        ,sum(rfd_transaction_products.discountvalue)::float / 100 as total_discount
from {{ref('rfd_transaction_products')}}
where value > 0 and not isrefunded
group by 1,2,3,4,5