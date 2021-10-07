

with cte_table as (
    select *
        , row_number() over(partition by id order by dms_timestamp desc) as rnk
    from "lakehouse_prd"."spectrum"."lnd_zig_buyer_pre_payments"

    
    where 1=1
        and partition_0::int = date_part(year, getdate())
		and partition_1::int = date_part(month, getdate())
        
            and partition_2::int = date_part(day, getdate())
        
    

)
select transactionid
    , userid
    , rechargeid
    , "value"
    , transactiontype
    , "type"
    , eventid
    , placeid
    , id
    , case isrelativetotip when 'true' then true else false end as isrelativetotip
    , dms_timestamp
    , coalesce(op, 'I') as op
from cte_table
where rnk = 1