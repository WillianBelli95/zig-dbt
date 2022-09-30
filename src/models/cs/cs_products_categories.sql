{{
	config(
		materialized="incremental",
		unique_key="dbt_id"
	)
}}

with cte_table_cor as (
	select
		rfd_transaction_products.productid
		,rfd_transaction_products.count 
		,(rfd_transaction_products.value * rfd_transaction_products.count - rfd_transaction_products.discountvalue )/100 as value 
		,rfd_transaction_products.eventid
		,rfd_categories."name"  as Categories 
		,rfd_products.name as Products
		,(rfd_events.beginat - interval '3 hours')::date as beginat
		,rfd_places."name" as place 
		,rfd_places.id as placeid
		,rfd_organizations.id as organizationid
		,rfd_organizations.name as organization
		,rfd_transaction_products.transactionid
		,rfd_transaction_products.dms_timestamp
	from {{ref('rfd_transaction_products')}} 
	join {{ref('rfd_products')}} on rfd_products.id = rfd_transaction_products.productid 
	join {{ref('rfd_categories')}} on rfd_categories.id = rfd_products.categoryid 
	join {{ref('rfd_events')}} on rfd_events.id  = rfd_transaction_products.eventid  
	join {{ref('rfd_places')}} on rfd_places.id = rfd_transaction_products.placeid 
	join {{ref('rfd_organizations')}} on rfd_organizations.id = rfd_places.organizationid 
	where 1=1
		and not rfd_events.isdeleted and not rfd_organizations.istest and rfd_products.name not like 'Teste%'
		{% if is_incremental() %}
		and rfd_transaction_products.dms_timestamp > getdate() - interval '3 hours'
		{% endif %}
 )
 select
	md5(products || transactionid) as dbt_id
 	,products
	,categories 
	,place
	,placeid
	,organizationid
	,organization
	,transactionid
	,count
	,value 
	,beginat
	,date_part(week, beginat) as  semana
	,date_part(month, beginat) as mes 
	,dms_timestamp
from cte_table_cor
