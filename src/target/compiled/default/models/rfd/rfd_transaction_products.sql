

with cte_table as (
    select *
        , row_number() over(partition by id order by dms_timestamp desc) as rnk
    from "lakehouse_prd"."spectrum"."lnd_zig_transaction_products"

    
    where 1=1
        and partition_0::int = date_part(year, getdate())
		and partition_1::int = date_part(month, getdate())
        
            and partition_2::int = date_part(day, getdate())
        
    

)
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
    , dms_timestamp
    , coalesce(op, 'I') as op
from cte_table
where rnk = 1