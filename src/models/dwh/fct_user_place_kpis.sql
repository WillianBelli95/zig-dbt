-- table used in production enviroment

{{
    config(
        enabled=true,
        materialized='table',
        tags=["daily"]
    )
}}

with
cte_checkins as (
  select
    rfd_checkins.userid
    , rfd_checkins.placeid
    , max(rfd_checkins.dms_timestamp::datetime) as dms_timestamp
    , count(1) as num_checkins
  from {{ref('rfd_checkins')}} as rfd_checkins
  group by 1, 2
),
cte_products as (
  select 
    rfd_buyers.userid
    , rfd_transaction_products.placeid
    , rfd_transaction_products.productid
    , sum(rfd_transaction_products.count) as coun_t 
    , row_number() over(partition by rfd_buyers.userid, rfd_transaction_products.placeid order by coun_t) as rnk  
  from {{ref('rfd_buyers')}} as rfd_buyers
  join {{ref('rfd_transaction_products')}} as rfd_transaction_products
    on rfd_transaction_products.transactionid = rfd_buyers.transactionid
  where not rfd_transaction_products.isrefunded
  group by 1,2,3
),
cte_total_gasto as (
  select 
    rfd_buyer_payments.userid
    , rfd_buyer_payments.placeid
    , sum(rfd_buyer_payments.value) as total_value
  from {{ref('rfd_buyer_payments')}} as rfd_buyer_payments
  group by 1,2

  union all

  select
    rfd_consumption_obligations.userid
    , rfd_consumption_obligations.placeid
    , sum(rfd_consumption_obligation_payments.value) as total_value
  from {{ref('rfd_consumption_obligations')}} as rfd_consumption_obligations
  join {{ref('rfd_consumption_obligation_payments')}} as rfd_consumption_obligation_payments
    on rfd_consumption_obligation_payments.obligationid = rfd_consumption_obligations.id
  group by 1,2
),
cte_avg_spent as (
  select 
    cte_checkins.userid
    , cte_checkins.placeid
    , sum(coalesce(total_value, 0))::float / num_checkins::float as avg_spent
  from cte_checkins
  join cte_total_gasto
    on cte_total_gasto.userid = cte_checkins.userid
    and cte_total_gasto.placeid = cte_checkins.placeid
  group by 1,2, num_checkins
) 

select cte_checkins.userid
  , cte_checkins.placeid
  , cte_checkins.num_checkins
  , cte_products.productid 
  , cte_avg_spent.avg_spent

from cte_checkins
left join cte_products
  on cte_checkins.userid = cte_products.userid
  and cte_checkins.placeid = cte_products.placeid
  and cte_products.rnk = 1
    
left join cte_total_gasto
  on cte_checkins.userid = cte_total_gasto.userid
  and cte_checkins.placeid = cte_total_gasto.placeid

left join cte_avg_spent
  on cte_checkins.userid = cte_avg_spent.userid
  and cte_checkins.placeid = cte_avg_spent.placeid
  