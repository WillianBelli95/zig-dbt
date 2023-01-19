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

