{{
	config(
		enabled=true,
		materialized='incremental',
		unique_key='dbt_id',
		tags=['daily']
	)
}}

Select
	md5(
		rfd_products.id ||
		rfd_places.id ||
		rfd_bars.id ||
		rfd_transaction_products.deliveredby ||
		(rfd_events.beginat - interval '3 hours')::text
	) as dbt_id
	,rfd_products.id as product_id
	,trim(rfd_products.name) as product  
	,rfd_places.id as place_id
    ,trim(rfd_places.name) as place
    ,rfd_bars.id as bar_id
	,trim(rfd_bars.name) as bar 
	,trim(rfd_places.name) as place_name 
    ,rfd_transaction_products.deliveredby as employee_id
	,trim(rfd_employees.name) as employee 
	,date_trunc('minute',rfd_transaction_products.deliveredat - interval '3 hours') as data_transaction 
	,(rfd_events.beginat - interval '3 hours')::date as beginat 
	,sum(count) as amount 
	,sum(rfd_transaction_products."count" * rfd_transaction_products.value - rfd_transaction_products.discountvalue)::float /100 as total_value
from {{ref('rfd_transaction_products')}}
join {{ref('rfd_events')}}  on rfd_events.id = rfd_transaction_products.eventid
join {{ref('rfd_places')}} on rfd_places.id = rfd_transaction_products.placeid
join {{ref('rfd_products')}} on rfd_products.id = rfd_transaction_products.productid 
join {{ref('rfd_bars')}} on rfd_bars.id = rfd_transaction_products.barid 
join {{ref('rfd_employees')}} on rfd_employees.id = rfd_transaction_products.deliveredby
where 1=1
	and not rfd_transaction_products.removedfromdelivery
	and not rfd_transaction_products.isrefunded
	and rfd_events.beginat >= '2022-01-01'
	{% if is_incremental() %}
	and rfd_events.beginat > (select max(beginat) from {{ this }})
	{% endif %}
group by 1,2,3,4,5,6,7,8,9,10,11,12