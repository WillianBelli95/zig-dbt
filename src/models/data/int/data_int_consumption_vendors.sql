{{
	config(
		materialized="incremental",
        unique_key="dbt_id",
        tags=['daily']
	)
}}

with cte_table as (
select   rfd_vendor_bars.barid as bar_id
        ,rfd_bars.name as bar_name
        ,rfd_vendor_bars.vendorid as vendor_id
        ,rfd_vendors.name as vendor_name
        ,rfd_vendors.placeid as place_id
        ,rfd_places.name as place_name
        ,rfd_places.organizationid as organization_id
        ,rfd_transaction_products.eventid as event_id
        ,sum(rfd_transaction_products."count" * rfd_transaction_products."value" - rfd_transaction_products.discountvalue)::float/100 as value
from {{ref('rfd_vendor_bars')}}
join {{ref('rfd_bars')}} on rfd_bars.id = rfd_vendor_bars.barid
join {{ref('rfd_vendors')}} on rfd_vendors.id =  rfd_vendor_bars.vendorid
join {{ref('rfd_places')}} on rfd_places.id = rfd_vendors.placeid
join {{ref('rfd_transaction_products')}}  on rfd_bars.id = rfd_transaction_products.barid
where 1=1
        and rfd_places.organizationid in ('b3a14720-181b-4bc9-9473-7e270c60690d', 'c5b0e74a-a1a9-4491-ae57-6e6de154f14f',
                                  'fbf6b873-2fff-457c-a27b-6227eee52f96', '8b1e90ec-e9a3-4f2a-9e21-8da87e18a259',
                                  'fbf6b873-2fff-457c-a27b-6227eee52f96', 'c63e8209-b287-43e3-a343-89e9043301d3',
                                  '3ce0fa5c-13fe-48fa-827f-0b2ae21ccd5b', 'f2b58986-6298-4a2c-9977-40e694836e9c',
                                  '57b4bc14-a67a-412c-97b1-fd37b13436f4', '6169f862-b8ae-47d3-99bd-13fadb8a8917',
                                  '0cf850ce-a35f-4395-bea2-d691cb1216fd', '732c8a81-a4e7-4e2e-a76d-c09e25ff14a1',
                                  '95dfb7dd-a8de-48e2-b27c-6b5723daa37f', '91617439-f026-4c15-9dd5-098f5d7c9881',
                                  'ff477b1e-4c5b-4d4b-9709-293e18c21bc4', '7d7ce742-8feb-45ad-9807-7b61727d3fbc',
                                  'e62c1526-7c97-4a57-8a8f-6fff94a32b18','ba7edcf3-c6a2-4fe7-9352-627a258a7c46')
        and not rfd_transaction_products.isrefunded
        and rfd_transaction_products.transactiontype = 'Normal'
group by 1,2,3,4,5,6,7,8
having sum(rfd_transaction_products."count" * rfd_transaction_products."value" - rfd_transaction_products.discountvalue) > 0 
),

cte_table_2 as (
    select cte_table.bar_id
         , cte_table.bar_name
         , cte_table.vendor_id
         , cte_table.vendor_name
         , cte_table.place_id
         , cte_table.place_name
         , cte_table.organization_id
         , (rfd_events."beginat" - interval '3 hours')::date as begin_at
         , cte_table.value
         , sum(value) over (partition by cte_table.place_id,cte_table.event_id) as sum_value
         , value /
                (sum(value) over (partition by cte_table.place_id,cte_table.event_id))        as ratio
    from cte_table
             join {{ref('rfd_events')}} on rfd_events.id = cte_table.event_id
    where (rfd_events."beginat" - interval '3 hours')::date >= '2022-01-01'
)

select *
    , md5(begin_at::text || vendor_id || bar_id) as dbt_id
from cte_table_2
where ratio <> 1
order by place_id, begin_at