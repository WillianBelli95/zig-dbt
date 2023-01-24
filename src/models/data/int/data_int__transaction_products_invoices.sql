{{
	config(
    enabled=true,
		materialized="incremental",
    unique_key="dbt_id"
	)
}}

with cte_places as (
        select placeid 
        from {{ ref('rfd_place_feature_place')}}
        where featureid ilike '%hasfiscal%'
                    )

<<<<<<< HEAD
, cte_transaction_invoices as (
=======

with cte_transaction_invoices as (
>>>>>>> 0a2df3949e3e2372e515b90183ea24d08ab54b77

select 
     md5(rfd_transaction_products.transactionid || rfd_transaction_products.productid || coalesce(rfd_transaction_products.invoiceid, 'Null')) as dbt_id,
    rfd_transaction_products.eventid, 
    rfd_transaction_products.transactionid as transactionid,
    rfd_transaction_products.productid,
    rfd_transaction_products.invoiceid,
    rfd_invoices.mode, 
    rfd_transaction_products.placeid,
    rfd_invoices.createdby, 
    rfd_invoices.isissued, 
    rfd_invoices.iscanceled,
  --  rfd_place_configs.ishouse,
  --  rfd_invoice_errors.errormessage, 
       case
    when rfd_invoices.mode = 'nfce'  AND rfd_invoices.xml IS NOT NULL
    then  SPLIT_PART(SPLIT_PART(rfd_invoices.xml, '<nNF>', 2), '</', 1)
    when rfd_invoices.mode = 'nfse'  AND rfd_invoices.xml IS NOT NULL
    then  SPLIT_PART(SPLIT_PART(rfd_invoices.xml, '<NumeroNFe>', 2), '</', 1)
    when rfd_invoices.mode = 'sat'  AND rfd_invoices.xml IS NOT NULL
    then   SPLIT_PART(SPLIT_PART(rfd_invoices.xml, '<nCFe>', 2), '</', 1)
    ELSE null
    end as nfe, 
    sum(rfd_transaction_products."count" * rfd_transaction_products.value - rfd_transaction_products.discountvalue)::float /100 as total_value

from 
        {{ ref('rfd_transaction_products')}} 
--join 
--        rfd.rfd_events
--on
  --      rfd_events.id = rfd_transaction_products.eventid 
--join 
  --      rfd.rfd_products
--on
 --       rfd_products.id = rfd_transaction_products.productid
--join 
--        rfd.rfd_place_configs
-- on
  --      rfd_place_configs.placeid = rfd_transaction_products.placeid
left join 
        {{ ref('rfd_invoices')}}
on
        rfd_invoices.id = rfd_transaction_products.invoiceid
join 
        cte_places
on
       cte_places.placeid = rfd_transaction_products.placeid

 where 
		-- not rfd_invoices.iscanceled
		--and 
		--not rfd_transaction_products.removedfromdelivery
		--and 
	    not rfd_transaction_products.isrefunded
		
group by
    rfd_transaction_products.eventid, 
    rfd_transaction_products.transactionid,
    rfd_transaction_products.productid,
    rfd_transaction_products.invoiceid,
    nfe,
    rfd_invoices.mode, 
    rfd_transaction_products.placeid,
    rfd_invoices.createdby, 
    rfd_invoices.isissued,  
    rfd_invoices.iscanceled
    
   -- rfd_place_configs.ishouse,
  --   rfd_invoice_errors.errormessage

)

select 
        cte_transaction_invoices.transactionid, 
        (rfd_events.beginat - interval '3 hours')::date as beginat, 
        cte_transaction_invoices.placeid, 
        rfd_places.name as place_name,
        rfd_place_configs.ishouse,
        --rfd_places.ziglocationid,
        rfd_places.organizationid as organizationid,
        rfd_organizations.name as organization,
        rfd_products.name as product, 
        cte_transaction_invoices.invoiceid,  
        cte_transaction_invoices.nfe,
        cte_transaction_invoices.mode,
        cte_transaction_invoices.createdby, 
        cte_transaction_invoices.isissued, 
        cte_transaction_invoices.iscanceled, 
        rfd_invoice_errors.errormessage,
        rfd_zig_locations.name as "location",
        cte_transaction_invoices.total_value


from    
        cte_transaction_invoices 
join
        {{ ref('rfd_events')}}
on
        rfd_events.id = cte_transaction_invoices.eventid                
join 
        {{ ref('rfd_products')}}
on
        rfd_products.id = cte_transaction_invoices.productid
join
        {{ ref('rfd_places')}}
on
        rfd_places.id = cte_transaction_invoices.placeid
join
        {{ ref('rfd_organizations')}}
on
        rfd_organizations.id = rfd_places.organizationid
join
        {{ ref('rfd_place_configs')}}
on
        rfd_place_configs.placeid = cte_transaction_invoices.placeid
join
        {{ ref('rfd_zig_locations')}}   
on
        rfd_places.ziglocationid = rfd_zig_locations.id         

left join
        {{ ref('rfd_invoice_errors')}}
on
        rfd_invoice_errors.invoiceid = cte_transaction_invoices.invoiceid

