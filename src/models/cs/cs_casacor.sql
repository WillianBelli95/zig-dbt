with cte_table_cor as (select rfd_transaction_products.productid
		,rfd_transaction_products.count 
		,(rfd_transaction_products.value)/100 as value 
		,rfd_transaction_products.eventid
		,rfd_categories."name"  as Categories 
		,rfd_products.name as Products
		,(rfd_events.beginat - interval '3 hours')::date as beginat
		,rfd_places."name" as place 
		,rfd_organizations.name as organization


 from {{ref(rfd_transaction_products)}} 
 
 join {{ref(rfd_products)}} on rfd_products.id = rfd_transaction_products.productid 
 join {{ref(rfd_categories)}} on rfd_categories.id = rfd_products.categoryid 
 join {{ref(rfd_events)}} on rfd_events.id  = rfd_transaction_products.eventid  
 join {{ref(rfd_places)}} on rfd_places.id = rfd_transaction_products.placeid 
 join {{ref(rfd_organizations)}} on rfd_organizations.id = rfd_places.organizationid 
 
 where  not rfd_events.isdeleted and not rfd_organizations.istest and rfd_places.id in ('095ce101-c160-407c-8109-f72a65af587c', 'a52b0de2-94af-4891-ba94-70f64742811d' ) and rfd_products.name  not like   'Teste%'
 )

 
 select products
 		,categories 
 		,place
 		,count
 		,(count * value ) as value 
 		,beginat
 		,date_part(week, beginat) as  semana
 		,date_part(month, beginat) as mes 
 		
 			
 		from cte_table_cor