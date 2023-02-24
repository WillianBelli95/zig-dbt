/*
with cte_transactions_ as ( select 
        data_int__transactions.transactionid,
        (rfd_events.beginat - interval '3 hours')::date as "data",
        data_int__transactions.data  as "transactions_date_time",
        rfd_users.name as "User",
        rfd_products.name as "Product",
        --rfd_transaction_products.isrefunded as "Refund",
        data_int__transactions.total_qty,
        data_int__transactions.total_value,
        data_int__transactions.eventid,
        data_int__transactions.placeid
from 
        {{ ref('data_int__transactions')}}
join 
        {{ ref('rfd_events')}}
on 
        rfd_events.id = data_int__transactions.eventid 
join 
        {{ ref('rfd_products')}}
on 
        rfd_products.id = data_int__transactions.productid
join 
        {{ ref('data_int__transaction_payments')}}
on
        data_int__transaction_payments.transactionid = data_int__transactions.transactionid
join 
        {{ ref('rfd_users')}}
on 
        rfd_users.id = data_int__transaction_payments.userid   
join
        {{ ref('rfd_places')}}
on
        rfd_places.id = data_int__transactions.placeid
 where 
        1 = 1 

)

, cte_listagem as (
select  cte_transactions_.transactionid,
        listagg(Product, ', ') within group ( order by Product) as "Products"
from cte_transactions_ 
group by 1

            )
, cte_transactions as (      
select 
        cte_transactions_.placeid,
        cte_transactions_.eventid,
        cte_transactions_.transactionid,
        cte_transactions_.data,
        cte_transactions_.transactions_date_time,
        cte_transactions_.user,
        cte_listagem.Products,
        sum(total_value) as total_value,
        sum(total_qty) as total_qty
from
        cte_transactions_
join 
        cte_listagem
on 
        cte_listagem.transactionid = cte_transactions_.transactionid
group by
        cte_transactions_.placeid,
        cte_transactions_.eventid,
        cte_transactions_.transactionid,
        cte_transactions_.data,
        cte_transactions_.transactions_date_time,
        cte_transactions_.user,
        cte_listagem.Products
        
                     )
, cte_tips as (
select 
         transactionid,
         placeid,
         eventid,
         rfd_buyer_payments.isrefunded,
	 sum(case when isrelativetotip then value else 0 end)::float/100::float as total_tips
from 
        {{ ref('rfd_buyer_payments')}}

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
        cte_transactions."Products",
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
order by 
        data desc
*/

{{
    config(
        tags=['daily']
    )
}}

with cte_buyer_payments as (
    select
        transactionid,
        userid,
        placeid,
        eventid,
        isrefunded,
        sum(case when paid then value else 0 end) as tt_value,
        sum(case when paid and isrelativetotip then value else 0 end) as tt_tips
    from
        {{ ref('rfd_buyer_payments')}}
    group by
        1, 2, 3, 4, 5
)
, cte_products_ids as (
    select
        rfd_transaction_products.transactionid,
        rfd_transaction_products."date",
        listagg(rfd_products.id, ', ') within group (order by rfd_products.id) as products_id 
    from
        {{ ref('rfd_transaction_products')}}
    join
        {{ ref('rfd_products')}}
    on
        rfd_transaction_products.productid = rfd_products.id
    group by
        1, 2
)
, cte_products as (
        select 
                cte_products_ids.*, 
                rfd_products.name as procucts 
        from 
                cte_products_ids
        join

                {{ ref('rfd_products')}}
        on
        cte_products_ids.products_id = rfd_products.id


)
select
    *
from
    cte_buyer_payments
join
    cte_products
using (
    transactionid
)
