{{
	config(
		materialized="incremental",
        unique_key="dbt_id",
        tags=['daily']
	)
}}


with cte_compile as ( select 
        rfd_vendor_bars.barid as bar_id
        ,rfd_bars.name as bar_name
        ,rfd_vendor_bars.vendorid as vendor_id
        ,rfd_vendors.name as vendor_name
        ,rfd_vendors.placeid as place_id
        ,rfd_places.name as place_name
     --   ,rfd_transaction_products.transactionid
        ,rfd_transaction_products.eventid as event_id
        ,(rfd_events.beginat - interval '3 hours')::date as beginat
        ,count(distinct rfd.rfd_users.cpf) as users 
        ,sum(rfd_transaction_products."count") as qty
        ,sum(case rfd_buyer_payments.paid when true then rfd_buyer_payments.value else 0 end)::float / 100 as paid
from {{ ref('rfd_vendor_bars')}}
join {{ ref("rfd_bars")}} on rfd_bars.id = rfd_vendor_bars.barid
join {{ ref('rfd_vendors')}} on rfd_vendors.id =  rfd_vendor_bars.vendorid
join {{ ref('rfd_places')}} on rfd_places.id = rfd_vendors.placeid
join {{ ref('rfd_transaction_products')}}  on rfd_bars.id = rfd_transaction_products.barid
join {{ ref('rfd_events')}} on rfd_events.id = rfd_transaction_products.eventid
join {{ ref('rfd_buyer_payments')}} on rfd_buyer_payments.placeid = rfd_places.id 
                        and rfd_buyer_payments.eventid = rfd_events.id 
                        and rfd_buyer_payments.transactionid = rfd_transaction_products.transactionid 
join {{ ref('rfd_users')}} on rfd_users.id = rfd_buyer_payments.userid
    
where 1=1
and 
     not rfd_buyer_payments.isrefunded 
 
group by
        rfd_vendor_bars.barid
        ,rfd_bars.name
        ,rfd_vendor_bars.vendorid
        ,rfd_vendors.name
        ,rfd_vendors.placeid
        ,rfd_places.name
      --  ,rfd_transaction_products.transactionid
        ,rfd_transaction_products.eventid
        ,(rfd_events.beginat - interval '3 hours')
        
order by beginat desc  
            )
            
            
select *
    , md5(event_id || vendor_id || bar_id || place_id) as dbt_id
from cte_compile       