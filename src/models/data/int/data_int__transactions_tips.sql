with cte_transactions as (
select  data_int__transactions.transactionid,
        (rfd_events.beginat - interval '3 hours')::date as "data",
        data_int__transactions.data  as "transactions_date_time",
        rfd_users.name as "User",
        rfd_products.name as "Product",
      ---  rfd_transaction_products.isrefunded as "Refund",
        data_int__transactions.total_qty,
        data_int__transactions.total_value,
        data_int__transactions.eventid,
        data_int__transactions.placeid
from 
        {{ref('data_int__transactions')}}

join 
        {{ref('rfd_events')}}
on 
        rfd_events.id = data_int__transactions.eventid
join
        {{ref('rfd_products')}}
on
        rfd_products.id = data_int__transactions.productid
join
        {{ref('data_int__transaction_payments')}}
on 
        data_int__transaction_payments.transactionid = data_int__transactions.transactionid
join 
        {{ref('rfd_users')}}
on
        rfd_users.id = data_int__transaction_payments.userid 
join 
        {{ref('rfd_places')}}
on 
        rfd_places.id = data_int__transactions.placeid
        
where 
        data_int__transaction_payments.transactiontype = 'Normal'
and 
        rfd_products.name not ilike '%teste%'
                        )
, cte_tips as (
select 
         transactionid,
         placeid,
         eventid,
         rfd_buyer_payments.isrefunded,
		 sum(case when isrelativetotip then value else 0 end)::float/100::float as total_tips
from 
        {{ref('rfd_buyer_payments')}}

where 
        1 = 1 

group by 
        transactionid,
        isrefunded,
        placeid,
        eventid
            )

select 
        cte_transactions."data",
        cte_transactions."transactions_date_time",
        cte_transactions."User",
        cte_transactions."Product",
        cte_transactions.total_qty,
        cte_transactions.total_value,
        cte_transactions.eventid,
        cte_transactions.placeid,
        cte_tips.isrefunded,
        cte_tips.total_tips
 from 
        cte_transactions
left join
        cte_tips
 on
        cte_tips.transactionid = cte_transactions.transactionid
 and
        cte_tips.placeid = cte_transactions.placeid
 and 
        cte_tips.eventid = cte_transactions.eventid                          
