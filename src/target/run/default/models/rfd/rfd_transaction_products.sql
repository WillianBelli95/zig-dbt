

  create  table
    "lakehouse_prd"."rfd"."rfd_transaction_products__dbt_tmp"
    
    
  as (
    select transactionid 
	, productid 
	, "count" 
	, "value"
	, obs
	, barid 
	, deliveredby 
	, deliveredat 
	, eventid 
	, promotionid 
	, discountvalue
	, placeid
	, "date" 
	, transactiontype 
	, case removedfromdelivery when 'true' then true else false end as removedfromdelivery
	, id
	, invoiceid
	, case isrefunded when 'true' then true else false end as isrefunded
--	, proportionalvalue 
	, case iscombo when 'true' then true else false end as iscombo
from "lakehouse_prd"."spectrum"."trd_transaction_products"
  );