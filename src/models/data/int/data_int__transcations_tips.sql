
with  cte_events as (
	select rfd_places.organizationid
		, rfd_places.id as placeid
		, rfd_events.id as eventid
		, (rfd_events.beginat - interval '3 hours')::date as beginat
	from {{ref('rfd_places')}}
	join {{ref('rfd_events')}} on rfd_places."id" = rfd_events."placeid"
where 1 = 1 
		and rfd_places."name" not ilike '%delivery%'
		--and rfd_events."beginat" >= current_date - interval '2 months'

	group by 1, 2, 3, 4
)
, cte_tips as (
	select transactionid
	    ,rfd_users.name as "Usuários"
		, sum(case when isrelativetotip then value else 0 end)::float/100::float as total_tips
	from {{ref('rfd_buyer_payments')}}
	join 
        {{ref('rfd_users')}}
    on 
        rfd_users.id = rfd_buyer_payments.userid
	where placeid = any(select placeid from cte_events group by 1)
	group by 1,2
)
, cte_transactions as (
	select 
	    cte_events.placeid as placeid
	    , cte_events.eventid as eventid 
	    , cte_events.beginat as "date"
		, cte_tips.Usuários as "user"
		, rfd_transactions."date" - interval '3 hours' as "Date_time"															
		, rfd_employees.name  as "waiters"																							
		, rfd_bars.name as "place"																				
		, rfd_products.name as "product" 																				
		, coalesce(cte_tips.total_tips, 0) as "total_tip"																	
		, rfd_transaction_products.isrefunded as "refunded"
		, sum(rfd_transaction_products."count") as "total_products"															
		, sum(rfd_transaction_products."count" * rfd_transaction_products."value")::float / 100::float as "total_value"		

	from cte_events
	join {{ref('rfd_transactions')}}on cte_events."eventid" = rfd_transactions."eventid"
	join {{ref('rfd_transaction_products')}} on rfd_transactions."id" = rfd_transaction_products."transactionid" and rfd_transaction_products.eventid = any(select eventid from cte_events group by 1)
	join {{ref('rfd_products')}} on rfd_transaction_products.productid = rfd_products.id 
	join {{ref('rfd_bars')}} on rfd_bars.id = rfd_transaction_products.barid
    left join {{ref('rfd_employees')}} on rfd_employees.id = rfd_transactions.sellerid
	left join cte_tips on rfd_transactions."id" = cte_tips."transactionid"
	where rfd_transactions.eventid = any(select eventid from cte_events group by 1)
	
		and rfd_transactions."type" = 'Normal'
	group by 1,2,3,4,5,6,7,8,9,10
)
select *
from cte_transactions
order by "date" desc 
