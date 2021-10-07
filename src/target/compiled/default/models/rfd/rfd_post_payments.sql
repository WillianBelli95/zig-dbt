

with cte_table as (
    select *
        , row_number() over(partition by id order by dms_timestamp desc) as rnk
    from "lakehouse_prd"."spectrum"."lnd_zig_post_payments"

    
    where 1=1
        and partition_0::int = date_part(year, getdate())
		and partition_1::int = date_part(month, getdate())
        
            and partition_2::int = date_part(day, getdate())
        
    

)
select id
	, createdat
	, "date"
	, createdby
	, case isdeleted when 'true' then true else false end as isdeleted
	, employeeid
	, placeid
	, eventid
	, "type"
	, REGEXP_SUBSTR(split_part(payments, ',', 1), '[A-z0-9.:-]+') as payments_method
	, cast(REGEXP_SUBSTR(split_part(payments, ',', 2), '[A-z0-9.:-]+') || '0' as float) as payments_value
	, payers
	, offlineid
	, innovaroid
	, case iswaitingforofflinepayment when 'true' then true else false end as iswaitingforofflinepayment
	, case isprocessing when 'true' then true else false end as isprocessing
	, groupid
	, reason
    , dms_timestamp
    , coalesce(op, 'I') as op
from cte_table
where rnk = 1