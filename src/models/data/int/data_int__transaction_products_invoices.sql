{{
    config(
        tags=["daily"]
    )
}}
with cte_transaction_invoices as (

select 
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
    --fn.extract_xml_content(replace(rfd_invoices.xml, 'xmlns="http://www.portalfiscal.inf.br/nfe"', ''), 'NFe/infNFe/ide/nNF'),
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
--left join 
 --       rfd.rfd_invoice_errors
--on
  --      rfd_invoice_errors.id = rfd_transaction_products.invoiceid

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
        rfd_places.organizationid as organizationid,
        rfd_organizations.name as organization,
        rfd_products.name as product, 
        cte_transaction_invoices.invoiceid,    
        cte_transaction_invoices.mode,
        cte_transaction_invoices.createdby, 
        cte_transaction_invoices.isissued, 
        cte_transaction_invoices.iscanceled, 
        rfd_invoice_errors.errormessage,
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
left join
        {{ ref('rfd_invoice_errors')}}
on
        rfd_invoice_errors.invoiceid = cte_transaction_invoices.invoiceid
