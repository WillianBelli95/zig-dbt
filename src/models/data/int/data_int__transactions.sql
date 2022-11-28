{{
	config(
		enabled=true,
		materialized='incremental',
		unique_key='dbt_id'
	)
}}

select
	md5(rfd_transaction_products.transactionid || rfd_transaction_products.productid) as dbt_id
	,rfd_transaction_products.placeid
	,rfd_transaction_products.eventid 
	,rfd_transaction_products.transactionid 
	,rfd_transaction_products.productid as productid
	,(rfd_transaction_products.date - interval '3 hours') as data 
	,removedfromdelivery
	,sum(rfd_transaction_products."count") as total_qty 
	,sum(rfd_transaction_products."count" * rfd_transaction_products.value)::float /100 as potential_value
	,sum(rfd_transaction_products."count" * rfd_transaction_products.value - rfd_transaction_products.discountvalue)::float /100 as total_value
	,sum(rfd_transaction_products.discountvalue)::float / 100 as total_discount 
from {{ref('rfd_transaction_products')}}
where 1=1
	and value > 0
	and not isrefunded
	{% if is_incremental() %}
	and rfd_transaction_products.date >= (select max("data") from {{ this }})
	{% endif %}
group by 1,2,3,4,5,6,7